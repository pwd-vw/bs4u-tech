// ทดสอบระบบหลักสูตร (LMS ระยะ 1) — สิทธิ์ เฉลยไม่หลุด ลำดับภารกิจ รางวัลไม่ซ้ำ แอดมิน — รันผ่าน run.mjs
import crypto from 'node:crypto';
import http from 'node:http';
import { B, TOKENS, sql } from './helpers.mjs';

// ===== piwd-os จำลอง (/internal/rewards/*) — ตรวจ X-Internal-Api-Key เหมือนของจริง
const mock = { down: false, calls: [], badKey: 0, ledger: new Map() }; // ledger: user_sub -> Map(source_ref -> coins)
const BUYER = 'buyer@example.invalid';
const mockServer = http.createServer(async (req, res) => {
  const u = new URL(req.url, 'http://x');
  let body = '';
  for await (const chunk of req) body += chunk;
  const send = (code, obj) => { res.writeHead(code, { 'Content-Type': 'application/json' }); res.end(JSON.stringify(obj)); };
  if (req.headers['x-internal-api-key'] !== 'test-internal-key') { mock.badKey++; return send(401, { error: 'unauthorized' }); }
  mock.calls.push(`${req.method} ${u.pathname}`);
  if (mock.down) return send(503, { error: 'down' });
  if (u.pathname === '/internal/rewards/entitlements') {
    const skus = (u.searchParams.get('skus') ?? '').split(',');
    return send(200, { skus: u.searchParams.get('email') === BUYER ? skus.filter((s) => s === 'SBC-RPI-PICO2') : [] });
  }
  if (u.pathname === '/internal/rewards/award' && req.method === 'POST') {
    const { entries } = JSON.parse(body);
    for (const e of entries) {
      if (!mock.ledger.has(e.user_sub)) mock.ledger.set(e.user_sub, new Map());
      if (!mock.ledger.get(e.user_sub).has(e.source_ref)) mock.ledger.get(e.user_sub).set(e.source_ref, e.coins);
    }
    return send(200, { stored: entries.map((e) => e.source_ref) });
  }
  if (u.pathname === '/internal/rewards/balance') {
    const m = mock.ledger.get(u.searchParams.get('sub')) ?? new Map();
    const balance = [...m.values()].reduce((a, b) => a + b, 0);
    return send(200, { balance, earned: balance, spent: 0, expired: 0, nextExpiry: balance ? { at: '2027-12-12 03:00:00', coins: balance } : null });
  }
  send(404, { error: 'not_found' });
});
await new Promise((r) => mockServer.listen(Number(process.env.SEC_PIWD_PORT), '127.0.0.1', r));
const ledgerTotal = (sub) => [...(mock.ledger.get(sub) ?? new Map()).values()].reduce((a, b) => a + b, 0);

const rows = (c) => JSON.parse(sql(c))[0].results;
const b64 = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
const jwtFor = (claims, secret = TOKENS.jwt) => {
  const d = b64({ alg: 'HS256', typ: 'JWT' }) + '.' + b64({ exp: Math.floor(Date.now() / 1000) + 900, ...claims });
  return d + '.' + crypto.createHmac('sha256', secret).update(d).digest('base64url');
};
const H = (jwt) => ({ ...(jwt ? { Cookie: `bs4u_session=${jwt}` } : {}), Origin: B, 'Content-Type': 'application/json' });
const learner = jwtFor({ sub: 'learner-1', email: 'learner@example.invalid', name: 'L', role: 'free' });
const learner2 = jwtFor({ sub: 'learner-2', email: 'l2@example.invalid', name: 'L2', role: 'free' });
const admin = jwtFor({ sub: 'adm', email: 'a@example.invalid', name: 'A', role: 'super_admin' });
const forged = jwtFor({ sub: 'learner-1', email: 'learner@example.invalid', role: 'super_admin' }, 'wrong-secret');

