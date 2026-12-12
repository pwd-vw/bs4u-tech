// ความคืบหน้าการอ่านบทความ (LMS ข้อ 3 ขั้นที่ 1) — รันผ่าน run.mjs
import crypto from 'node:crypto';
import { chromium } from 'playwright-core';
import { B, TOKENS, sql } from './helpers.mjs';

const rows = (c) => JSON.parse(sql(c))[0].results;
const b64 = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
const jwtFor = (claims) => {
  const d = b64({ alg: 'HS256', typ: 'JWT' }) + '.' + b64({ exp: Math.floor(Date.now() / 1000) + 900, ...claims });
  return d + '.' + crypto.createHmac('sha256', TOKENS.jwt).update(d).digest('base64url');
};
const reader = jwtFor({ sub: 'reader-1', email: 'reader@example.invalid', name: 'R', role: 'free' });
const H = (jwt) => ({ ...(jwt ? { Cookie: `bs4u_session=${jwt}` } : {}), Origin: B, 'Content-Type': 'application/json' });
let failures = 0;
const check = (n, ok, x = '') => { console.log(`${ok ? 'PASS' : 'FAIL'}  ${n}${x ? '  ' + x : ''}`); if (!ok) failures++; };
const mark = (jwt, kind, id) => fetch(B + '/api/learn/read', { method: 'POST', headers: H(jwt), body: JSON.stringify({ kind, id }) });

const answer = async (jwt, mission_id, ans) => {
  const r = await fetch(B + '/api/courses/check', { method: 'POST', headers: H(jwt), body: JSON.stringify({ mission_id, answer: ans }) });
  return { status: r.status, body: await r.json().catch(() => ({})) };
};

// ===== ระยะ A: บทความพื้นฐาน → หลักสูตร open (migration 0014) =====
const cv = rows(`SELECT id, kind, status, completion_coins FROM lms_courses WHERE slug = 'computer-vision'`)[0];
check('หลักสูตร open computer-vision ถูกสร้างจากบทความพื้นฐาน', cv?.kind === 'open' && cv.status === 'published' && cv.completion_coins === 0, JSON.stringify(cv));
const ms = rows(`SELECT m.id, m.slug, m.check_json, m.coins, m.links_json FROM lms_missions m JOIN lms_levels l ON l.id = m.level_id WHERE m.course_id = ${cv.id} AND m.status = 'published' ORDER BY l.order_index, m.order_index`);
check('บทความย้ายเป็นภารกิจแบบอ่านจบ พร้อมลิงก์ GitHub/Colab ไม่มีเหรียญ', ms.length >= 2 && ms.every((m) => JSON.parse(m.check_json).type === 'read' && m.coins === 0) && ms[0].links_json.includes('github.com'));
let r = await fetch(`${B}/foundations/computer-vision/${ms[0].slug}/`, { redirect: 'manual' });
check('URL เดิมของบทความ → 301 ไปภารกิจ', r.status === 301 && new URL(r.headers.get('location'), B).pathname === `/courses/computer-vision/${ms[0].slug}/`, `${r.status} ${r.headers.get('location')}`);
r = await fetch(`${B}/foundations/computer-vision`, { redirect: 'manual' });
check('URL เดิมของวิชา (ไม่มี / ท้าย) → 301 ไปหลักสูตร', [301, 308].includes(r.status));
r = await fetch(`${B}/foundations/`, { redirect: 'manual' });
check('/foundations/ → 301 /courses/', r.status === 301 && r.headers.get('location')?.endsWith('/courses/'));
const pageAnon = await fetch(`${B}/courses/computer-vision/${ms[1].slug}/`);
check('หลักสูตร open: ไม่ล็อกอินก็เปิดบทที่ 2 ได้ (ไม่ล็อกด่าน)', pageAnon.status === 200 && (await pageAnon.text()).includes('อ่านบทนี้จบแล้วหรือยัง'));
check('อ่านจบ: ต้องตามลำดับ (บทที่ 2 ก่อนบทที่ 1 → 409)', (await answer(reader, ms[1].id, true)).status === 409);
check('อ่านจบ: answer ที่ไม่ใช่ true ไม่ผ่าน', (await answer(reader, ms[0].id, 'yes')).body.passed === false);
let a = await answer(reader, ms[0].id, true);
check('อ่านจบบทที่ 1: +5 XP ไม่มีเหรียญ', a.body.passed === true && a.body.xp === 5 && a.body.coins === 0);
check('หลักสูตร open: ไม่มีรางวัลที่เป็นเหรียญ', rows(`SELECT COALESCE(SUM(coins),0) c FROM lms_rewards WHERE user_sub = 'reader-1'`)[0].c === 0);
r = await fetch(`${B}/courses/computer-vision/`, { headers: H(reader) });
const cvPage = await r.text();
check('หน้าหลักสูตร open: ป้ายเรียนฟรี ไม่มีกล่องปลดล็อก/เหรียญ', cvPage.includes('เรียนฟรี') && !cvPage.includes('ปลดล็อกด่านนี้') && !cvPage.includes('กติกาเหรียญ</a> · เรียนซ้ำ'));

