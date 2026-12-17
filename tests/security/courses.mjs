// ทดสอบระบบหลักสูตร (LMS ระยะ 1) — สิทธิ์ เฉลยไม่หลุด ลำดับภารกิจ รางวัลไม่ซ้ำ แอดมิน — รันผ่าน run.mjs
import crypto from 'node:crypto';
import http from 'node:http';
import { chromium } from 'playwright-core';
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
  if (u.pathname === '/internal/catalog/categories') return send(200, { categories: [{ id: 'c1', name: 'Microcontroller', parentId: null }, { id: 'c2', name: 'Sensor', parentId: 'c1' }] });
  if (u.pathname === '/internal/catalog/products') {
    const all = [{ sku: 'SBC-RPI-PICO2', name: 'Raspberry Pi Pico 2', slug: 'rpi-pico-2-sbc', price: 199, stock: 6 }, { sku: 'SEN-ENV-KYS-KS0430', name: 'Keyestudio DHT22', slug: 'keyestudio-ks0430', price: 150, stock: 10 }];
    const q = (u.searchParams.get('q') ?? '').toLowerCase();
    return send(200, { products: all.filter((p) => (!q || (p.name + p.sku).toLowerCase().includes(q)) && (u.searchParams.get('category') !== 'c2' || p.sku.includes('KS0430'))) });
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
// คลังสุ่มจริงสลับลำดับตัวเลือกต่อผู้เรียน — ตรึงโจทย์ข้อแรก + ลำดับเดิม เพื่อให้เทสต์ตอบด้วยดัชนีของตัวเลือกเดิมได้
const subOf = (jwt) => JSON.parse(Buffer.from(jwt.split('.')[1], 'base64url').toString()).sub;
const pin = (jwt, mission_id) => {
  const q = rows(`SELECT id, type, spec_json FROM lms_check_questions WHERE mission_id = ${mission_id} AND is_active = 1 ORDER BY position, rowid LIMIT 1`)[0];
  if (!q) return;
  const perm = q.type === 'choice' ? `'${JSON.stringify([...JSON.parse(q.spec_json).options.keys()])}'` : 'NULL';
  sql(`INSERT INTO lms_check_draws (user_sub, mission_id, q_id, perm, seen) VALUES ('${subOf(jwt)}', ${mission_id}, '${q.id}', ${perm}, '[]') ON CONFLICT(user_sub, mission_id) DO UPDATE SET q_id = excluded.q_id, perm = excluded.perm`);
};
const answer = async (jwt, mission_id, ans) => {
  if (jwt) pin(jwt, mission_id);
  const r = await fetch(B + '/api/courses/check', { method: 'POST', headers: H(jwt), body: JSON.stringify({ mission_id, answer: ans }) });
  return { status: r.status, body: await r.json().catch(() => ({})) };
};
const C = '/courses/raspberry-pi-pico-2/';

// ภารกิจที่ล็อก (ด่าน 2 ไม่ฟรี) สำหรับทดสอบ
sql(`INSERT INTO lms_missions (id, course_id, level_id, order_index, slug, title, body_md, check_json, status, coins) VALUES (900, 1, 2, 99, 'locked-one', 'Locked', 'SECRET-BODY', '{"type":"choice","question":"q","options":["a","b"],"answer":0}', 'published', 0)`);
sql(`INSERT INTO lms_check_questions (id, mission_id, position, type, question, spec_json) VALUES ('q900-0', 900, 0, 'choice', 'q', '{"options":["a","b"],"answer":0}')`);

// 1) หน้าสาธารณะ
let r = await get('/courses/');
let t = await r.text();
check('/courses: แสดงหลักสูตรนำร่องและ "เร็ว ๆ นี้"', r.status === 200 && t.includes('Raspberry Pi Pico 2 ตั้งแต่ศูนย์') && t.includes('เร็ว ๆ นี้'));
check('/courses: เมนูมีลิงก์หลักสูตร', t.includes('href="/courses/"'));
r = await get(C);
t = await r.text();
check('หน้าหลักสูตร 200: เล่นได้ทุกด่าน ไม่มีป้ายล็อก + ชวนซื้อบอร์ดของแล็บรับรางวัลเต็ม', r.status === 200 && !t.includes('สำหรับผู้ซื้อสินค้า') && !t.includes('ปลดล็อก') && t.includes('เมื่อซื้อบอร์ดของแล็บนี้จากร้านของเรา') && t.includes('ทุกคนได้รางวัลเต็ม'));
check('หลักสูตร coming_soon: คนทั่วไปเข้าไม่ได้ (404)', (await get('/courses/esp32-classic/')).status === 404);
check('หลักสูตร coming_soon: แอดมินดูตัวอย่างได้', (await get('/courses/esp32-classic/', admin)).status === 200);
check('/courses/rules: มีข้อความเพดานต่างกันรายสินค้าและเปลี่ยนได้โดยไม่แจ้งล่วงหน้า', await get('/courses/rules/').then((x) => x.text()).then((s) => s.includes('เพดานการใช้เหรียญของสินค้าแต่ละรายการไม่เท่ากัน') && s.includes('โดยไม่ต้องแจ้งให้ทราบล่วงหน้า')));

// 2) เฉลยไม่หลุดไปหน้าเว็บ
const pages = [];
for (const { slug } of rows(`SELECT slug FROM lms_missions WHERE id BETWEEN 1 AND 5 ORDER BY id`)) {
  pages.push(await (await get(`${C}${slug}/`, learner)).text());
}
check('หน้าภารกิจฟรีเปิดได้และมีจุดตรวจ', pages.every((p) => p.includes('เช็กพอยต์')));
const leak = pages.map((p) => p.match(/.{0,80}("answer"\s*:|"accept"\s*:|150000000|"min"\s*:|"max"\s*:).{0,40}/)?.[0]).filter(Boolean);
check('ไม่มีเฉลยในหน้าเว็บ (answer/accept/min/max)', leak.length === 0, leak.join(' | '));

// 3) ด่านที่ไม่ฟรี — เปิดให้ทุกคน (นโยบาย 14 ธ.ค. 2569) แต่ยังต้องผ่านตามลำดับ
r = await get(`${C}locked-one/`, learner);
t = await r.text();
check('ภารกิจด่านไม่ฟรี: ผู้ไม่ได้ซื้อเปิดได้ (200) เห็นเนื้อหา ไม่มีข้อความเงื่อนไขการซื้อ', r.status === 200 && t.includes('SECRET-BODY') && !t.includes('สำหรับผู้ซื้อสินค้า'));
check('ภารกิจด่านไม่ฟรี: ส่งคำตอบได้แต่ต้องผ่านตามลำดับ (409 ไม่ใช่ 403)', (await answer(learner, 900, 0)).status === 409);
const correct = (c) => (c.type === 'choice' ? c.answer : c.type === 'value' ? c.accept[0] : String((c.min + c.max) / 2));

// 4) ส่งคำตอบ
check('ไม่ล็อกอิน: 401', (await answer(null, 1, 1)).status === 401);
check('JWT ปลอม (secret ผิด): 401', (await answer(forged, 1, 1)).status === 401);
check('ข้ามภารกิจ (ทำข้อ 2 ก่อนข้อ 1): 409', (await answer(learner, 2, '150000000')).status === 409);
let a = await answer(learner, 1, 0);
check('ตอบผิด: ไม่ผ่าน ไม่ได้รางวัล', a.status === 200 && a.body.passed === false && rows(`SELECT COUNT(*) n FROM lms_rewards WHERE user_sub='learner-1'`)[0].n === 0);
check('answer เป็น string ของ choice ไม่ผ่าน', (await answer(learner, 1, '1')).body.passed === false);
a = await answer(learner, 1, 1);
check('ตอบถูก: ผ่าน +10 XP +3 เหรียญ (งบใหม่ 300)', a.body.passed === true && a.body.xp === 10 && a.body.coins === 3 && a.body.nextHref === `${C}install-micropython/`);
a = await answer(learner, 1, 1);
check('ตอบซ้ำ (โหมดทบทวน): already+review และไม่ได้รางวัลซ้ำ', a.body.already === true && a.body.review === true && a.body.coins === 0 && rows(`SELECT COUNT(*) n FROM lms_rewards WHERE user_sub='learner-1'`)[0].n === 1);
check('โหมดทบทวน: ตอบผิดได้ผล "ไม่ผ่าน" (ไม่ล้างสถานะผ่าน)', (await answer(learner, 1, 0)).body.passed === false && rows(`SELECT status FROM lms_progress WHERE user_sub='learner-1' AND mission_id=1`)[0].status === 'passed');
check('value: "150,000,000" ผ่าน', (await answer(learner, 2, '150,000,000')).body.passed === true);
check('ผู้เรียนอีกคนไม่ได้ความคืบหน้าของคนแรก', (await answer(learner2, 2, '150000000')).status === 409);
check('choice ภารกิจ 3', (await answer(learner, 3, 1)).body.passed === true);
check('range: "abc" ไม่ผ่าน', (await answer(learner, 4, 'abc')).body.passed === false);
check('range: "999" ไม่ผ่าน', (await answer(learner, 4, '999')).body.passed === false);
check('range: "31.5 °C" ผ่าน', (await answer(learner, 4, '31.5 °C')).body.passed === true);
a = await answer(learner, 5, 1);
check('จบด่านฟรี: ไม่ได้โบนัสจบหลักสูตร (ด่านอื่นยังไม่ครบ)', a.body.passed === true && a.body.courseCompleted === false && rows(`SELECT COUNT(*) n FROM lms_rewards WHERE source_ref LIKE 'course:%'`)[0].n === 0);
const tot = rows(`SELECT SUM(xp) xp, SUM(coins) coins FROM lms_rewards WHERE user_sub='learner-1'`)[0];
check('รางวัลรวม 100 XP / 17 เหรียญ (ด่าน 1 ตามสูตร)', tot.xp === 100 && tot.coins === 17, JSON.stringify(tot));
t = await (await get('/courses/', learner)).text();
check('/courses แสดงยอดจากกระเป๋า piwd-os (17 เหรียญ, 5/20, วันหมดอายุ)', t.includes('เหรียญในกระเป๋า') && t.includes('>17<') && t.includes('5/20') && t.includes('จะหมดอายุ'));

// 4b) ระยะ 2 — ส่งเหรียญเข้ากระเป๋า piwd-os
check('piwd-os ได้รับเหรียญครบ 17 (mission:1-5) ไม่ซ้ำ', ledgerTotal('learner-1') === 17 && mock.ledger.get('learner-1').size === 5, JSON.stringify([...(mock.ledger.get('learner-1') ?? [])]));
check('lms_rewards ถูกทำเครื่องหมาย synced ทั้งหมด', rows(`SELECT COUNT(*) n FROM lms_rewards WHERE user_sub='learner-1' AND synced_at IS NULL`)[0].n === 0);
check('ทุกคำขอไป piwd-os ใช้ X-Internal-Api-Key ถูกต้อง', mock.badKey === 0 && mock.calls.length > 0);
mock.down = true;
a = await answer(learner2, 1, 1);
check('piwd-os ล่ม: ยังตอบผ่านและได้รางวัลในเครื่อง (รอส่ง)', a.body.passed === true && rows(`SELECT COUNT(*) n FROM lms_rewards WHERE user_sub='learner-2' AND synced_at IS NULL`)[0].n === 1);
t = await (await get('/courses/', learner2)).text();
check('piwd-os ล่ม: /courses แสดงยอดสะสมในเครื่องแทน', t.includes('เหรียญสะสม') && t.includes('>3<'));
mock.down = false;
t = await (await get('/courses/', learner2)).text();
check('piwd-os กลับมา: เปิด /courses แล้วส่งเหรียญที่ค้าง', ledgerTotal('learner-2') === 3 && rows(`SELECT COUNT(*) n FROM lms_rewards WHERE user_sub='learner-2' AND synced_at IS NULL`)[0].n === 0 && t.includes('เหรียญในกระเป๋า'));

// 4b2) ด่านที่ไม่ฟรี: ผู้ไม่ได้ซื้อได้รางวัลมาตรฐาน (XP 50% เหรียญ 25%) · ได้สิทธิ์ทีหลังได้ส่วนต่างย้อนหลัง
const m6 = rows(`SELECT id, slug, xp, coins, check_json FROM lms_missions WHERE course_id = 1 AND level_id = 2 AND order_index = 1`)[0];
t = await (await get(`${C}${m6.slug}/`, learner)).text();
check('หน้าภารกิจด่าน 2 (ผู้ไม่ได้ซื้อ): แสดงรางวัลมาตรฐาน +10 XP +1 เหรียญ และชวนซื้อรับเต็ม +20 XP +5 เหรียญ', t.includes('+10 XP') && t.includes('+1 เหรียญ') && t.includes('รับรางวัลเต็ม +20 XP +5 เหรียญ'));
a = await answer(learner, m6.id, correct(JSON.parse(m6.check_json)));
check('ผ่านด่าน 2 โดยไม่ได้ซื้อ: ได้ 10 XP / 1 เหรียญ (จาก 20 / 5)', a.body.passed === true && a.body.xp === 10 && a.body.coins === 1, JSON.stringify(a.body));
check('admin grant ให้ learner → 201', (await fetch(B + '/api/admin/courses', { method: 'POST', headers: H(admin), body: JSON.stringify({ entity: 'grant', course_id: 1, email: 'learner@example.invalid' }) })).status === 201);
t = await (await get(C, learner)).text();
const topup = rows(`SELECT xp, coins FROM lms_rewards WHERE user_sub='learner-1' AND source_ref='topup-mission:${m6.id}'`);
check('ได้สิทธิ์ทีหลัง: เปิดหน้าแล็บแล้วได้ส่วนต่าง topup-mission (10 XP / 4 เหรียญ) ครั้งเดียว', topup.length === 1 && topup[0].xp === 10 && topup[0].coins === 4, JSON.stringify(topup));
await get(C, learner);
check('topup ไม่ซ้ำเมื่อเปิดหน้าอีกครั้ง', rows(`SELECT COUNT(*) n FROM lms_rewards WHERE user_sub='learner-1' AND source_ref LIKE 'topup-%'`)[0].n === 1);
check('admin grant: ยกเลิกสิทธิ์ learner (204)', (await fetch(B + '/api/admin/courses?entity=grant&id=1&email=learner%40example.invalid', { method: 'DELETE', headers: H(admin) })).status === 204);

// 4c) ระยะ 2 — สิทธิ์จากการซื้อ
const buyer = jwtFor({ sub: 'buyer-1', email: 'Buyer@Example.invalid', name: 'B', role: 'free' });
r = await get(`${C}locked-one/`, buyer);
check('ผู้ซื้อ (อีเมลตรงกับออเดอร์ ไม่สนตัวพิมพ์): เปิดภารกิจด่าน 2 ได้', r.status === 200 && (await r.text()).includes('SECRET-BODY'));
t = await (await get(`${C}${m6.slug}/`, buyer)).text();
check('ผู้ซื้อ: หน้าภารกิจด่าน 2 แสดงรางวัลเต็ม +20 XP +5 เหรียญ ไม่มีข้อความชวนซื้อ', t.includes('+20 XP') && t.includes('+5 เหรียญ') && !t.includes('class="upsell'));
check('ผู้ซื้อ: หน้าแล็บแสดง "คุณมีบอร์ดของแล็บนี้แล้ว"', (await (await get(C, buyer)).text()).includes('คุณมีบอร์ดของแล็บนี้แล้ว'));
// รางวัลเต็มนับเฉพาะบอร์ดของแล็บนั้น: ผู้ซื้อ Pico 2 เข้าแล็บ Pi 5 (ด่าน 2) ยังได้รางวัลมาตรฐาน
const pi5m = rows(`SELECT m.slug FROM lms_missions m JOIN lms_levels l ON l.id = m.level_id WHERE m.course_id = 4 AND l.order_index = 2 AND m.order_index = 1`)[0];
t = await (await get(`/courses/raspberry-pi-5/${pi5m.slug}/`, buyer)).text();
check('ผู้ซื้อ Pico 2: แล็บ Pi 5 ด่าน 2 ยังเป็นรางวัลมาตรฐาน (+10 XP) และชวนซื้อบอร์ด Pi 5', t.includes('+10 XP') && t.includes('รับรางวัลเต็ม +20 XP') && t.includes('Raspberry Pi 5'));
check('ผู้ซื้อ: ส่งคำตอบได้ แต่ยังต้องผ่านตามลำดับ (409)', (await answer(buyer, 900, 0)).status === 409);

// 4d) ผู้ซื้อเล่นครบทุกภารกิจที่เผยแพร่ (ด่าน 1-4) → โบนัสจบหลักสูตร
sql(`UPDATE lms_missions SET status = 'draft' WHERE id = 900`);
const all = rows(`SELECT m.id, m.slug, m.check_json, m.coins FROM lms_missions m JOIN lms_levels l ON l.id = m.level_id WHERE m.course_id = 1 AND m.status = 'published' ORDER BY l.order_index, m.order_index`);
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
check('ภารกิจสุดท้าย: จบหลักสูตร + โบนัส 45', last?.body.courseCompleted === true && last?.body.bonusCoins === 45 && last?.body.nextHref === null);
const missionCoins = all.reduce((s, m) => s + m.coins, 0);
check(`จบหลักสูตรครบได้ 300 เหรียญพอดี (ภารกิจ ${missionCoins} + โบนัส 45)`, ledgerTotal('buyer-1') === 300 && missionCoins === 255, String(ledgerTotal('buyer-1')));
const lvCoins = rows(`SELECT l.order_index lv, SUM(m.coins) c FROM lms_missions m JOIN lms_levels l ON l.id = m.level_id WHERE m.course_id = 1 AND m.status = 'published' GROUP BY l.order_index ORDER BY l.order_index`).map((r) => r.c);
check('เหรียญเพิ่มแบบ exponential ตามด่าน 17 / 34 / 68 / 136', JSON.stringify(lvCoins) === '[17,34,68,136]', JSON.stringify(lvCoins));
r = await fetch(B + '/api/courses/restart', { method: 'POST', headers: H(buyer), body: JSON.stringify({ course_id: 1 }) });
check('เริ่มหลักสูตรใหม่: ล้างสถานะผ่าน 19 ภารกิจ', r.status === 200 && (await r.json()).cleared === 19);
a = await answer(buyer, all[0].id, correct(JSON.parse(all[0].check_json)));
check('ผ่านซ้ำหลังเริ่มใหม่: ไม่ได้เหรียญ/XP เพิ่ม และกระเป๋ายังเป็น 300', a.body.passed === true && !a.body.already && a.body.coins === 0 && a.body.xp === 0 && ledgerTotal('buyer-1') === 300 && rows(`SELECT COUNT(*) n FROM lms_rewards WHERE user_sub='buyer-1'`)[0].n === 20);
check('เริ่มใหม่ไม่ล็อกอิน: 401', (await fetch(B + '/api/courses/restart', { method: 'POST', headers: H(null), body: JSON.stringify({ course_id: 1 }) })).status === 401);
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
{ const g = await fetch(B + '/api/admin/courses', { headers: H(admin) }); check('admin API: แอดมิน GET 200', g.status === 200, g.status === 200 ? '' : (await g.text()).slice(0, 300)); }
const post = (body) => fetch(B + '/api/admin/courses', { method: 'POST', headers: H(admin), body: JSON.stringify(body) });
const base = { entity: 'mission', level_id: 1, order_index: 6, slug: 'xss-test', title: '<img src=x onerror=alert(1)>', body_md: '<script>alert(1)</script> hi', status: 'published', coins: 0 };
// คลังคำถาม: สร้างภารกิจเป็น draft → เพิ่มโจทย์ (entity question) → เผยแพร่ได้เมื่อมี ≥ 5 ข้อที่ใช้งานอยู่
const addQ = (mission_id, i = 0, extra = {}) => post({ entity: 'question', mission_id, type: 'value', question: `โจทย์ ${i}`, accept: [String(i + 1)], ...extra });
const withQs = async (body, specs) => {
  const id = (await (await post({ ...body, status: 'draft' })).json()).id;
  for (const [i, spec] of specs.entries()) await post({ entity: 'question', mission_id: id, ...spec, question: spec.question ?? `โจทย์ ${i}` });
  // เผยแพร่ผ่าน workflow: draft → in_review → approved → published (หยุดที่ขั้นแรกที่ถูกปฏิเสธ แล้วคืน response นั้น)
  const publish = async () => {
    const order = ['draft', 'in_review', 'approved', 'published'];
    let r = new Response('{}', { status: 200 });
    for (const to of order.slice(1)) {
      if (order.indexOf(rows(`SELECT status FROM lms_missions WHERE id = ${id}`)[0].status) >= order.indexOf(to)) continue;
      r = await post({ entity: 'mission_status', id, to });
      if (r.status !== 200) return r;
    }
    return r;
  };
  return { id, publish };
};
const fiveValue = Array.from({ length: 5 }, (_, i) => ({ type: 'value', question: `โจทย์ ${i}`, accept: ['1'] }));
check('admin question: โจทย์ผิดรูปแบบ (ตัวเลือก 1 ข้อ) → 400', (await post({ entity: 'question', mission_id: 1, type: 'choice', question: 'q', options: ['a'], answer: 0 })).status === 400);
check('admin: kit_json ผิดรูปแบบ → 400', (await post({ ...base, kit_json: '[{"name":"x","slug":"javascript:alert(1)"}]' })).status === 400);
r = await post({ ...base, status: 'published' });
check('admin: สร้างภารกิจใหม่พร้อม status=published ตรง ๆ ไม่ได้ (400 — ต้องผ่าน workflow)', r.status === 400);
const empty = await withQs({ ...base, slug: 'empty-q', order_index: 7 }, []);
r = await empty.publish();
check('admin: ภารกิจที่ยังไม่มีโจทย์ ส่งตรวจได้แต่อนุมัติไม่ได้ (409 ต้อง ≥ 5 ข้อ)', r.status === 409 && (await r.json()).error.includes('5') && rows(`SELECT status FROM lms_missions WHERE id = ${empty.id}`)[0].status === 'in_review');
const xm = await withQs(base, fiveValue.slice(0, 4));
check('admin: มีโจทย์ที่ใช้งานอยู่ 4 ข้อ ยังอนุมัติ/เผยแพร่ไม่ได้ (409)', (await xm.publish()).status === 409);
check('admin question: โจทย์ซ้ำในภารกิจเดียว → 409', (await post({ entity: 'question', mission_id: xm.id, ...fiveValue[0] })).status === 409);
check('admin question: ผู้เรียนทั่วไปเพิ่มโจทย์ไม่ได้ (401)', (await fetch(B + '/api/admin/courses', { method: 'POST', headers: H(learner), body: JSON.stringify({ entity: 'question', mission_id: xm.id, ...fiveValue[4] }) })).status === 401);
r = await addQ(xm.id, 4, { question: 'โจทย์ 4', explanation: 'SECRET-EXPLANATION', difficulty: 'hard', learning_objective: 'OBJ-SECRET' });
check('admin question: เพิ่มข้อที่ 5 → 201', r.status === 201);
const q5 = (await r.json()).id;
r = await xm.publish();
check('admin: ครบ 5 ข้อ เผยแพร่ภารกิจได้ (200)', r.status === 200 || r.status === 201);
check('admin question: เผยแพร่แล้วปิดใช้งานข้อ → เหลือ 4 ไม่ได้ (409)', (await post({ entity: 'question', id: q5, mission_id: xm.id, type: 'value', question: 'โจทย์ 4', accept: ['5'], is_active: false })).status === 409);
check('admin question: เผยแพร่แล้วลบข้อ → เหลือ 4 ไม่ได้ (409)', (await fetch(B + `/api/admin/courses?entity=question&id=${q5}`, { method: 'DELETE', headers: H(admin) })).status === 409);
const editQ = { entity: 'question', id: q5, mission_id: xm.id, type: 'value', question: 'โจทย์ 4 (แก้)', accept: ['SENTINEL-ACCEPT-5'], explanation: 'SECRET-EXPLANATION', difficulty: 'hard', learning_objective: 'OBJ-SECRET' };
r = await post(editQ);
check('admin question: เผยแพร่แล้วแก้โจทย์ต้องยืนยันเขียนทับ (409 needs_confirm)', r.status === 409 && (await r.json()).needs_confirm === true);
check('admin question: ยืนยันเขียนทับแล้วแก้ข้อความโจทย์ได้ (id คงเดิม)', (await post({ ...editQ, confirm_overwrite: true })).status === 200);
const adminData = await (await fetch(B + '/api/admin/courses', { headers: H(admin) })).json();
check('admin GET: มี questions (พร้อมเฉลย) และ min_questions = 5', adminData.min_questions === 5 && adminData.questions.some((q) => q.id === q5 && q.explanation === 'SECRET-EXPLANATION' && q.difficulty === 'hard'));
check('admin GET: gaps รายงานภารกิจที่เผยแพร่แล้วแต่ <5 ข้อ (ภารกิจเก่าของหลักสูตร 1)', adminData.gaps.length > 0 && adminData.gaps.every((g) => g.active < 5) && !adminData.gaps.some((g) => g.mission_id === xm.id));

// ----- workflow ตรวจ/อนุมัติ + ยืนยันเขียนทับ + นำเข้า/ส่งออก (ขั้น D) -----
const { status: _drop, ...baseNoStatus } = base;
const wf = (id, to, note) => post({ entity: 'mission_status', id, to, note });
check('workflow: ผู้เรียนทั่วไปเปลี่ยนสถานะไม่ได้ (401)', (await fetch(B + '/api/admin/courses', { method: 'POST', headers: H(learner), body: JSON.stringify({ entity: 'mission_status', id: xm.id, to: 'draft' }) })).status === 401);
check('workflow: เผยแพร่แล้วข้ามไป in_review ไม่ได้ (409)', (await wf(xm.id, 'in_review')).status === 409);
check('workflow: to ไม่ถูกต้อง → 409/400', [400, 409].includes((await wf(xm.id, 'nonsense')).status));
const wfm = await withQs({ ...base, slug: 'wf-test', order_index: 8 }, fiveValue);
check('workflow: draft → in_review (200)', (await wf(wfm.id, 'in_review')).status === 200);
check('workflow: ปฏิเสธโดยไม่ระบุเหตุผล → 409', (await wf(wfm.id, 'draft')).status === 409);
check('workflow: ปฏิเสธพร้อมเหตุผล → draft และเก็บเหตุผล', (await wf(wfm.id, 'draft', 'โจทย์ข้อ 2 กำกวม')).status === 200 && rows(`SELECT status, review_note FROM lms_missions WHERE id = ${wfm.id}`)[0].review_note === 'โจทย์ข้อ 2 กำกวม');
await wf(wfm.id, 'in_review'); await wf(wfm.id, 'approved');
check('workflow: แก้ภารกิจที่อนุมัติแล้ว → กลับเป็น draft (ต้องตรวจใหม่)', (await post({ ...baseNoStatus, id: wfm.id, slug: 'wf-test', order_index: 8, title: 'แก้หลังอนุมัติ' })).status === 200 && rows(`SELECT status, approved_by FROM lms_missions WHERE id = ${wfm.id}`)[0].status === 'draft');
check('workflow: บันทึกฟอร์มพร้อมส่ง status อื่นที่ไม่ใช่สถานะปัจจุบัน → 400', (await post({ ...base, id: wfm.id, slug: 'wf-test', order_index: 8, status: 'published' })).status === 400);
await xm.publish();
r = await post({ ...baseNoStatus, id: xm.id, summary: 'สรุปที่แก้' });
check('เผยแพร่แล้วแก้เนื้อหาภารกิจต้องยืนยันเขียนทับ (409 needs_confirm) และยังไม่เปลี่ยน', r.status === 409 && (await r.json()).needs_confirm === true && rows(`SELECT summary FROM lms_missions WHERE id = ${xm.id}`)[0].summary !== 'สรุปที่แก้');
check('ยืนยันเขียนทับแล้วแก้ได้ และยังเผยแพร่อยู่', (await post({ ...baseNoStatus, id: xm.id, summary: 'สรุปที่แก้', confirm_overwrite: true })).status === 200 && rows(`SELECT status FROM lms_missions WHERE id = ${xm.id}`)[0].status === 'published');
const logRows = rows(`SELECT action, from_status, to_status, actor FROM lms_content_log WHERE mission_id = ${wfm.id} ORDER BY id`);
check('workflow: log บันทึกครบ (ผู้ทำ, from/to) ไม่ซ้ำ', logRows.length === 5 && logRows.every((l) => l.actor === 'a@example.invalid') && logRows.at(-1).action === 'demote', JSON.stringify(logRows));
check('admin GET: log สำหรับแอดมิน', (await (await fetch(B + '/api/admin/courses', { headers: H(admin) })).json()).log.some((l) => l.mission_id === wfm.id));
// ส่งออก
check('export: ผู้เรียนทั่วไป 401', (await fetch(B + '/api/admin/courses?export=1', { headers: H(learner) })).status === 401);
check('export: ไม่พบหลักสูตร 404', (await fetch(B + '/api/admin/courses?export=99999', { headers: H(admin) })).status === 404);
r = await fetch(B + '/api/admin/courses?export=1', { headers: H(admin) });
const exported = await r.json();
check('export: ไฟล์ JSON มี format/version และโจทย์พร้อมเฉลยเฉพาะแอดมิน', r.status === 200 && exported.format === 'bs4u-lms-content' && exported.version === 1 && exported.levels.length >= 2 && exported.levels[0].missions[0].questions.length >= 1 && (r.headers.get('content-disposition') ?? '').includes('attachment'));
// นำเข้า (ใช้หลักสูตรสมมติ imp-course — ไม่แตะหลักสูตรจริงที่เทสต์อื่นใช้ต่อ)
const impDoc = () => ({ format: 'bs4u-lms-content', version: 1, course: { slug: 'imp-course', title: 'นำเข้า', board: 'Test', completion_coins: 10, completion_xp: 50 },
  levels: [{ order_index: 1, title: 'ด่าน 1', is_free: true, missions: [{ order_index: 1, slug: 'imp-a', title: 'IA', body_md: 'IA body', xp: 5, coins: 10,
    questions: fiveValue.map((q) => ({ ...q, difficulty: 'easy' })) }] }] });
const importPost = (data, extra = {}) => post({ entity: 'import', data, ...extra });
r = await importPost(impDoc(), { dry_run: true });
let rep = await r.json();
check('import: dry-run รายงานผล ไม่เขียนข้อมูล (ไม่สร้างหลักสูตร)', r.status === 200 && rep.ok === true && rep.dry_run === true && rep.totals.missions_create === 1 && rep.totals.questions_create === 5 && rows(`SELECT COUNT(*) n FROM lms_courses WHERE slug = 'imp-course'`)[0].n === 0);
check('import: ไฟล์ผิดรูปแบบ → 400 พร้อมรายการ error และไม่เขียน', await (async () => { const bad = impDoc(); bad.levels[0].missions[0].slug = 'Bad Slug'; const x = await importPost(bad); const j = await x.json(); return x.status === 400 && j.errors.length > 0 && rows(`SELECT COUNT(*) n FROM lms_courses WHERE slug = 'imp-course'`)[0].n === 0; })());
check('import: ผู้เรียนทั่วไป 401', (await fetch(B + '/api/admin/courses', { method: 'POST', headers: H(learner), body: JSON.stringify({ entity: 'import', data: impDoc() }) })).status === 401);
r = await importPost(impDoc());
check('import: สร้างหลักสูตรใหม่ (draft) พร้อมภารกิจ draft และโจทย์ 5 ข้อ (201)', r.status === 201 && rows(`SELECT status FROM lms_courses WHERE slug = 'imp-course'`)[0].status === 'draft' && rows(`SELECT m.status, (SELECT COUNT(*) FROM lms_check_questions q WHERE q.mission_id = m.id) n FROM lms_missions m WHERE m.slug = 'imp-a'`).every((x) => x.status === 'draft' && x.n === 5));
const impId = rows(`SELECT id FROM lms_missions WHERE slug = 'imp-a'`)[0].id;
const impWf = async (to) => (await post({ entity: 'mission_status', id: impId, to })).status;
check('import: ภารกิจที่นำเข้าต้องผ่าน workflow ก่อนเผยแพร่ (ข้าม draft→published ไม่ได้)', (await impWf('published')) === 409);
await impWf('in_review'); await impWf('approved');
check('import: ผ่าน workflow แล้วเผยแพร่ได้', (await impWf('published')) === 200);
const changed = impDoc(); changed.levels[0].missions[0].title = 'IA แก้ไข';
r = await importPost(changed);
check('import: ไฟล์ที่ทับภารกิจที่เผยแพร่อยู่ ต้อง confirm (409 needs_confirm) และยังไม่เขียน', r.status === 409 && (await r.json()).needs_confirm === true && rows(`SELECT title, status FROM lms_missions WHERE id = ${impId}`)[0].title === 'IA' && rows(`SELECT status FROM lms_missions WHERE id = ${impId}`)[0].status === 'published');
r = await importPost(changed, { confirm_overwrite: true });
check('import: ยืนยันแล้วเขียนทับได้ (201) ภารกิจกลับเป็น draft โจทย์ไม่ซ้ำ (จับคู่ด้วยข้อความ)', r.status === 201 && rows(`SELECT title, status FROM lms_missions WHERE id = ${impId}`)[0].title === 'IA แก้ไข' && rows(`SELECT status FROM lms_missions WHERE id = ${impId}`)[0].status === 'draft' && rows(`SELECT COUNT(*) n FROM lms_check_questions WHERE mission_id = ${impId}`)[0].n === 5);
check('import: บันทึก log การนำเข้า', rows(`SELECT COUNT(*) n FROM lms_content_log WHERE mission_id = ${impId} AND action = 'import'`)[0].n === 2);
check('import: ส่งออกแล้วนำเข้ากลับ (ไฟล์จาก export) ผ่านการตรวจ', await (async () => { const ex = await (await fetch(B + `/api/admin/courses?export=${rows(`SELECT id FROM lms_courses WHERE slug = 'imp-course'`)[0].id}`, { headers: H(admin) })).json(); const x = await importPost(ex, { dry_run: true }); const j = await x.json(); return x.status === 200 && j.ok && j.totals.missions_update === 1 && j.totals.questions_update === 5; })());
t = await (await get(`${C}xss-test/`, learner)).text();
const answerLeaks = ['SECRET-EXPLANATION', 'OBJ-SECRET', 'SENTINEL-ACCEPT-5', 'spec_json'].filter((x) => t.includes(x));
check('หน้าภารกิจ: ไม่มีเฉลย/คำอธิบายเฉลย/เป้าหมายการเรียนรู้ หลุดไปหน้าเว็บ', answerLeaks.length === 0, answerLeaks.join(','));
// ในค่า attribute ที่มีเครื่องหมายคำพูด (เช่น og:title) "<" ไม่เปิดแท็ก — ตรวจเฉพาะที่เป็นแท็กจริงนอก attribute
const raw = t.replace(/="[^"]*"/g, '=""').match(/.{0,60}(<img src=x onerror|<script>alert\(1\)<\/script>).{0,20}/)?.[0];
check('หน้าภารกิจ: ชื่อ/เนื้อหาที่มี HTML ถูก escape', !raw && t.includes('&lt;img src=x onerror=alert(1)&gt;'), raw ?? '');
check('admin: ลบภารกิจที่มีผู้เรียนแล้วไม่ได้ (409)', (await fetch(B + '/api/admin/courses?entity=mission&id=1', { method: 'DELETE', headers: H(admin) })).status === 409);
const newId = xm.id;
check('admin: ลบภารกิจที่ยังไม่มีผู้เรียนได้ (204)', (await fetch(B + `/api/admin/courses?entity=mission&id=${newId}`, { method: 'DELETE', headers: H(admin) })).status === 204);
// แอดมินให้สิทธิ์รายอีเมล
check('admin grant: อีเมลผิด → 400', (await post({ entity: 'grant', course_id: 1, email: 'not-an-email' })).status === 400);
check('admin grant: หลักสูตรไม่มี → 400', (await post({ entity: 'grant', course_id: 999, email: 'l2@example.invalid' })).status === 400);
check('admin grant: ผู้เรียนทั่วไปให้สิทธิ์ไม่ได้ (401)', (await fetch(B + '/api/admin/courses', { method: 'POST', headers: H(learner), body: JSON.stringify({ entity: 'grant', course_id: 1, email: 'learner@example.invalid' }) })).status === 401);
check('admin grant: ให้สิทธิ์ L2@Example.invalid → 201', (await post({ entity: 'grant', course_id: 1, email: 'L2@Example.invalid', note: 'ออเดอร์หน้าร้าน #123' })).status === 201);
check('admin grant: ผู้ได้รับสิทธิ์เห็นรางวัลเต็มในด่าน 2', (await (await get(`${C}${m6.slug}/`, learner2)).text()).includes('+20 XP'));
check('admin grant: GET แสดงรายการสิทธิ์', (await (await fetch(B + '/api/admin/courses', { headers: H(admin) })).json()).grants.some((g) => g.email === 'l2@example.invalid' && g.created_by === 'a@example.invalid'));
check('admin grant: ยกเลิกสิทธิ์ (204) แล้วกลับเป็นรางวัลมาตรฐาน', (await fetch(B + '/api/admin/courses?entity=grant&id=1&email=l2%40example.invalid', { method: 'DELETE', headers: H(admin) })).status === 204 && (await (await get(`${C}${m6.slug}/`, learner2)).text()).includes('+10 XP'));
// งบเหรียญ 300 + สูตรอัตโนมัติ
sql(`DELETE FROM lms_missions WHERE id IN (900, ${empty.id}, ${wfm.id})`);
check('admin: เหรียญภารกิจทำให้เกินงบ 300 → 400', (await post({ entity: 'mission', id: 1, level_id: 1, order_index: 1, slug: 'meet-pico-2', title: 'x', body_md: 'x', status: 'published', coins: 10 })).status === 400);
check('admin: โบนัสจบทำให้เกินงบ 300 → 400', (await post({ entity: 'course', id: 1, slug: 'raspberry-pi-pico-2', title: 'Pico', board: 'Pico', status: 'published', completion_coins: 46 })).status === 400);
r = await post({ entity: 'coin_plan', course_id: 1 });
const planBody = await r.json();
const dbCoins = Object.fromEntries(rows(`SELECT id, coins FROM lms_missions WHERE course_id = 1`).map((x) => [x.id, x.coins]));
check('coin_plan: สูตรให้ค่าเท่ากับ migration 0010 (รวม 300)', r.status === 200 && planBody.total === 300 && planBody.completion === 45 && planBody.missions.every((m) => dbCoins[m.id] === m.coins), JSON.stringify(planBody.missions?.filter((m) => dbCoins[m.id] !== m.coins)));
check('coin_plan: ผู้เรียนทั่วไปเรียกไม่ได้ (401)', (await fetch(B + '/api/admin/courses', { method: 'POST', headers: H(learner), body: JSON.stringify({ entity: 'coin_plan', course_id: 1, apply: true }) })).status === 401);

// ----- ขั้น E: หน้าผู้เรียน + SEO -----
sql(`UPDATE lms_courses SET seo_title = 'แล็บ Pico 2 SEO-TITLE-TEST', seo_description = 'SEO-DESC-TEST', objectives_json = '["OBJ-ONE","OBJ-TWO"]', prerequisites_json = '["PRE-ONE"]' WHERE id = 1`);
sql(`UPDATE lms_levels SET difficulty = 'hard', objectives_json = '["LV-GOAL"]', completion_criteria = 'CRITERIA-TEST' WHERE course_id = 1 AND order_index = 2`);
const e1 = rows(`SELECT slug FROM lms_missions WHERE course_id = 1 AND level_id = (SELECT id FROM lms_levels WHERE course_id = 1 AND order_index = 2) ORDER BY order_index LIMIT 1`)[0].slug;
sql(`UPDATE lms_missions SET difficulty = 'medium', software_json = '["Thonny","SOFT-TEST"]', body_md = '## LEARN เรียนรู้\n\nx\n\n## BUILD ลงมือทำ\n\ny' WHERE slug = '${e1}' AND course_id = 1`);
const jsonLd = (html) => [...html.matchAll(/<script type="application\/ld\+json">([\s\S]*?)<\/script>/g)].map((m) => JSON.parse(m[1]));
t = await (await get(C)).text();
let ld = jsonLd(t);
check('หน้าแล็บ: SEO title/description ของแล็บ + canonical', t.includes('<title>แล็บ Pico 2 SEO-TITLE-TEST |') && t.includes('content="SEO-DESC-TEST"') && t.includes('rel="canonical"') && t.includes('property="og:title" content="แล็บ Pico 2 SEO-TITLE-TEST"'));
check('หน้าแล็บ: JSON-LD Course + BreadcrumbList (parse ได้, isAccessibleForFree, teaches/coursePrerequisites)', ld.some((x) => x['@type'] === 'Course' && x.isAccessibleForFree === true && x.teaches?.includes('OBJ-ONE') && x.coursePrerequisites?.includes('PRE-ONE')) && ld.some((x) => x['@type'] === 'BreadcrumbList' && x.itemListElement.length === 3));
check('หน้าแล็บ: ไม่ noindex เมื่อเผยแพร่แล้ว', !t.includes('name="robots"'));
check('หน้าแล็บ: แสดงเป้าหมาย ความรู้พื้นฐาน ระดับความยาก/เป้าหมาย/เกณฑ์ของด่าน และเกณฑ์พิชิตแล็บ', ['OBJ-ONE', 'OBJ-TWO', 'PRE-ONE', 'LV-GOAL', 'CRITERIA-TEST', 'ระดับ: ยาก', 'เกณฑ์พิชิตแล็บ'].every((x) => t.includes(x)));
check('หน้าแล็บ: ส่วน "บอร์ดของแล็บนี้" อธิบายประโยชน์ของบอร์ด และไม่ล็อกการเรียน', t.includes('เรียนทุกด่านได้ฟรีแม้ยังไม่มีบอร์ด'));
t = await (await get(`${C}${e1}/`)).text();
ld = jsonLd(t);
check('หน้าภารกิจ: JSON-LD LearningResource + BreadcrumbList 4 ระดับ + isPartOf แล็บ', ld.some((x) => x['@type'] === 'LearningResource' && x.isPartOf?.['@type'] === 'Course' && x.educationalLevel === 'ปานกลาง' && x.teaches?.includes('SOFT-TEST')) && ld.some((x) => x['@type'] === 'BreadcrumbList' && x.itemListElement.length === 4));
check('หน้าภารกิจ: ระดับความยาก ซอฟต์แวร์ที่ใช้ และปุ่มข้ามหัวข้อ', t.includes('ระดับปานกลาง') && t.includes('SOFT-TEST') && t.includes('aria-label="ข้ามไปยังหัวข้อ"') && t.includes('href="#cp-title"'));
check('หน้าภารกิจ (ผู้เยี่ยมชม ด่านที่ได้รางวัลมาตรฐาน): ติดป้าย "สูงสุด" ที่ XP/เหรียญ', t.includes('สูงสุด +'));
t = await (await get(`${C}${e1}/`, learner)).text();
check('หน้าภารกิจ (ผู้ล็อกอินไม่ได้ซื้อ): แสดงรางวัลจริง ไม่มีป้าย "สูงสุด"', t.includes('+10 XP') && !t.includes('สูงสุด +'));
t = await (await get('/courses/rules/')).text();
check('กติกา: เปิดเผยรางวัลผู้ไม่ได้ซื้อบอร์ด XP 50% / เหรียญ 25% และอธิบายรางวัลก่อน/หลังเข้าสู่ระบบ', t.includes('XP 50%') && t.includes('เหรียญ 25%') && t.includes('ก่อนเข้าสู่ระบบ หน้าเว็บแสดงรางวัลสูงสุด'));
check('admin: ระดับความยากไม่ถูกต้อง → 400', (await post({ entity: 'level', course_id: 1, order_index: 9, title: 'x', difficulty: 'insane' })).status === 400);
check('admin: เป้าหมายเกิน 12 ข้อ → 400', (await post({ entity: 'level', course_id: 1, order_index: 9, title: 'x', objectives: Array.from({ length: 13 }, (_, i) => `ข้อ ${i}`).join('\n') })).status === 400);
check('admin: ซอฟต์แวร์เกิน 12 รายการ → 400', (await post({ ...baseNoStatus, slug: 'sw-test', order_index: 9, software: Array.from({ length: 13 }, (_, i) => `s${i}`).join('\n') })).status === 400);
{
  const ex = await (await fetch(B + '/api/admin/courses?export=1', { headers: H(admin) })).json();
  check('export: มีฟิลด์ใหม่ (objectives/prerequisites/seo, difficulty/criteria, software)', ex.course.objectives.includes('OBJ-ONE') && ex.course.seo_title.includes('SEO-TITLE-TEST') && ex.levels.some((l) => l.difficulty === 'hard' && l.completion_criteria === 'CRITERIA-TEST') && ex.levels.some((l) => l.missions.some((m) => m.software?.includes('SOFT-TEST'))));
}

// ขั้นทดลอง (experiment) + ผู้ทดสอบ + เหรียญอัตราทดลอง → เผยแพร่แล้วเริ่มเรียนจริงใหม่
r = await post({ entity: 'course', slug: 'exp-course', title: 'หลักสูตรทดลอง', board: 'Test', status: 'experiment', experiment_coin_rate: 0.5, completion_coins: 10 });
const expId = (await r.json()).id;
const lvA = (await (await post({ entity: 'level', course_id: expId, order_index: 1, title: 'ด่าน A', is_free: true })).json()).id;
const lvB = (await (await post({ entity: 'level', course_id: expId, order_index: 2, title: 'ด่าน B', is_free: false })).json()).id;
const choiceQs = (answerIdx) => Array.from({ length: 5 }, (_, i) => ({ type: 'choice', question: i === 0 ? 'q' : `q${i}`, options: ['x', 'y'], answer: answerIdx }));
const mAx = await withQs({ entity: 'mission', level_id: lvA, order_index: 1, slug: 'exp-a', title: 'A', body_md: 'A', coins: 10 }, choiceQs(1));
const mBx = await withQs({ entity: 'mission', level_id: lvB, order_index: 1, slug: 'exp-b', title: 'B', body_md: 'B-BODY', coins: 20 }, choiceQs(0));
await mAx.publish(); await mBx.publish();
const mA = mAx.id, mB = mBx.id;
check('admin: อัตราทดลองเกิน 1 → 400', (await post({ entity: 'course', id: expId, slug: 'exp-course', title: 'x', board: 'x', status: 'experiment', experiment_coin_rate: 1.5 })).status === 400);
const tester = jwtFor({ sub: 'tester-1', email: 'tester@example.invalid', name: 'T', role: 'free' });
check('experiment: ก่อนเพิ่มผู้ทดสอบ เข้าไม่ได้ (404) และไม่อยู่ในรายการ', (await get('/courses/exp-course/', tester)).status === 404 && !(await (await get('/courses/', tester)).text()).includes('หลักสูตรทดลอง'));
check('admin tester: อีเมลผิด → 400', (await post({ entity: 'tester', course_id: expId, email: 'bad' })).status === 400);
check('admin tester: เพิ่ม Tester@Example.invalid → 201', (await post({ entity: 'tester', course_id: expId, email: 'Tester@Example.invalid' })).status === 201);
t = await (await get('/courses/', tester)).text();
check('experiment: ผู้ทดสอบเห็นในรายการพร้อมป้ายทดลอง', t.includes('หลักสูตรทดลอง') && t.includes('เบต้า · '));
check('experiment: คนอื่นยังเข้าไม่ได้ (404)', (await get('/courses/exp-course/', learner)).status === 404 && (await answer(learner, mA, 1)).status === 404);
r = await get('/courses/exp-course/exp-b/', tester);
check('experiment: ผู้ทดสอบเปิดด่านไม่ฟรีได้โดยไม่ต้องซื้อ', r.status === 200 && (await r.text()).includes('B-BODY'));
check('experiment: หน้าแล็บและหน้าภารกิจเบต้า noindex (ไม่ติดดัชนี) และไม่มี JSON-LD', await (async () => { const a = await (await get('/courses/exp-course/', tester)).text(); const b = await (await get('/courses/exp-course/exp-b/', tester)).text(); return a.includes('name="robots" content="noindex') && b.includes('name="robots" content="noindex') && !a.includes('application/ld+json') && !b.includes('application/ld+json'); })());
a = await answer(tester, mA, 1);
check('experiment: เหรียญ 50% (10 → 5) บันทึกเป็น exp-mission', a.body.coins === 5 && rows(`SELECT source_ref, coins FROM lms_rewards WHERE user_sub='tester-1'`).some((x) => x.source_ref === `exp-mission:${mA}` && x.coins === 5));
a = await answer(tester, mB, 0);
check('experiment: จบหลักสูตรได้โบนัสอัตราทดลอง (10 → 5) exp-course', a.body.courseCompleted === true && a.body.bonusCoins === 5 && mock.ledger.get('tester-1')?.get(`exp-course:${expId}`) === 5);
check('experiment: progress บันทึกโหมด experiment', rows(`SELECT COUNT(*) n FROM lms_progress WHERE user_sub='tester-1' AND mode='experiment'`)[0].n === 2);
r = await post({ entity: 'course', id: expId, slug: 'exp-course', title: 'หลักสูตรทดลอง', board: 'Test', status: 'published', experiment_coin_rate: 0.5, completion_coins: 10 });
check('เผยแพร่: ย้ายความคืบหน้าช่วงทดลองไปเก็บเป็นประวัติ', r.status === 200 && rows(`SELECT COUNT(*) n FROM lms_progress WHERE user_sub='tester-1'`)[0].n === 0 && rows(`SELECT COUNT(*) n FROM lms_progress_archive WHERE user_sub='tester-1'`)[0].n === 2);
a = await answer(tester, mA, 1);
check('เผยแพร่แล้ว: ผู้ทดสอบเรียนจริงได้เหรียญเต็ม (mission:) อีก 1 ครั้ง', a.body.coins === 10 && mock.ledger.get('tester-1')?.get(`mission:${mA}`) === 10);
a = await answer(tester, mB, 0);
check('เผยแพร่แล้ว: ผู้ทดสอบเล่นด่านไม่ฟรีได้ รางวัลมาตรฐาน (20 → 5) และโบนัสจบมาตรฐาน (10 → 3)', (await get('/courses/exp-course/exp-b/', tester)).status === 200 && a.body.coins === 5 && a.body.courseCompleted === true && a.body.bonusCoins === 3, JSON.stringify(a.body));
check('admin GET: มี testers และ archive', await fetch(B + '/api/admin/courses', { headers: H(admin) }).then((x) => x.json()).then((d) => d.testers.some((x) => x.email === 'tester@example.invalid') && d.archive.some((x) => x.mission_id === mA)));
r = await fetch(B + '/api/courses/me', { headers: H(tester) });
check('/api/courses/me: คืนยอดเหรียญจากกระเป๋า', r.status === 200 && (await r.json()).coins === ledgerTotal('tester-1'));
check('/api/courses/me: ไม่ล็อกอิน 401', (await fetch(B + '/api/courses/me')).status === 401);
// แบบฟอร์มหลักสูตร: ตัวอย่างเนื้อหา + ตัวเลือกสินค้า
r = await post({ entity: 'preview', body_md: '## หัวข้อ\n<script>alert(1)</script>\n![ผัง](https://asset.bs4u-tech.com/courses/x/a.webp)\n[x](javascript:alert(1))' });
const pv = (await r.json()).html ?? '';
check('admin preview: render Markdown + รูปจาก asset และตัด HTML/ลิงก์อันตราย', r.status === 200 && pv.includes('<img') && pv.includes('asset.bs4u-tech.com') && !pv.includes('<script') && !pv.includes('javascript:'), pv.slice(0, 200));
check('admin catalog: ผู้เรียนทั่วไป 401', (await fetch(B + '/api/admin/catalog?q=pico', { headers: H(learner) })).status === 401);
r = await fetch(B + '/api/admin/catalog?q=pico', { headers: H(admin) });
check('admin catalog: ค้นสินค้าผ่าน piwd-os', r.status === 200 && (await r.json()).products?.[0]?.sku === 'SBC-RPI-PICO2');
check('admin catalog: หมวดหมู่', (await (await fetch(B + '/api/admin/catalog?categories=1', { headers: H(admin) })).json()).categories?.length === 2);
// ภาพหน้าจอหน้าแอดมิน (ตั้ง SEC_SHOT_DIR เพื่อบันทึก) — ตรวจว่าตัวเลือกสินค้าและแถบเครื่องมือทำงานในเบราว์เซอร์จริง
{
  const browser = await chromium.launch({ channel: 'chrome' });
  const ctx = await browser.newContext({ viewport: { width: 1280, height: 900 } });
  await ctx.addCookies([{ name: 'bs4u_session', value: admin, url: B }]);
  const pg = await ctx.newPage();
  const errs = [];
  pg.on('pageerror', (e) => errs.push(String(e)));
  pg.on('console', (m) => { if (m.type() === 'error') errs.push('console: ' + m.text()); });
  await pg.goto(B + '/admin/courses/');
  await pg.waitForSelector('#course-select option[value="1"]', { state: 'attached' });
  await pg.selectOption('#course-select', '1');
  await pg.waitForSelector('#course-form [data-picker=products_json] .chip-item');
  const chipText = await pg.locator('#course-form [data-picker=products_json] .chips').innerText();
  await pg.fill('#course-form [data-picker=products_json] input[type=search]', 'dht');
  await pg.waitForSelector('#course-form [data-picker=products_json] .result');
  await pg.locator('#course-form [data-picker=products_json] .result').first().click();
  const json = await pg.locator('#course-form textarea[name=products_json]').inputValue();
  await pg.locator('#course-form [data-md=preview]').click();
  await pg.waitForSelector('#course-form .md-preview:not([hidden])');
  if (process.env.SEC_SHOT_DIR) await pg.screenshot({ path: `${process.env.SEC_SHOT_DIR}/admin-courses.png`, fullPage: false });
  await pg.locator('#missions tbody button').first().click();
  await pg.locator('#mission-form [data-md=image]').click();
  await pg.waitForSelector('#media-dialog[open]');
  if (process.env.SEC_SHOT_DIR) await pg.screenshot({ path: `${process.env.SEC_SHOT_DIR}/admin-media.png` });
  check('admin UI: ตัวเลือกสินค้าแสดงรายการเดิม + เพิ่มจากผลค้นหาได้', chipText.includes('SBC-RPI-PICO2') && json.includes('keyestudio-ks0430'), json);
  check('admin UI: ไม่มี JavaScript error', errs.length === 0, errs.join(' | '));
  await browser.close();
}
// หลักสูตร Raspberry Pi 5 (migration 0012) — experiment เฉพาะผู้ทดสอบ เล่นครบ 19 ภารกิจ
// migration 0021 เปิด Pi 5 แล้ว — ตั้งกลับเป็น experiment ในฐานข้อมูลทดสอบเพื่อทดสอบโหมดทดลองต่อ
sql(`UPDATE lms_courses SET status = 'experiment' WHERE id = 4`);
{
  const pi = jwtFor({ sub: 'pi-tester', email: 'admin@pwdvisionworks.com', name: 'T', role: 'free' });
  check('Pi 5: คนทั่วไปเข้าไม่ได้ (experiment)', (await get('/courses/raspberry-pi-5/', learner)).status === 404);
  check('Pi 5: ผู้ทดสอบเห็นในรายการ', (await (await get('/courses/', pi)).text()).includes('Raspberry Pi 5 — คอมพิวเตอร์บอร์ดเดียวสู่ Edge AI'));
  const ms = rows(`SELECT m.id, m.slug, m.check_json, m.coins FROM lms_missions m JOIN lms_levels l ON l.id = m.level_id WHERE m.course_id = 4 AND m.status = 'published' ORDER BY l.order_index, m.order_index`);
  let ok = ms.length === 19, lastA = null, pagesOk = true;
  for (const m of ms) {
    if ((await get(`/courses/raspberry-pi-5/${m.slug}/`, pi)).status !== 200) pagesOk = false;
    lastA = await answer(pi, m.id, correct(JSON.parse(m.check_json)));
    if (lastA.body.passed !== true) { ok = false; console.log('  ไม่ผ่าน', m.slug, JSON.stringify(lastA)); }
  }
  check(`Pi 5: 19 ภารกิจ เปิดได้ทุกหน้าและผ่านครบ (${ms.length})`, ok && pagesOk);
  check('Pi 5: เหรียญรวมตามสูตร 255 + โบนัส 45 = 300', ms.reduce((t, m) => t + m.coins, 0) === 255 && rows(`SELECT completion_coins c FROM lms_courses WHERE id = 4`)[0].c === 45);
  const tot = rows(`SELECT SUM(coins) c FROM lms_rewards WHERE user_sub = 'pi-tester'`)[0].c;
  check('Pi 5: จบหลักสูตร (โหมดทดลอง) เหรียญ 20% ≈ 60', lastA?.body.courseCompleted === true && tot >= 55 && tot <= 65 && rows(`SELECT COUNT(*) n FROM lms_rewards WHERE user_sub = 'pi-tester' AND source_ref NOT LIKE 'exp-%'`)[0].n === 0, String(tot));
}
check('/admin/courses: ผู้เรียนทั่วไปถูก redirect', [301, 302, 303, 307, 308].includes((await get('/admin/courses/', learner)).status));

mockServer.close();
console.log(failures ? `\n${failures} FAILED` : '\nALL PASS');
process.exit(failures ? 1 : 0);