let failures = 0;
const check = (n, ok, x = '') => { console.log(`${ok ? 'PASS' : 'FAIL'}  ${n}${x ? '  ' + x : ''}`); if (!ok) failures++; };
const get = (p, jwt) => fetch(B + p, { headers: H(jwt), redirect: 'manual' });
const answer = async (jwt, mission_id, ans) => {
  const r = await fetch(B + '/api/courses/check', { method: 'POST', headers: H(jwt), body: JSON.stringify({ mission_id, answer: ans }) });
  return { status: r.status, body: await r.json().catch(() => ({})) };
};
const C = '/courses/raspberry-pi-pico-2/';

// ภารกิจที่ล็อก (ด่าน 2 ไม่ฟรี) สำหรับทดสอบ
sql(`INSERT INTO lms_missions (id, course_id, level_id, order_index, slug, title, body_md, check_json, status) VALUES (900, 1, 2, 99, 'locked-one', 'Locked', 'SECRET-BODY', '{"type":"choice","question":"q","options":["a","b"],"answer":0}', 'published')`);

// 1) หน้าสาธารณะ
let r = await get('/courses/');
let t = await r.text();
check('/courses: แสดงหลักสูตรนำร่องและ "เร็ว ๆ นี้"', r.status === 200 && t.includes('Raspberry Pi Pico 2 ตั้งแต่ศูนย์') && t.includes('เร็ว ๆ นี้'));
check('/courses: เมนูมีลิงก์หลักสูตร', t.includes('href="/courses/"'));
r = await get(C);
check('หน้าหลักสูตร 200 และแสดงด่านล็อก', r.status === 200 && (await r.text()).includes('สำหรับผู้ซื้อสินค้า'));
check('หลักสูตร coming_soon: คนทั่วไปเข้าไม่ได้ (404)', (await get('/courses/esp32/')).status === 404);
check('หลักสูตร coming_soon: แอดมินดูตัวอย่างได้', (await get('/courses/esp32/', admin)).status === 200);
check('/courses/rules: มีข้อความเพดานต่างกันรายสินค้าและเปลี่ยนได้โดยไม่แจ้งล่วงหน้า', await get('/courses/rules/').then((x) => x.text()).then((s) => s.includes('เพดานการใช้เหรียญของสินค้าแต่ละรายการไม่เท่ากัน') && s.includes('โดยไม่ต้องแจ้งให้ทราบล่วงหน้า')));

// 2) เฉลยไม่หลุดไปหน้าเว็บ
const pages = [];
for (const { slug } of rows(`SELECT slug FROM lms_missions WHERE id BETWEEN 1 AND 5 ORDER BY id`)) {
  pages.push(await (await get(`${C}${slug}/`, learner)).text());
}
check('หน้าภารกิจฟรีเปิดได้และมีจุดตรวจ', pages.every((p) => p.includes('จุดตรวจ')));
const leak = pages.map((p) => p.match(/.{0,80}("answer"\s*:|"accept"\s*:|150000000|"min"\s*:|"max"\s*:).{0,40}/)?.[0]).filter(Boolean);
check('ไม่มีเฉลยในหน้าเว็บ (answer/accept/min/max)', leak.length === 0, leak.join(' | '));

// 3) ด่านล็อก
r = await get(`${C}locked-one/`, learner);
t = await r.text();
check('ภารกิจด่านล็อก: 403 และไม่แสดงเนื้อหา', r.status === 403 && !t.includes('SECRET-BODY'));
check('ภารกิจด่านล็อก: ส่งคำตอบไม่ได้ (403)', (await answer(learner, 900, 0)).status === 403);

