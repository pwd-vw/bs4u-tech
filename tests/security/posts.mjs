// ผลงานผู้เรียน (UGC) — ระยะ B · รันผ่าน run.mjs
import crypto from 'node:crypto';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { chromium } from 'playwright-core';
import { B, TOKENS, sql } from './helpers.mjs';

const rows = (c) => JSON.parse(sql(c))[0].results;
const b64 = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
const jwtFor = (claims) => {
  const d = b64({ alg: 'HS256', typ: 'JWT' }) + '.' + b64({ exp: Math.floor(Date.now() / 1000) + 900, ...claims });
  return d + '.' + crypto.createHmac('sha256', TOKENS.jwt).update(d).digest('base64url');
};
const u = (n, extra = {}) => jwtFor({ sub: `poster-${n}`, email: `p${n}@example.invalid`, name: `ผู้เรียน ${n}`, role: 'free', ...extra });
const alice = u(1), bob = u(2), carol = u(3), dave = u(4);
const admin = jwtFor({ sub: 'adm', email: 'a@example.invalid', name: 'A', role: 'super_admin' });
const H = (jwt) => ({ ...(jwt ? { Cookie: `bs4u_session=${jwt}` } : {}), Origin: B, 'Content-Type': 'application/json' });
let failures = 0;
const check = (n, ok, x = '') => { console.log(`${ok ? 'PASS' : 'FAIL'}  ${n}${x ? '  ' + x : ''}`); if (!ok) failures++; };
const post = (jwt, body) => fetch(B + '/api/posts', { method: 'POST', headers: H(jwt), body: JSON.stringify(body) });
const PNG = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAIAAABLbSncAAAAEklEQVR4nGP4z8CAFWEXHbQSACj/P8Fu7N9hAAAAAElFTkSuQmCC', 'base64');
const upload = async (jwt, bytes = PNG, type = 'image/png', name = 'a.png') => {
  const fd = new FormData();
  fd.append('file', new Blob([bytes], { type }), name);
  const r = await fetch(B + '/api/posts/image', { method: 'POST', headers: { ...(jwt ? { Cookie: `bs4u_session=${jwt}` } : {}), Origin: B }, body: fd });
  return { status: r.status, body: await r.json().catch(() => ({})) };
};

const course = rows(`SELECT id, slug FROM lms_courses WHERE slug = 'raspberry-pi-pico-2'`)[0];
const mission = rows(`SELECT id, slug FROM lms_missions WHERE course_id = ${course.id} AND status = 'published' ORDER BY id LIMIT 1`)[0];
const base = { course_id: course.id, mission_id: mission.id, kind: 'showcase', title: 'ไฟกะพริบดวงแรก', body_md: 'ทำตามภารกิจ' };

