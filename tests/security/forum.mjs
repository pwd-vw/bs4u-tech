// กระดานถาม-ตอบสมาชิก (/forum) · รันผ่าน run.mjs
import crypto from 'node:crypto';
import { B, TOKENS, sql } from './helpers.mjs';

const rows = (c) => JSON.parse(sql(c))[0].results;
const b64 = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
const jwtFor = (claims) => {
  const d = b64({ alg: 'HS256', typ: 'JWT' }) + '.' + b64({ exp: Math.floor(Date.now() / 1000) + 900, ...claims });
  return d + '.' + crypto.createHmac('sha256', TOKENS.jwt).update(d).digest('base64url');
};
const u = (n) => jwtFor({ sub: `forum-${n}`, email: `f${n}@example.invalid`, name: `สมาชิก ${n}`, role: 'free' });
const ann = u(1), ben = u(2), cat = u(3), dan = u(4), eve = u(5);
const admin = jwtFor({ sub: 'forum-adm', email: 'adm@example.invalid', name: 'แอดมิน', role: 'super_admin' });
const H = (jwt) => ({ ...(jwt ? { Cookie: `bs4u_session=${jwt}` } : {}), Origin: B, 'Content-Type': 'application/json' });
let failures = 0;
const check = (n, ok, x = '') => { console.log(`${ok ? 'PASS' : 'FAIL'}  ${n}${x ? '  ' + x : ''}`); if (!ok) failures++; };
const api = (path, jwt, body, method = 'POST') => fetch(B + path, { method, headers: H(jwt), body: body === undefined ? undefined : JSON.stringify(body) });
const page = (path, jwt) => fetch(B + path, { headers: H(jwt), redirect: 'manual' });
const topic = (jwt, body) => api('/api/forum/topics', jwt, body);
const reply = (jwt, body) => api('/api/forum/replies', jwt, body);
const act = (jwt, body) => api('/api/forum/action', jwt, body);
const mod = (jwt, body) => api('/api/admin/forum', jwt, body);
const base = { category: 'coins', title: 'ผ่านบอสแล้วเหรียญไม่ขึ้น', body_md: 'ผ่านบอสด่าน 2 ของ Pico 2 แต่เหรียญในกระเป๋าไม่เพิ่ม' };

// สมาชิกเท่านั้น
let r = await page('/forum/');
let html = await r.text();
check('ไม่ล็อกอิน: /forum แสดงหน้าเชิญเข้าสู่ระบบ ไม่มีรายการกระทู้', r.status === 200 && html.includes('กระดานนี้สำหรับสมาชิก') && !html.includes('class="topics"'));
check('ไม่ล็อกอิน: หน้ากระทู้/ตั้งคำถาม redirect ไปล็อกอิน', [302, 301].includes((await page('/forum/1/')).status) && [302, 301].includes((await page('/forum/new/')).status));
check('ไม่ล็อกอิน: API 401', (await topic(null, base)).status === 401 && (await reply(null, { topic_id: 1, body_md: 'x' })).status === 401);
check('หน้ากระดานตั้ง noindex', (await page('/forum/', ann)).headers.get('x-robots-tag') === 'noindex');

// ตั้งกระทู้
check('ต้องยอมรับกติกาครั้งแรก', (await topic(ann, base)).status === 400);
check('หมวดไม่ถูกต้อง / หัวข้อสั้น / รายละเอียดสั้น → 400',
  (await topic(ann, { ...base, accept_terms: true, category: 'hack' })).status === 400 &&
  (await topic(ann, { ...base, accept_terms: true, title: 'abc' })).status === 400 &&
  (await topic(ann, { ...base, accept_terms: true, body_md: 'สั้น' })).status === 400);