// 4) ส่งคำตอบ
check('ไม่ล็อกอิน: 401', (await answer(null, 1, 1)).status === 401);
check('JWT ปลอม (secret ผิด): 401', (await answer(forged, 1, 1)).status === 401);
check('ข้ามภารกิจ (ทำข้อ 2 ก่อนข้อ 1): 409', (await answer(learner, 2, '150000000')).status === 409);
let a = await answer(learner, 1, 0);
check('ตอบผิด: ไม่ผ่าน ไม่ได้รางวัล', a.status === 200 && a.body.passed === false && rows(`SELECT COUNT(*) n FROM lms_rewards WHERE user_sub='learner-1'`)[0].n === 0);
check('answer เป็น string ของ choice ไม่ผ่าน', (await answer(learner, 1, '1')).body.passed === false);
a = await answer(learner, 1, 1);
check('ตอบถูก: ผ่าน +10 XP +5 เหรียญ', a.body.passed === true && a.body.xp === 10 && a.body.coins === 5 && a.body.nextHref === `${C}install-micropython/`);
a = await answer(learner, 1, 1);
check('ตอบซ้ำ: already และไม่ได้รางวัลซ้ำ', a.body.already === true && rows(`SELECT COUNT(*) n FROM lms_rewards WHERE user_sub='learner-1'`)[0].n === 1);
check('value: "150,000,000" ผ่าน', (await answer(learner, 2, '150,000,000')).body.passed === true);
check('ผู้เรียนอีกคนไม่ได้ความคืบหน้าของคนแรก', (await answer(learner2, 2, '150000000')).status === 409);
check('choice ภารกิจ 3', (await answer(learner, 3, 1)).body.passed === true);
check('range: "abc" ไม่ผ่าน', (await answer(learner, 4, 'abc')).body.passed === false);
check('range: "999" ไม่ผ่าน', (await answer(learner, 4, '999')).body.passed === false);
check('range: "31.5 °C" ผ่าน', (await answer(learner, 4, '31.5 °C')).body.passed === true);
a = await answer(learner, 5, 1);
check('จบด่านฟรี: ไม่ได้โบนัสจบหลักสูตร (ด่านอื่นยังไม่ครบ)', a.body.passed === true && a.body.courseCompleted === false && rows(`SELECT COUNT(*) n FROM lms_rewards WHERE source_ref LIKE 'course:%'`)[0].n === 0);
const tot = rows(`SELECT SUM(xp) xp, SUM(coins) coins FROM lms_rewards WHERE user_sub='learner-1'`)[0];
check('รางวัลรวม 100 XP / 50 เหรียญ', tot.xp === 100 && tot.coins === 50, JSON.stringify(tot));
t = await (await get('/courses/', learner)).text();
check('/courses แสดงยอดจากกระเป๋า piwd-os (50 เหรียญ, 5/6, วันหมดอายุ)', t.includes('เหรียญในกระเป๋า') && t.includes('>50<') && t.includes('5/20') && t.includes('จะหมดอายุ'));

// 4b) ระยะ 2 — ส่งเหรียญเข้ากระเป๋า piwd-os
check('piwd-os ได้รับเหรียญครบ 50 (mission:1-5) ไม่ซ้ำ', ledgerTotal('learner-1') === 50 && mock.ledger.get('learner-1').size === 5, JSON.stringify([...(mock.ledger.get('learner-1') ?? [])]));
check('lms_rewards ถูกทำเครื่องหมาย synced ทั้งหมด', rows(`SELECT COUNT(*) n FROM lms_rewards WHERE user_sub='learner-1' AND synced_at IS NULL`)[0].n === 0);
check('ทุกคำขอไป piwd-os ใช้ X-Internal-Api-Key ถูกต้อง', mock.badKey === 0 && mock.calls.length > 0);
mock.down = true;
a = await answer(learner2, 1, 1);
check('piwd-os ล่ม: ยังตอบผ่านและได้รางวัลในเครื่อง (รอส่ง)', a.body.passed === true && rows(`SELECT COUNT(*) n FROM lms_rewards WHERE user_sub='learner-2' AND synced_at IS NULL`)[0].n === 1);
t = await (await get('/courses/', learner2)).text();
check('piwd-os ล่ม: /courses แสดงยอดสะสมในเครื่องแทน', t.includes('เหรียญสะสม') && t.includes('>5<'));
mock.down = false;
t = await (await get('/courses/', learner2)).text();
check('piwd-os กลับมา: เปิด /courses แล้วส่งเหรียญที่ค้าง', ledgerTotal('learner-2') === 5 && rows(`SELECT COUNT(*) n FROM lms_rewards WHERE user_sub='learner-2' AND synced_at IS NULL`)[0].n === 0 && t.includes('เหรียญในกระเป๋า'));

