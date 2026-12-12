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

const arts = rows(`SELECT a.id, a.slug, s.slug subject FROM foundation_articles a JOIN subjects s ON s.id = a.subject_id WHERE a.status = 'published' ORDER BY s.id, a.order_index LIMIT 2`);
const tut = rows(`SELECT id FROM tutorials WHERE status = 'published' LIMIT 1`)[0];
check('มีบทความพื้นฐานที่เผยแพร่สำหรับทดสอบ', arts.length === 2, JSON.stringify(arts));
const [a1, a2] = arts;

check('ไม่ล็อกอิน: อ่านจบ 401 / progress 401', (await mark(null, 'foundation', a1.id)).status === 401 && (await fetch(`${B}/api/learn/progress?kind=foundation&ids=${a1.id}`)).status === 401);
check('kind ไม่ถูกต้อง: 400', (await mark(reader, 'stories', a1.id)).status === 400);
check('บทความไม่มี/ไม่เผยแพร่: 404', (await mark(reader, 'foundation', 999999)).status === 404);
let r = await mark(reader, 'foundation', a1.id);
check('อ่านจบครั้งแรก: +5 XP', r.status === 200 && (await r.json()).xp === 5);
r = await mark(reader, 'foundation', a1.id);
check('อ่านจบซ้ำ: ไม่ได้ XP เพิ่ม', (await r.json()).xp === 0 && rows(`SELECT COUNT(*) n FROM lms_rewards WHERE user_sub='reader-1'`)[0].n === 1);
check('รางวัลการอ่านไม่มีเหรียญ', rows(`SELECT coins, source_ref FROM lms_rewards WHERE user_sub='reader-1'`)[0].coins === 0);
if (tut) check('Tutorial อ่านจบได้', (await (await mark(reader, 'tutorial', tut.id)).json()).xp === 5);
r = await fetch(`${B}/api/learn/progress?kind=foundation&ids=${a1.id},${a2.id}`, { headers: H(reader) });
check('progress: คืนเฉพาะที่อ่านแล้ว', JSON.stringify((await r.json()).read) === JSON.stringify([a1.id]));
check('/courses: XP รวมการอ่าน', (await (await fetch(B + '/courses/', { headers: H(reader) })).text()).includes('>10<'));

// เบราว์เซอร์จริง: ✓ ในสารบัญ ปุ่มอ่านจบ และหน้ารายการ "อ่านต่อ"
const browser = await chromium.launch({ channel: 'chrome' });
const ctx = await browser.newContext({ viewport: { width: 1280, height: 900 } });
await ctx.addCookies([{ name: 'bs4u_session', value: reader, url: B }]);
const pg = await ctx.newPage();
const errs = [];
pg.on('pageerror', (e) => errs.push(String(e)));
await pg.goto(`${B}/foundations/${a2.subject}/${a2.slug}/`);
await pg.waitForSelector('[data-learn-mark]:not([hidden])');
check('หน้าบทความ: บทที่อ่านแล้วมี ✓ ในสารบัญ', await pg.locator(`.series a.learn-read[data-learn-id="${a1.id}"]`).count() === 1);
check('หน้าบทความ: แถบ "อ่านแล้ว 1/n"', (await pg.locator('.series [data-learn-progress]').innerText()).includes('1/'));
await pg.locator('[data-learn-mark] button').click();
await pg.waitForSelector('[data-learn-mark] button:disabled');
check('กดอ่านจบ: ปุ่มเป็น ✓ อ่านจบแล้ว และได้ +5 XP', (await pg.locator('[data-learn-mark]').innerText()).includes('+5 XP'));
if (process.env.SEC_SHOT_DIR) await pg.screenshot({ path: `${process.env.SEC_SHOT_DIR}/learn-article.png` });
await pg.goto(`${B}/foundations/${a1.subject}/`);
await pg.waitForSelector('[data-learn-progress]:not([hidden])');
check('หน้ารายการ: ✓ อ่านแล้ว 2 บท', await pg.locator('.link-card.learn-read').count() === 2);
if (process.env.SEC_SHOT_DIR) await pg.screenshot({ path: `${process.env.SEC_SHOT_DIR}/learn-list.png` });
const anon = await (await browser.newContext()).newPage();
await anon.goto(`${B}/foundations/${a1.subject}/${a1.slug}/`);
await anon.waitForSelector('[data-learn-mark]:not([hidden])');
check('ไม่ล็อกอิน: ปุ่มชวนเข้าสู่ระบบ', (await anon.locator('[data-learn-mark] button').innerText()).includes('เข้าสู่ระบบ'));
await pg.goto(`${B}/`);
const home = await pg.content();
check('หน้าแรก: แสดงหลักสูตร ไม่มีลิงก์ subdomain โปรเจกต์ และไม่มีเมนูเครื่องมือ', home.includes('/courses/raspberry-pi-pico-2/') && !/iris\.bs4u-tech|terra\.bs4u-tech|synthlab\.bs4u-tech/.test(home) && !home.includes('href="/tools/"'));
if (process.env.SEC_SHOT_DIR) await pg.screenshot({ path: `${process.env.SEC_SHOT_DIR}/home.png`, fullPage: true });
check('ไม่มี JavaScript error', errs.length === 0, errs.join(' | '));
await browser.close();

console.log(failures ? `\n${failures} FAILED` : '\nALL PASS');
process.exit(failures ? 1 : 0);
