// โปรไฟล์ผู้เรียน + ผลงานเด่น (LMS ระยะ D) · รันผ่าน run.mjs
import crypto from 'node:crypto';
import { chromium } from 'playwright-core';
import { B, TOKENS, sql } from './helpers.mjs';

const rows = (c) => JSON.parse(sql(c))[0].results;
const b64 = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
const jwtFor = (claims) => {
  const d = b64({ alg: 'HS256', typ: 'JWT' }) + '.' + b64({ exp: Math.floor(Date.now() / 1000) + 900, ...claims });
  return d + '.' + crypto.createHmac('sha256', TOKENS.jwt).update(d).digest('base64url');
};
const pat = jwtFor({ sub: 'prof-1', email: 'pat@example.invalid', name: 'Pat', role: 'free' });
const sam = jwtFor({ sub: 'prof-2', email: 'sam@example.invalid', name: 'Sam', role: 'free' });
const admin = jwtFor({ sub: 'adm', email: 'a@example.invalid', name: 'A', role: 'super_admin' });
const H = (jwt) => ({ ...(jwt ? { Cookie: `bs4u_session=${jwt}` } : {}), Origin: B, 'Content-Type': 'application/json' });
let failures = 0;
const check = (n, ok, x = '') => { console.log(`${ok ? 'PASS' : 'FAIL'}  ${n}${x ? '  ' + x : ''}`); if (!ok) failures++; };
const course = rows(`SELECT id FROM lms_courses WHERE slug = 'raspberry-pi-pico-2'`)[0];
const mkPost = (jwt, title, terms = true) => fetch(B + '/api/posts', { method: 'POST', headers: H(jwt), body: JSON.stringify({ course_id: course.id, kind: 'showcase', title, body_md: 'ok', accept_terms: terms }) }).then((r) => r.json());
const setProfile = (jwt, body) => fetch(B + '/api/me/profile', { method: 'POST', headers: H(jwt), body: JSON.stringify(body) });