r = await topic(ann, { ...base, accept_terms: true, body_md: 'โทรหาผมที่ 081-234-5678 นะครับ' });
check('มีเบอร์โทร → 400 พร้อมบอก LINE OA', r.status === 400 && (await r.json()).error.includes('LINE OA'));
check('มีอีเมล → 400', (await topic(ann, { ...base, accept_terms: true, body_md: 'ติดต่อ me@example.com ได้เลยครับ' })).status === 400);
r = await topic(ann, { ...base, accept_terms: true, title: '<img src=x onerror=alert(1)> เหรียญไม่ขึ้น', body_md: '<script>alert(1)</script>\n![t](https://evil.example/t.png)\n[ลิงก์](https://example.com) [js](javascript:alert(1))' });
const t1 = (await r.json()).id;
check('ตั้งกระทู้สำเร็จ (เผยแพร่ทันที ไม่มี XP)', r.status === 201 && rows(`SELECT status FROM forum_topics WHERE id = ${t1}`)[0].status === 'published' && rows(`SELECT COUNT(*) n FROM lms_rewards WHERE user_sub = 'forum-1'`)[0].n === 0);
html = await (await page(`/forum/${t1}/`, ben)).text();
const tags = html.replace(/="[^"]*"/g, '=""');
const why = { script: /<script>alert|<img src=x onerror/.test(tags), extImg: /<img[^>]+evil\.example/.test(html), js: html.includes('javascript:'), escaped: html.includes('&lt;img src=x onerror=alert(1)&gt;'), ugc: html.includes('rel="nofollow ugc noopener"') };
check('หน้ากระทู้: escape HTML ไม่มีสคริปต์/รูปภายนอก/javascript: ลิงก์เป็น nofollow ugc', !why.script && !why.extImg && !why.js && why.escaped && why.ugc, JSON.stringify(why));
check('ไม่แสดงอีเมลผู้ตั้งกระทู้', !html.includes('f1@example.invalid'));
check('กระทู้อยู่ในรายการและกรองหมวดได้', (await (await page('/forum/', ben)).text()).includes(`/forum/${t1}/`) && (await (await page('/forum/?c=coins', ben)).text()).includes(`/forum/${t1}/`) && !(await (await page('/forum/?c=orders', ben)).text()).includes(`/forum/${t1}/`));
check('ค้นหาด้วยคำในหัวข้อ / อักขระพิเศษ % ไม่พัง', (await (await page('/forum/?q=' + encodeURIComponent('เหรียญไม่ขึ้น'), ben)).text()).includes(`/forum/${t1}/`) && (await page('/forum/?q=%25_%5C', ben)).status === 200);

// ตอบ / ใหม่ / เลือกคำตอบ / มีประโยชน์
r = await reply(ben, { topic_id: t1, body_md: 'เหรียญจะเข้ากระเป๋าภายในไม่กี่นาที ลองรีเฟรชหน้าแล็บ', accept_terms: true });
const r1 = (await r.json()).id;
check('ตอบกระทู้สำเร็จ + นับคำตอบ', r.status === 201 && rows(`SELECT reply_count FROM forum_topics WHERE id = ${t1}`)[0].reply_count === 1);
check('เจ้าของกระทู้เห็น "มีคำตอบใหม่" ในกระทู้ของฉัน', (await (await page('/forum/?f=mine', ann)).text()).includes('มีคำตอบใหม่'));
await page(`/forum/${t1}/`, ann);
check('เปิดกระทู้แล้วป้ายใหม่หาย', !(await (await page('/forum/?f=mine', ann)).text()).includes('มีคำตอบใหม่'));
check('คนอื่น (ไม่ใช่เจ้าของ/แอดมิน) เลือกคำตอบไม่ได้', (await act(cat, { action: 'solve', topic_id: t1, reply_id: r1 })).status === 403);
check('เจ้าของเลือกคำตอบได้', (await act(ann, { action: 'solve', topic_id: t1, reply_id: r1 })).status === 200 && rows(`SELECT solved_reply_id FROM forum_topics WHERE id = ${t1}`)[0].solved_reply_id === r1);
check('กรอง "แก้ปัญหาแล้ว"', (await (await page('/forum/?f=solved', cat)).text()).includes(`/forum/${t1}/`));
let h = await (await act(cat, { action: 'helpful', reply_id: r1 })).json();
check('มีประโยชน์ / กดซ้ำยกเลิก / กดของตัวเองไม่ได้', h.helped === true && h.count === 1 && (await (await act(cat, { action: 'helpful', reply_id: r1 })).json()).count === 0 && (await act(ben, { action: 'helpful', reply_id: r1 })).status === 400);

// ทีมงาน
r = await reply(admin, { topic_id: t1, body_md: 'ทีมงานตรวจแล้ว เหรียญเข้าแล้วครับ', accept_terms: true });
check('แอดมินตอบ → ป้ายทีมงาน + team_replied', r.status === 201 && rows(`SELECT team_replied FROM forum_topics WHERE id = ${t1}`)[0].team_replied === 1 && (await (await page(`/forum/${t1}/`, ben)).text()).includes('team-badge'));
check('admin forum API: สมาชิกทั่วไป 401', (await fetch(B + '/api/admin/forum', { headers: H(ben) })).status === 401 && (await mod(ben, { target: 'topic', id: t1, action: 'lock' })).status === 401);
r = await topic(cat, { ...base, category: 'orders', title: 'สั่งซื้อแล้วจัดส่งกี่วัน', body_md: 'สั่ง Pico 2 W ไปเมื่อวาน อยากทราบระยะเวลาจัดส่งโดยประมาณ', accept_terms: true });
const t2 = (await r.json()).id;
const waiting = (await (await fetch(B + '/api/admin/forum?filter=waiting', { headers: H(admin) })).json()).topics.map((t) => t.id);
check('แอดมิน: "รอทีมงานตอบ" มีกระทู้ใหม่ ไม่มีกระทู้ที่ทีมงานตอบแล้ว', waiting.includes(t2) && !waiting.includes(t1));
check('แอดมินปิดรับคำตอบ → สมาชิกตอบไม่ได้ (403) · แอดมินยังตอบได้', (await mod(admin, { target: 'topic', id: t2, action: 'lock' })).status === 200 && (await reply(ben, { topic_id: t2, body_md: 'ตอบหน่อย' })).status === 403 && (await reply(admin, { topic_id: t2, body_md: 'ประมาณ 1-3 วันทำการครับ' })).status === 201);
await mod(admin, { target: 'topic', id: t2, action: 'pin' });
check('ปักหมุดขึ้นบนสุด', (await (await page('/forum/', ben)).text()).indexOf(`/forum/${t2}/`) < (await (await page('/forum/', ben)).text()).indexOf(`/forum/${t1}/`));