check('ไม่ล็อกอิน: โพสต์ 401 / อัปโหลด 401', (await post(null, base)).status === 401 && (await upload(null)).status === 401);
check('โพสต์แรกต้องยอมรับข้อตกลง', (await post(alice, base)).status === 400);
let r = await upload(alice);
check('อัปโหลดรูป PNG → WebP ใน ugc/', r.status === 201 && /\/ugc\/[0-9a-f]{16}\/[0-9a-f-]{36}\.webp$/.test(r.body.url ?? ''), JSON.stringify(r.body));
const img = r.body.url;
check('อัปโหลดไฟล์ที่ไม่ใช่รูป (SVG) ไม่ได้', (await upload(alice, Buffer.from('<svg xmlns="http://www.w3.org/2000/svg"><script>alert(1)</script></svg>'), 'image/svg+xml', 'x.svg')).status === 415);
check('ไฟล์รูปปลอม (ข้อความใส่ชนิด PNG) ไม่ได้', (await upload(alice, Buffer.from('not an image'), 'image/png')).status === 415);
check('แนบรูปจากภายนอก/ของคนอื่นไม่ได้', (await post(alice, { ...base, accept_terms: true, images: ['https://evil.example/x.webp'] })).status === 400);
const bobImg = (await upload(bob)).body.url;
check('แนบรูปที่คนอื่นอัปโหลดไม่ได้', (await post(alice, { ...base, accept_terms: true, images: [bobImg] })).status === 400);
r = await post(alice, { ...base, accept_terms: true, title: '<img src=x onerror=alert(1)> ไฟกะพริบ', body_md: '<script>alert(1)</script>\n![track](https://evil.example/t.png)\n[ลิงก์](https://example.com) [js](javascript:alert(1))', images: [img] });
const created = await r.json();
check('โพสต์สำเร็จ: เผยแพร่ทันที +10 XP ไม่มีเหรียญ', r.status === 201 && created.xp === 10 && rows(`SELECT status FROM lms_posts WHERE id = ${created.id}`)[0].status === 'published' && rows(`SELECT coins FROM lms_rewards WHERE source_ref = 'post:${created.id}'`)[0].coins === 0);
check('ยอมรับข้อตกลงแล้ว โพสต์ถัดไปไม่ต้องติ๊ก', (await post(alice, { ...base, title: 'โพสต์ที่สอง' })).status === 201);
let html = await (await fetch(`${B}/showcase/${created.id}/`)).text();
const tags = html.replace(/="[^"]*"/g, '=""');
const why = { script: /<script>alert|<img src=x onerror/.test(tags), extImg: /<img[^>]+evil\.example/.test(html), js: html.includes('javascript:'), escaped: html.includes('&lt;img src=x onerror=alert(1)&gt;') };
check('หน้าโพสต์: HTML ถูก escape ไม่มีสคริปต์/รูปฝังจากภายนอก/ลิงก์ javascript', !why.script && !why.extImg && !why.js && why.escaped, JSON.stringify(why));
check('หน้าโพสต์: ลิงก์ผู้ใช้เป็น nofollow ugc และแสดงรูปที่อัปโหลด', html.includes('rel="nofollow ugc noopener"') && html.includes(img));
check('หน้าหลักสูตรและภารกิจแสดงโพสต์', (await (await fetch(`${B}/courses/${course.slug}/`)).text()).includes(`/showcase/${created.id}/`) && (await (await fetch(`${B}/courses/${course.slug}/${mission.slug}/`)).text()).includes(`/showcase/${created.id}/`));
check('/showcase แสดงโพสต์ + กรองตามหลักสูตร', (await (await fetch(`${B}/showcase/`)).text()).includes(`/showcase/${created.id}/`) && (await (await fetch(`${B}/showcase/?course=${course.slug}`)).text()).includes(`/showcase/${created.id}/`));
// XP เฉพาะ 3 โพสต์แรกของวัน · ไม่เกิน 5 โพสต์/วัน
r = await post(alice, { ...base, title: 'โพสต์ที่สาม' });
const third = await r.json();
r = await post(alice, { ...base, title: 'โพสต์ที่สี่' });
const fourth = await r.json();
check('XP เฉพาะ 3 โพสต์แรกของวัน', third.xp === 10 && fourth.xp === 0);
await post(alice, { ...base, title: 'โพสต์ที่ห้า' });
check('เกิน 5 โพสต์/วัน → 429', (await post(alice, { ...base, title: 'โพสต์ที่หก' })).status === 429);
check('หัวข้อสั้นเกิน / ไม่มีเนื้อหาและรูป → 400', (await post(bob, { ...base, accept_terms: true, title: 'x' })).status === 400 && (await post(bob, { ...base, accept_terms: true, body_md: '' })).status === 400);
// ถูกใจ
const like = (jwt, id) => fetch(B + '/api/posts/like', { method: 'POST', headers: H(jwt), body: JSON.stringify({ id }) }).then((x) => x.json());
let l = await like(bob, created.id);
check('ถูกใจ / กดซ้ำยกเลิก', l.liked === true && l.count === 1 && (await like(bob, created.id)).count === 0);
// รายงาน → ครบ 3 คนซ่อนอัตโนมัติ
const report = (jwt, id) => fetch(B + '/api/posts/report', { method: 'POST', headers: H(jwt), body: JSON.stringify({ id, reason: 'สแปม' }) });
check('รายงานโพสต์ของตัวเองไม่ได้', (await report(alice, created.id)).status === 400);
await report(bob, created.id); await report(bob, created.id); await report(carol, created.id);
check('รายงานซ้ำคนเดิมนับครั้งเดียว (ยังเผยแพร่)', rows(`SELECT report_count, status FROM lms_posts WHERE id = ${created.id}`)[0].report_count === 2);
await report(dave, created.id);
check('ครบ 3 คน → ซ่อนอัตโนมัติ', rows(`SELECT status, hidden_by FROM lms_posts WHERE id = ${created.id}`)[0].hidden_by === 'auto-report');
check('โพสต์ที่ซ่อน: คนอื่น 404 · เจ้าของเห็นพร้อมเหตุผล', (await fetch(`${B}/showcase/${created.id}/`)).status === 404 && (await (await fetch(`${B}/showcase/${created.id}/`, { headers: H(alice) })).text()).includes('โพสต์นี้ถูกระงับ'));
check('โพสต์ที่ซ่อนไม่อยู่ในรายการ', !(await (await fetch(`${B}/showcase/`)).text()).includes(`/showcase/${created.id}/`));
// แอดมิน
check('admin posts: ผู้เรียนทั่วไป 401', (await fetch(B + '/api/admin/posts', { headers: H(bob) })).status === 401);
const ap = (body) => fetch(B + '/api/admin/posts', { method: 'POST', headers: H(admin), body: JSON.stringify(body) });
check('admin: รายการถูกรายงาน', (await (await fetch(B + '/api/admin/posts?filter=reported', { headers: H(admin) })).json()).posts.some((p) => p.id === created.id));
check('admin: คืนโพสต์ → เผยแพร่และล้างรายงาน', (await ap({ id: created.id, action: 'restore' })).status === 200 && rows(`SELECT status, report_count FROM lms_posts WHERE id = ${created.id}`)[0].report_count === 0);
check('admin: ระงับต้องมีเหตุผล', (await ap({ id: created.id, action: 'hide' })).status === 400);
check('admin: ระงับพร้อมเหตุผล', (await ap({ id: created.id, action: 'hide', reason: 'ละเมิดลิขสิทธิ์' })).status === 200 && rows(`SELECT hidden_by FROM lms_posts WHERE id = ${created.id}`)[0].hidden_by === 'a@example.invalid');
// ลบโพสต์ของตัวเอง
check('ลบโพสต์ของคนอื่นไม่ได้', (await fetch(`${B}/api/posts?id=${third.id}`, { method: 'DELETE', headers: H(bob) })).status === 404);
check('ลบโพสต์ของตัวเอง → 404', (await fetch(`${B}/api/posts?id=${third.id}`, { method: 'DELETE', headers: H(alice) })).status === 204 && (await fetch(`${B}/showcase/${third.id}/`, { headers: H(alice) })).status === 404);