// 4c) ระยะ 2 — สิทธิ์จากการซื้อ
const buyer = jwtFor({ sub: 'buyer-1', email: 'Buyer@Example.invalid', name: 'B', role: 'free' });
r = await get(`${C}locked-one/`, buyer);
check('ผู้ซื้อ (อีเมลตรงกับออเดอร์ ไม่สนตัวพิมพ์): เปิดภารกิจด่านล็อกได้', r.status === 200 && (await r.text()).includes('SECRET-BODY'));
check('ผู้ซื้อ: หน้าหลักสูตรแสดงด่าน "ปลดล็อกแล้ว"', (await (await get(C, buyer)).text()).includes('ปลดล็อกแล้ว'));
check('ผู้ซื้อ: ส่งคำตอบด่านล็อกได้ แต่ยังต้องผ่านตามลำดับ (409 ไม่ใช่ 403)', (await answer(buyer, 900, 0)).status === 409);
check('ผู้ไม่ได้ซื้อ: ยังล็อก (403)', (await get(`${C}locked-one/`, learner)).status === 403);

// 4d) ผู้ซื้อเล่นครบทุกภารกิจที่เผยแพร่ (ด่าน 1-4) → โบนัสจบหลักสูตร
sql(`UPDATE lms_missions SET status = 'draft' WHERE id = 900`);
const all = rows(`SELECT m.id, m.slug, m.check_json, m.coins FROM lms_missions m JOIN lms_levels l ON l.id = m.level_id WHERE m.course_id = 1 AND m.status = 'published' ORDER BY l.order_index, m.order_index`);
const correct = (c) => (c.type === 'choice' ? c.answer : c.type === 'value' ? c.accept[0] : String((c.min + c.max) / 2));
let walk = true, last = null, pagesOk = true;
for (const m of all) {
  const page = await get(`${C}${m.slug}/`, buyer);
  if (page.status !== 200) pagesOk = false;
  last = await answer(buyer, m.id, correct(JSON.parse(m.check_json)));
  if (last.body.passed !== true) { walk = false; console.log('  ไม่ผ่าน', m.slug, JSON.stringify(last)); }
}
check(`มีภารกิจเผยแพร่ครบ 19 ภารกิจ (ได้ ${all.length})`, all.length === 19);
check('ผู้ซื้อเปิดหน้าภารกิจได้ทุกหน้า (200)', pagesOk);
check('ผู้ซื้อตอบถูกผ่านครบทุกภารกิจตามลำดับ', walk);
check('ภารกิจสุดท้าย: จบหลักสูตร + โบนัส 150', last?.body.courseCompleted === true && last?.body.bonusCoins === 150 && last?.body.nextHref === null);
const missionCoins = all.reduce((s, m) => s + m.coins, 0);
check(`กระเป๋า piwd-os ของผู้ซื้อ = เหรียญภารกิจ ${missionCoins} + โบนัส 150`, ledgerTotal('buyer-1') === missionCoins + 150, String(ledgerTotal('buyer-1')));
const leak2 = [];
for (const m of all.slice(5)) {
  const html = await (await get(`${C}${m.slug}/`, buyer)).text();
  const hit = html.match(/.{0,60}("answer"\s*:|"accept"\s*:|"min"\s*:|"max"\s*:).{0,30}/);
  if (hit) leak2.push(`${m.slug}: ${hit[0]}`);
}
check('ด่าน 2-4: ไม่มีเฉลยในหน้าเว็บ', leak2.length === 0, leak2.join(' | '));
sql(`UPDATE lms_missions SET status = 'published' WHERE id = 900`);