// ===== ความคืบหน้าการอ่าน Tutorial / บล็อก (ยังไม่ย้าย) =====
const tuts = rows(`SELECT id, slug FROM tutorials WHERE status = 'published' ORDER BY id LIMIT 2`);
const blog = rows(`SELECT id FROM blog_posts WHERE status = 'published' LIMIT 1`)[0];
check('มี Tutorial ที่เผยแพร่สำหรับทดสอบ', tuts.length >= 1, JSON.stringify(tuts));
check('ไม่ล็อกอิน: อ่านจบ 401 / progress 401', (await mark(null, 'tutorial', tuts[0].id)).status === 401 && (await fetch(`${B}/api/learn/progress?kind=tutorial&ids=${tuts[0].id}`)).status === 401);
check('kind ไม่ถูกต้อง: 400', (await mark(reader, 'stories', tuts[0].id)).status === 400);
check('บทความไม่มี/ไม่เผยแพร่: 404', (await mark(reader, 'tutorial', 999999)).status === 404);
r = await mark(reader, 'tutorial', tuts[0].id);
check('อ่าน Tutorial จบครั้งแรก: +5 XP', r.status === 200 && (await r.json()).xp === 5);
r = await mark(reader, 'tutorial', tuts[0].id);
check('อ่านจบซ้ำ: ไม่ได้ XP เพิ่ม', (await r.json()).xp === 0);
if (blog) check('บล็อกอ่านจบได้', (await (await mark(reader, 'blog', blog.id)).json()).xp === 5);
r = await fetch(`${B}/api/learn/progress?kind=tutorial&ids=${tuts.map((t) => t.id).join(',')}`, { headers: H(reader) });
check('progress: คืนเฉพาะที่อ่านแล้ว', JSON.stringify((await r.json()).read) === JSON.stringify([tuts[0].id]));

// เบราว์เซอร์จริง
const browser = await chromium.launch({ channel: 'chrome' });
const ctx = await browser.newContext({ viewport: { width: 1280, height: 900 } });
await ctx.addCookies([{ name: 'bs4u_session', value: reader, url: B }]);
const pg = await ctx.newPage();
const errs = [];
pg.on('pageerror', (e) => errs.push(String(e)));
await pg.goto(`${B}/foundations/computer-vision/${ms[1].slug}/`);
check('เบราว์เซอร์: URL เดิมพาไปภารกิจใหม่', pg.url().endsWith(`/courses/computer-vision/${ms[1].slug}/`));
await pg.locator('#cp-form button[type=submit]').click();
await pg.waitForSelector('#cp-result.ok');
check('เบราว์เซอร์: กดอ่านจบบทที่ 2 → บันทึกแล้ว +5 XP', (await pg.locator('#cp-result').innerText()).includes('+5 XP'));
if (process.env.SEC_SHOT_DIR) await pg.screenshot({ path: `${process.env.SEC_SHOT_DIR}/open-mission.png` });
if (tuts[1]) {
  await pg.goto(`${B}/tutorials/${tuts[1].slug}/`);
  await pg.waitForSelector('[data-learn-mark]:not([hidden])');
  check('หน้า Tutorial: ✓ ในสารบัญสำหรับบทที่อ่านแล้ว', await pg.locator(`.series a.learn-read[data-learn-id="${tuts[0].id}"]`).count() === 1);
}
await pg.goto(`${B}/tutorials/`);
await pg.waitForSelector('[data-learn-progress]:not([hidden])');
check('หน้ารายการ Tutorial: ✓ อ่านแล้ว', await pg.locator('.link-card.learn-read').count() >= 1);
await pg.goto(`${B}/`);
const home = await pg.content();
check('หน้าแรก: แสดงหลักสูตร (รวมหลักสูตร open) ไม่มีลิงก์ subdomain และไม่มีเมนูเครื่องมือ/พื้นฐาน', home.includes('/courses/raspberry-pi-pico-2/') && home.includes('/courses/computer-vision/') && !/iris\.bs4u-tech|terra\.bs4u-tech|synthlab\.bs4u-tech/.test(home) && !home.includes('href="/tools/"') && !home.includes('href="/foundations/"'));
if (process.env.SEC_SHOT_DIR) await pg.screenshot({ path: `${process.env.SEC_SHOT_DIR}/home.png`, fullPage: true });
check('ไม่มี JavaScript error', errs.length === 0, errs.join(' | '));
await browser.close();

console.log(failures ? `\n${failures} FAILED` : '\nALL PASS');
process.exit(failures ? 1 : 0);