// เบราว์เซอร์จริง: โพสต์จากหน้าภารกิจพร้อมรูป
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'ugc-'));
const file = path.join(tmp, 'board.png');
fs.writeFileSync(file, PNG);
const browser = await chromium.launch({ channel: 'chrome' });
const ctx = await browser.newContext({ viewport: { width: 1280, height: 900 } });
await ctx.addCookies([{ name: 'bs4u_session', value: dave, url: B }]);
const pg = await ctx.newPage();
const errs = [];
pg.on('pageerror', (e) => errs.push(String(e)));
await pg.goto(`${B}/courses/${course.slug}/${mission.slug}/`);
await pg.fill('#post-form input[name=title]', 'บอร์ดของผมกะพริบแล้ว');
await pg.fill('#post-form textarea[name=body_md]', 'ใช้ **Pico 2** กับ `time.sleep(0.5)`');
await pg.setInputFiles('#post-form input[name=files]', file);
await pg.waitForSelector('#post-form .pf-previews img');
await pg.check('#post-form input[name=accept_terms]');
await Promise.all([pg.waitForURL(/\/showcase\/\d+\/$/), pg.click('#post-form button[type=submit]')]);
check('เบราว์เซอร์: โพสต์พร้อมรูปจากหน้าภารกิจ → ไปหน้าโพสต์', (await pg.content()).includes('บอร์ดของผมกะพริบแล้ว') && (await pg.locator('.gallery img').count()) === 1);
await pg.locator('.actions .report').count();
if (process.env.SEC_SHOT_DIR) await pg.screenshot({ path: `${process.env.SEC_SHOT_DIR}/ugc-post.png`, fullPage: true });
await pg.goto(`${B}/showcase/`);
if (process.env.SEC_SHOT_DIR) await pg.screenshot({ path: `${process.env.SEC_SHOT_DIR}/ugc-showcase.png` });
const ap2 = await ctx.newPage();
await ctx.addCookies([{ name: 'bs4u_session', value: admin, url: B }]);
await ap2.goto(`${B}/admin/posts/`);
await ap2.waitForSelector('#list');
check('ไม่มี JavaScript error', errs.length === 0, errs.join(' | '));
await browser.close();
fs.rmSync(tmp, { recursive: true, force: true });

console.log(failures ? `\n${failures} FAILED` : '\nALL PASS');
process.exit(failures ? 1 : 0);