// 5) แอดมิน API
check('admin API: ผู้เรียนทั่วไป 401', (await fetch(B + '/api/admin/courses', { headers: H(learner) })).status === 401);
check('admin API: แอดมิน GET 200', (await fetch(B + '/api/admin/courses', { headers: H(admin) })).status === 200);
const post = (body) => fetch(B + '/api/admin/courses', { method: 'POST', headers: H(admin), body: JSON.stringify(body) });
const base = { entity: 'mission', level_id: 1, order_index: 6, slug: 'xss-test', title: '<img src=x onerror=alert(1)>', body_md: '<script>alert(1)</script> hi', status: 'published' };
check('admin: check_json ผิดรูปแบบ → 400', (await post({ ...base, check_json: '{"type":"choice","question":"q","options":["a"],"answer":3}' })).status === 400);
check('admin: kit_json ผิดรูปแบบ → 400', (await post({ ...base, kit_json: '[{"name":"x","slug":"javascript:alert(1)"}]', check_json: '{"type":"value","question":"q","accept":["1"]}' })).status === 400);
r = await post({ ...base, check_json: '{"type":"value","question":"q","accept":["1"]}' });
check('admin: สร้างภารกิจ 201', r.status === 201);
t = await (await get(`${C}xss-test/`, learner)).text();
// ในค่า attribute ที่มีเครื่องหมายคำพูด (เช่น og:title) "<" ไม่เปิดแท็ก — ตรวจเฉพาะที่เป็นแท็กจริงนอก attribute
const raw = t.replace(/="[^"]*"/g, '=""').match(/.{0,60}(<img src=x onerror|<script>alert\(1\)<\/script>).{0,20}/)?.[0];
check('หน้าภารกิจ: ชื่อ/เนื้อหาที่มี HTML ถูก escape', !raw && t.includes('&lt;img src=x onerror=alert(1)&gt;'), raw ?? '');
check('admin: ลบภารกิจที่มีผู้เรียนแล้วไม่ได้ (409)', (await fetch(B + '/api/admin/courses?entity=mission&id=1', { method: 'DELETE', headers: H(admin) })).status === 409);
const newId = rows(`SELECT id FROM lms_missions WHERE slug='xss-test'`)[0].id;
check('admin: ลบภารกิจที่ยังไม่มีผู้เรียนได้ (204)', (await fetch(B + `/api/admin/courses?entity=mission&id=${newId}`, { method: 'DELETE', headers: H(admin) })).status === 204);
// แอดมินให้สิทธิ์รายอีเมล
check('admin grant: อีเมลผิด → 400', (await post({ entity: 'grant', course_id: 1, email: 'not-an-email' })).status === 400);
check('admin grant: หลักสูตรไม่มี → 400', (await post({ entity: 'grant', course_id: 999, email: 'l2@example.invalid' })).status === 400);
check('admin grant: ผู้เรียนทั่วไปให้สิทธิ์ไม่ได้ (401)', (await fetch(B + '/api/admin/courses', { method: 'POST', headers: H(learner), body: JSON.stringify({ entity: 'grant', course_id: 1, email: 'learner@example.invalid' }) })).status === 401);
check('admin grant: ให้สิทธิ์ L2@Example.invalid → 201', (await post({ entity: 'grant', course_id: 1, email: 'L2@Example.invalid', note: 'Shopee #123' })).status === 201);
check('admin grant: ผู้ได้รับสิทธิ์เปิดภารกิจด่านล็อกได้', (await get(`${C}locked-one/`, learner2)).status === 200);
check('admin grant: GET แสดงรายการสิทธิ์', (await (await fetch(B + '/api/admin/courses', { headers: H(admin) })).json()).grants.some((g) => g.email === 'l2@example.invalid' && g.created_by === 'a@example.invalid'));
check('admin grant: ยกเลิกสิทธิ์ (204) แล้วล็อกอีกครั้ง', (await fetch(B + '/api/admin/courses?entity=grant&id=1&email=l2%40example.invalid', { method: 'DELETE', headers: H(admin) })).status === 204 && (await get(`${C}locked-one/`, learner2)).status === 403);
check('/admin/courses: ผู้เรียนทั่วไปถูก redirect', [301, 302, 303, 307, 308].includes((await get('/admin/courses/', learner)).status));

mockServer.close();
console.log(failures ? `\n${failures} FAILED` : '\nALL PASS');
process.exit(failures ? 1 : 0);