// รายงาน → ซ่อนอัตโนมัติ
r = await reply(dan, { topic_id: t1, body_md: 'ขายของถูก คลิกเลย', accept_terms: true });
const spam = (await r.json()).id;
const teamReply = rows(`SELECT id FROM forum_replies WHERE topic_id = ${t1} AND is_team = 1`)[0].id;
check('รายงานของตัวเองไม่ได้ / รายงานคำตอบทีมงานไม่ได้', (await act(dan, { action: 'report', target: 'reply', id: spam, reason: 'x' })).status === 400 && (await act(ben, { action: 'report', target: 'reply', id: teamReply, reason: 'x' })).status === 404);
for (const j of [ann, ben, ben, cat]) await act(j, { action: 'report', target: 'reply', id: spam, reason: 'สแปม' });
check('รายงานซ้ำนับครั้งเดียว · ครบ 3 คนซ่อนอัตโนมัติ', rows(`SELECT status, report_count, hidden_by FROM forum_replies WHERE id = ${spam}`)[0].hidden_by === 'auto-report' && rows(`SELECT reply_count FROM forum_topics WHERE id = ${t1}`)[0].reply_count === 2);
check('คำตอบที่ถูกซ่อน: คนอื่นไม่เห็น · เจ้าของเห็นพร้อมเหตุผล', !(await (await page(`/forum/${t1}/`, eve)).text()).includes('ขายของถูก') && (await (await page(`/forum/${t1}/`, dan)).text()).includes('คำตอบนี้ถูกระงับ'));
check('แอดมินเห็นในแท็บถูกระงับ แล้วคืนได้', (await (await fetch(B + '/api/admin/forum?filter=hidden', { headers: H(admin) })).json()).replies.some((x) => x.id === spam) && (await mod(admin, { target: 'reply', id: spam, action: 'restore' })).status === 200 && rows(`SELECT status, report_count FROM forum_replies WHERE id = ${spam}`)[0].report_count === 0);
check('แอดมินระงับกระทู้ → คนอื่น 404 · เจ้าของเห็นเหตุผล', (await mod(admin, { target: 'topic', id: t1, action: 'hide', reason: 'ทดสอบ' })).status === 200 && (await page(`/forum/${t1}/`, eve)).status === 404 && (await (await page(`/forum/${t1}/`, ann)).text()).includes('ทดสอบ'));
await mod(admin, { target: 'topic', id: t1, action: 'restore' });

// ลบของตัวเอง / ของคนอื่นไม่ได้
check('ลบคำตอบของคนอื่นไม่ได้', (await api(`/api/forum/replies?id=${r1}`, cat, undefined, 'DELETE')).status === 404);
check('ลบคำตอบที่ถูกเลือก → ยกเลิกคำตอบที่เลือก', (await api(`/api/forum/replies?id=${r1}`, ben, undefined, 'DELETE')).status === 204 && rows(`SELECT solved_reply_id FROM forum_topics WHERE id = ${t1}`)[0].solved_reply_id === null);
check('ลบกระทู้ของคนอื่นไม่ได้ · ลบของตัวเอง → 404 ทุกคน', (await api(`/api/forum/topics?id=${t2}`, ben, undefined, 'DELETE')).status === 404 && (await api(`/api/forum/topics?id=${t1}`, ann, undefined, 'DELETE')).status === 204 && (await page(`/forum/${t1}/`, ann)).status === 404);

// จำกัดจำนวน
for (let i = 0; i < 4; i++) await topic(eve, { ...base, title: `คำถามทดสอบจำนวน ${i}`, accept_terms: true });
check('ตั้งกระทู้เกิน 5 ต่อวัน → 429', (await topic(eve, { ...base, title: 'คำถามที่ 5 ของวัน' })).status === 201 && (await topic(eve, { ...base, title: 'คำถามที่ 6 ของวัน' })).status === 429);

if (failures) { console.log(`\n${failures} FAIL`); process.exit(1); }