const p1 = await mkPost(pat, 'ผลงานของแพท');
const prof = rows(`SELECT handle, display_name, is_public FROM lms_profiles WHERE user_sub = 'prof-1'`)[0];
check('โพสต์แรกสร้างโปรไฟล์ (handle 16 hex, ชื่อจากบัญชี)', /^[0-9a-f]{16}$/.test(prof?.handle ?? '') && prof.display_name === 'Pat' && prof.is_public === 1, JSON.stringify(prof));
let html = await (await fetch(`${B}/showcase/${p1.id}/`)).text();
check('หน้าโพสต์: ชื่อผู้โพสต์ลิงก์ไปโปรไฟล์', html.includes(`/learners/${prof.handle}/`));
html = await (await fetch(`${B}/learners/${prof.handle}/`)).text();
check('หน้าโปรไฟล์: ชื่อ เลเวล XP และผลงาน ไม่มีอีเมล', html.includes('Pat') && html.includes('เลเวล') && html.includes(`/showcase/${p1.id}/`) && !html.includes('pat@example.invalid'));
check('handle ผิดรูปแบบ/ไม่มี → 404', (await fetch(`${B}/learners/zzz/`)).status === 404 && (await fetch(`${B}/learners/0000000000000000/`)).status === 404);
// แก้โปรไฟล์
check('แก้โปรไฟล์ไม่ล็อกอิน 401', (await setProfile(null, { display_name: 'x' })).status === 401);
check('ชื่อสั้นเกิน / เป็นอีเมล → 400', (await setProfile(pat, { display_name: 'a' })).status === 400 && (await setProfile(pat, { display_name: 'me@x.com' })).status === 400);
check('แก้ชื่อเป็น HTML ได้แต่ถูก escape · โพสต์เดิมใช้ชื่อใหม่', (await setProfile(pat, { display_name: '<img src=x onerror=alert(1)> Pat', bio: 'สวัสดี', is_public: true })).status === 200 && rows(`SELECT author_name FROM lms_posts WHERE id = ${p1.id}`)[0].author_name.startsWith('<img'));
html = await (await fetch(`${B}/learners/${prof.handle}/`)).text();
check('หน้าโปรไฟล์: ชื่อที่มี HTML ถูก escape', !html.replace(/="[^"]*"/g, '=""').includes('<img src=x onerror') && html.includes('&lt;img src=x onerror=alert(1)&gt;'));
// อันดับ + ซ่อนโปรไฟล์
await mkPost(sam, 'ผลงานของแซม');
let board = await (await fetch(`${B}/learners/`)).text();
check('อันดับผู้เรียน: แสดงโปรไฟล์สาธารณะ', board.includes(`/learners/${prof.handle}/`));
await setProfile(pat, { display_name: 'Pat', is_public: false });
board = await (await fetch(`${B}/learners/`)).text();
check('ซ่อนโปรไฟล์: ไม่ขึ้นอันดับ · คนอื่น 404 · เจ้าของยังเห็น', !board.includes(`/learners/${prof.handle}/`) && (await fetch(`${B}/learners/${prof.handle}/`)).status === 404 && (await fetch(`${B}/learners/${prof.handle}/`, { headers: H(pat) })).status === 200);
check('ซ่อนโปรไฟล์: หน้าโพสต์ไม่ลิงก์ไปโปรไฟล์', !(await (await fetch(`${B}/showcase/${p1.id}/`)).text()).includes(`/learners/${prof.handle}/`));
await setProfile(pat, { display_name: 'Pat', is_public: true });
// /me
let r = await fetch(`${B}/me/`, { redirect: 'manual' });
check('/me ไม่ล็อกอิน → ไปหน้าเข้าสู่ระบบ', [301, 302].includes(r.status) && r.headers.get('location')?.includes('auth.bs4u-tech.com'));
sql(`UPDATE lms_posts SET status = 'hidden', hidden_reason = 'ทดสอบระงับ', hidden_by = 'a@example.invalid' WHERE id = ${p1.id}`);
html = await (await fetch(`${B}/me/`, { headers: H(pat) })).text();
check('/me: เห็นโพสต์ที่ถูกระงับพร้อมเหตุผล', html.includes('ผลงานของแพท') && html.includes('ทดสอบระงับ'));
check('หน้าโปรไฟล์สาธารณะไม่แสดงโพสต์ที่ถูกระงับ', !(await (await fetch(`${B}/learners/${prof.handle}/`)).text()).includes(`/showcase/${p1.id}/`));
sql(`UPDATE lms_posts SET status = 'published', hidden_reason = NULL WHERE id = ${p1.id}`);
// ผลงานเด่น
const ap = (jwt, body) => fetch(B + '/api/admin/posts', { method: 'POST', headers: H(jwt), body: JSON.stringify(body) });
check('ผู้เรียนตั้งผลงานเด่นไม่ได้ (401)', (await ap(pat, { id: p1.id, action: 'feature' })).status === 401);
const xpBefore = rows(`SELECT COALESCE(SUM(xp),0) xp FROM lms_rewards WHERE user_sub = 'prof-1'`)[0].xp;
check('แอดมินตั้งผลงานเด่น', (await ap(admin, { id: p1.id, action: 'feature' })).status === 200);
await ap(admin, { id: p1.id, action: 'unfeature' });
await ap(admin, { id: p1.id, action: 'feature' });
const xpAfter = rows(`SELECT COALESCE(SUM(xp),0) xp FROM lms_rewards WHERE user_sub = 'prof-1'`)[0].xp;
check('ผลงานเด่น +20 XP ครั้งเดียว (ตั้งซ้ำไม่ได้เพิ่ม) ไม่มีเหรียญ', xpAfter - xpBefore === 20 && rows(`SELECT coins FROM lms_rewards WHERE source_ref = 'featured:${p1.id}'`)[0].coins === 0, `${xpBefore}→${xpAfter}`);
check('แท็บผลงานเด่น + หน้าแรก', (await (await fetch(`${B}/showcase/?from=featured`)).text()).includes(`/showcase/${p1.id}/`) && (await (await fetch(`${B}/`)).text()).includes(`/showcase/${p1.id}/`));
check('ผลงานเด่นแสดงป้าย ★', (await (await fetch(`${B}/showcase/${p1.id}/`)).text()).includes('★ ผลงานเด่น'));

// เบราว์เซอร์: ตั้งชื่อที่ /me
const browser = await chromium.launch({ channel: 'chrome' });
const ctx = await browser.newContext({ viewport: { width: 1280, height: 900 } });
await ctx.addCookies([{ name: 'bs4u_session', value: sam, url: B }]);
const pg = await ctx.newPage();
const errs = [];
pg.on('pageerror', (e) => errs.push(String(e)));
await pg.goto(`${B}/me/`);
await pg.fill('#prof-form input[name=display_name]', 'แซมนักประดิษฐ์');
await pg.click('#prof-form button[type=submit]');
await pg.waitForSelector('#prof-form .msg.ok');
check('เบราว์เซอร์: บันทึกชื่อที่แสดงที่ /me', rows(`SELECT display_name FROM lms_profiles WHERE user_sub = 'prof-2'`)[0].display_name === 'แซมนักประดิษฐ์');
const handle2 = rows(`SELECT handle FROM lms_profiles WHERE user_sub = 'prof-2'`)[0].handle;
await pg.goto(`${B}/learners/${handle2}/`);
if (process.env.SEC_SHOT_DIR) await pg.screenshot({ path: `${process.env.SEC_SHOT_DIR}/profile.png`, fullPage: true });
await pg.goto(`${B}/learners/`);
if (process.env.SEC_SHOT_DIR) await pg.screenshot({ path: `${process.env.SEC_SHOT_DIR}/leaderboard.png` });
check('ไม่มี JavaScript error', errs.length === 0, errs.join(' | '));
await browser.close();

console.log(failures ? `\n${failures} FAILED` : '\nALL PASS');
process.exit(failures ? 1 : 0);
