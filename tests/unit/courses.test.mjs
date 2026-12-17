// ทดสอบหน่วย src/lib/courses.ts — รางวัล เหรียญ 300 ลำดับภารกิจ รางวัลครั้งเดียว คลังคำถาม
// รัน: npm run test:unit
import test from 'node:test';
import assert from 'node:assert/strict';
import { loadCourses, newDb, seed, user } from './harness.mjs';

globalThis.__TEST_ENV = {};
const L = await loadCourses();
const rewards = (db, sub) => db.raw.prepare('SELECT source_ref, xp, coins FROM lms_rewards WHERE user_sub = ? ORDER BY id').all(sub).map((r) => ({ ...r }));
const sum = (rows, k) => rows.reduce((a, r) => a + r[k], 0);
const ans = (mission, right = true) => (right ? 1 : 0); // choice answer=1
const asBuyer = (skus) => {
  globalThis.__TEST_ENV = { INTERNAL_API_KEY: 'k', PIWD: { fetch: async () => new Response(JSON.stringify({ skus })) } };
};
const noBuyer = () => { globalThis.__TEST_ENV = {}; };

// ---------- ฟังก์ชันบริสุทธิ์ ----------
test('allocate: ผลรวมเท่า total เสมอ และไม่มีรายการได้ 0 เมื่อ total >= n', () => {
  for (const total of [0, 1, 5, 17, 255, 300]) for (const w of [[1], [1, 2], [1, 1, 2], [1, 2, 4, 8], [1, 1, 1, 1, 1, 2]]) {
    const out = L.allocate(total, w);
    assert.equal(out.reduce((a, b) => a + b, 0), total);
    if (total >= w.length) assert.ok(out.every((x) => x > 0), `${total}/${w}`);
  }
  assert.deepEqual(L.allocate(10, []), []);
});

test('planCoins: รวมภารกิจ + โบนัสจบ = 300 พอดี, ด่านหลังได้มากกว่า, บอสได้มากกว่า', () => {
  const levels = [1, 2, 3, 4].map((i) => ({ id: i, order_index: i }));
  const missions = []; let id = 0;
  for (const l of levels) for (let j = 1; j <= 4; j++) missions.push({ id: ++id, level_id: l.id, order_index: j });
  const p = L.planCoins(levels, missions);
  const total = p.completion + [...p.missions.values()].reduce((a, b) => a + b, 0);
  assert.equal(total, 300);
  assert.equal(p.completion, 45);
  const perLevel = levels.map((l) => missions.filter((m) => m.level_id === l.id).reduce((a, m) => a + p.missions.get(m.id), 0));
  for (let i = 1; i < perLevel.length; i++) assert.ok(perLevel[i] > perLevel[i - 1], 'ด่านหลังต้องได้มากกว่า');
  const lv1 = missions.filter((m) => m.level_id === 1).map((m) => p.missions.get(m.id));
  assert.ok(lv1[3] > lv1[0], 'บอสได้มากกว่าภารกิจอื่น');
});

test('planCoins: ด่านที่ไม่มีภารกิจไม่นับ และไม่เกินงบ', () => {
  const p = L.planCoins([{ id: 1, order_index: 1 }, { id: 2, order_index: 2 }], [{ id: 9, level_id: 1, order_index: 1 }]);
  assert.equal(p.completion + p.missions.get(9), 300);
  assert.deepEqual(L.planCoins([], [], 300), { completion: 0, missions: new Map() });
});

test('rewardFor: รางวัลมาตรฐาน XP 50% / เหรียญ 25%, เต็มเมื่อมีสิทธิ์, open ไม่มีเหรียญ', () => {
  const prod = { kind: 'product', status: 'published' };
  assert.deepEqual(L.rewardFor(prod, 20, 40, true), { xp: 20, coins: 40 });
  assert.deepEqual(L.rewardFor(prod, 20, 40, false), { xp: 10, coins: 10 });
  assert.deepEqual(L.rewardFor(prod, 1, 1, false), { xp: 1, coins: 1 }); // ขั้นต่ำ 1 เมื่อค่าเต็ม > 0
  assert.deepEqual(L.rewardFor(prod, 5, 0, false), { xp: 3, coins: 0 });
  assert.deepEqual(L.rewardFor({ kind: 'open', status: 'published' }, 10, 50, true), { xp: 10, coins: 0 });
});

test('rewardMode: เหรียญจริงเฉพาะ published, experiment ตามอัตรา, draft/coming_soon = 0', () => {
  assert.equal(L.rewardMode({ kind: 'product', status: 'published' }).rate, 1);
  assert.deepEqual(L.rewardMode({ kind: 'product', status: 'experiment', experiment_coin_rate: 0.2 }), { mode: 'experiment', rate: 0.2, prefix: 'exp-' });
  assert.equal(L.rewardMode({ kind: 'product', status: 'experiment', experiment_coin_rate: 5 }).rate, 1);
  assert.equal(L.rewardMode({ kind: 'product', status: 'draft', experiment_coin_rate: 0.9 }).rate, 0);
  assert.equal(L.rewardMode({ kind: 'open', status: 'published' }).rate, 0);
});

test('learnerLevel: 100 XP ต่อเลเวล', () => {
  assert.deepEqual([0, 99, 100, 250].map(L.learnerLevel), [1, 1, 2, 3]);
});

test('gradeAnswer: choice/value/range/read และอินพุตแปลกๆ', () => {
  const choice = { type: 'choice', question: 'q', options: ['a', 'b'], answer: 1 };
  assert.ok(L.gradeAnswer(choice, 1)); assert.ok(!L.gradeAnswer(choice, 0));
  assert.ok(!L.gradeAnswer(choice, '1')); assert.ok(!L.gradeAnswer(choice, 1.5)); assert.ok(!L.gradeAnswer(choice, null));
  const value = { type: 'value', question: 'q', accept: ['150000000', '150mhz'] };
  assert.ok(L.gradeAnswer(value, '150,000,000')); assert.ok(L.gradeAnswer(value, ' 150 MHz '));
  assert.ok(!L.gradeAnswer(value, '')); assert.ok(!L.gradeAnswer(value, 'x'.repeat(201))); assert.ok(!L.gradeAnswer(value, 150));
  const range = { type: 'range', question: 'q', min: 10, max: 20 };
  assert.ok(L.gradeAnswer(range, '15')); assert.ok(L.gradeAnswer(range, '20')); assert.ok(!L.gradeAnswer(range, '21')); assert.ok(!L.gradeAnswer(range, 'abc'));
  assert.ok(L.gradeAnswer({ type: 'read', question: 'q' }, true)); assert.ok(!L.gradeAnswer({ type: 'read', question: 'q' }, 'true'));
});

test('parseCheckSpec: ปฏิเสธเช็กพอยต์ที่ไม่ถูกต้อง · ปัจจุบันยอมรับคลัง 1 ข้อ (ช่องว่างที่ขั้น B จะปิด)', () => {
  assert.equal(L.parseCheckSpec('not json'), null);
  assert.equal(L.parseCheckSpec(JSON.stringify({ type: 'choice', question: 'q', options: ['a'], answer: 0 })), null);
  assert.equal(L.parseCheckSpec(JSON.stringify({ type: 'choice', question: 'q', options: ['a', 'b'], answer: 2 })), null);
  assert.equal(L.parseCheckSpec(JSON.stringify({ type: 'pool', questions: [] })), null);
  const dup = { type: 'choice', question: 'same', options: ['a', 'b'], answer: 0 };
  assert.equal(L.parseCheckSpec(JSON.stringify({ type: 'pool', questions: [dup, dup] })), null);
  const one = L.parseCheckSpec(JSON.stringify({ type: 'pool', questions: [dup] }));
  assert.equal(one.kind, 'pool'); // CURRENT BEHAVIOUR: ไม่บังคับ ≥5 ข้อ
});

test('publicCheck/publicDrawn ไม่มีเฉลยหลุด', () => {
  const c = { type: 'choice', question: 'q', options: ['a', 'b', 'c'], answer: 2 };
  assert.ok(!('answer' in L.publicCheck(c)));
  const v = L.publicCheck({ type: 'value', question: 'q', accept: ['secret'] });
  assert.ok(!JSON.stringify(v).includes('secret'));
  const d = L.publicDrawn({ qid: 'x', check: c, perm: [2, 0, 1] });
  assert.deepEqual(d.options, ['c', 'a', 'b']); assert.ok(!('answer' in d));
});

// ---------- submitAnswer + ฐานข้อมูล ----------
test('ผ่านครั้งแรกได้ XP/เหรียญเต็ม (ด่านฟรี) · ซ้ำไม่ได้เพิ่ม', async () => {
  noBuyer();
  const db = newDb();
  const { missionIds: [m1] } = seed(db, { levels: [{ free: true, missions: [{ xp: 10, coins: 7 }, { xp: 10, coins: 7 }] }] });
  const u = user();
  const r = await L.submitAnswer(db, u, m1, 1);
  assert.equal(r.ok, true); assert.equal(r.passed, true); assert.equal(r.xp, 10); assert.equal(r.coins, 7);
  assert.deepEqual(rewards(db, 'u1'), [{ source_ref: `mission:${m1}`, xp: 10, coins: 7 }]);
  const again = await L.submitAnswer(db, u, m1, 1);
  assert.equal(again.ok, true); assert.equal(again.already, true); assert.equal(again.review, true); assert.equal(again.xp, 0); assert.equal(again.coins, 0);
  assert.equal(rewards(db, 'u1').length, 1);
});

test('ตอบผิดไม่ได้รางวัล แต่นับ attempts และยังไม่ผ่าน', async () => {
  noBuyer();
  const db = newDb();
  const { missionIds: [m1] } = seed(db, { levels: [{ free: true, missions: [{}] }] });
  const r = await L.submitAnswer(db, user(), m1, 0);
  assert.equal(r.passed, false); assert.equal(rewards(db, 'u1').length, 0);
  const p = db.raw.prepare('SELECT status, attempts FROM lms_progress WHERE user_sub=? AND mission_id=?').get('u1', m1);
  assert.deepEqual({ ...p }, { status: 'started', attempts: 1 });
});

test('ต้องผ่านภารกิจก่อนหน้า (409) · ผ่านแล้วถึงจะไปข้อถัดไปได้', async () => {
  noBuyer();
  const db = newDb();
  const { missionIds: [m1, m2] } = seed(db, { levels: [{ free: true, missions: [{}, {}] }] });
  const blocked = await L.submitAnswer(db, user(), m2, 1);
  assert.equal(blocked.ok, false); assert.equal(blocked.status, 409);
  assert.equal(rewards(db, 'u1').length, 0);
  await L.submitAnswer(db, user(), m1, 1);
  const ok = await L.submitAnswer(db, user(), m2, 1);
  assert.equal(ok.ok, true); assert.equal(ok.passed, true);
});

test('ผู้ไม่มีสิทธิ์ซื้อ: ด่านไม่ฟรีได้ XP 50% เหรียญ 25% · ด่านฟรีได้เต็ม', async () => {
  noBuyer();
  const db = newDb();
  const { missionIds: [m1, m2] } = seed(db, {
    products: [{ sku: 'SKU1', name: 'B', slug: 'b' }],
    levels: [{ free: true, missions: [{ xp: 10, coins: 8 }] }, { free: false, missions: [{ xp: 20, coins: 40 }] }],
  });
  const a = await L.submitAnswer(db, user(), m1, 1);
  assert.deepEqual([a.xp, a.coins], [10, 8]);
  const b = await L.submitAnswer(db, user(), m2, 1);
  assert.deepEqual([b.xp, b.coins], [10, 10]);
});

test('ผู้มีสิทธิ์ (ซื้อ SKU ที่ผูกแล็บ) ได้รางวัลเต็มทุกด่าน', async () => {
  asBuyer(['SKU1']);
  const db = newDb();
  const { missionIds: [, m2] } = seed(db, {
    products: [{ sku: 'SKU1', name: 'B', slug: 'b' }],
    levels: [{ free: true, missions: [{}] }, { free: false, missions: [{ xp: 20, coins: 40 }] }],
  });
  const u = user('buyer1', 'buyer1@example.invalid');
  const [m1] = db.raw.prepare('SELECT id FROM lms_missions ORDER BY id').all().map((r) => r.id);
  await L.submitAnswer(db, u, m1, 1);
  const b = await L.submitAnswer(db, u, m2, 1);
  assert.deepEqual([b.xp, b.coins], [20, 40]);
  noBuyer();
});

test('ซื้อทีหลัง: ได้ส่วนต่างย้อนหลัง (topup-) ครั้งเดียว ไม่ซ้ำ', async () => {
  noBuyer();
  const db = newDb();
  const { missionIds: [m1, m2] } = seed(db, {
    products: [{ sku: 'SKU1', name: 'B', slug: 'b' }],
    levels: [{ free: false, missions: [{ xp: 20, coins: 40 }, { xp: 20, coins: 40 }] }],
  });
  const u = user('buyer2', 'buyer2@example.invalid');
  await L.submitAnswer(db, u, m1, 1); // มาตรฐาน 10 XP / 10 เหรียญ
  assert.equal(sum(rewards(db, 'buyer2'), 'coins'), 10);
  asBuyer(['SKU1']);
  await L.submitAnswer(db, u, m2, 1); // ผ่านข้อ 2 ตอนมีสิทธิ์ → เติมส่วนต่างข้อ 1
  const rows = rewards(db, 'buyer2');
  const top = rows.find((r) => r.source_ref === `topup-mission:${m1}`);
  assert.deepEqual({ xp: top.xp, coins: top.coins }, { xp: 10, coins: 30 });
  assert.equal(sum(rows, 'coins'), 10 + 30 + 40 + 45); // + โบนัสจบแล็บ (ผ่านครบ 2 ภารกิจ ตอนมีสิทธิ์เต็ม)
  // เรียกซ้ำไม่เติมอีก
  const course = db.raw.prepare('SELECT * FROM lms_courses').get();
  const tree = await L.getCourseTree(db, course.id);
  assert.equal(await L.grantFullTopUp(db, u, course, tree.levels, tree.missions), 0);
  noBuyer();
});

test('จบแล็บ: ได้โบนัสครั้งเดียว · ผลรวมเหรียญ = ที่ตั้งไว้ (ไม่เกิน 300)', async () => {
  noBuyer();
  const db = newDb();
  const levels = [{ free: true, missions: [{}, {}] }, { free: true, missions: [{}, {}] }];
  const plan = L.planCoins([{ id: 1, order_index: 1 }, { id: 2, order_index: 2 }], [1, 2, 3, 4].map((i) => ({ id: i, level_id: i <= 2 ? 1 : 2, order_index: i <= 2 ? i : i - 2 })));
  const c = seed(db, { completion: { xp: 100, coins: plan.completion }, levels: levels.map((l, li) => ({ ...l, missions: l.missions.map((_, j) => ({ xp: 10, coins: plan.missions.get(li * 2 + j + 1) })) })) });
  const u = user();
  let last;
  for (const m of c.missionIds) last = await L.submitAnswer(db, u, m, 1);
  assert.equal(last.courseCompleted, true); assert.equal(last.bonusCoins, 45);
  const rows = rewards(db, 'u1');
  assert.equal(rows.filter((r) => r.source_ref.startsWith('course:')).length, 1);
  assert.equal(sum(rows, 'coins'), 300);
  // เริ่มใหม่แล้วผ่านซ้ำ → ไม่ได้เพิ่ม
  await L.restartCourse(db, 'u1', c.courseId);
  for (const m of c.missionIds) last = await L.submitAnswer(db, u, m, 1);
  assert.equal(last.bonusCoins, 0);
  assert.equal(sum(rewards(db, 'u1'), 'coins'), 300);
  assert.equal(rewards(db, 'u1').length, 5);
});

test('ไม่ได้โบนัสจบ ถ้ามีด่านที่ยังไม่มีภารกิจเผยแพร่', async () => {
  noBuyer();
  const db = newDb();
  const c = seed(db, { levels: [{ free: true, missions: [{}] }, { free: true, missions: [{ status: 'draft' }] }] });
  const r = await L.submitAnswer(db, user(), c.missionIds[0], 1);
  assert.equal(r.courseCompleted, false);
  assert.ok(!rewards(db, 'u1').some((x) => x.source_ref.startsWith('course:')));
});

test('หลักสูตร open: ได้ XP อย่างเดียว เหรียญ 0', async () => {
  noBuyer();
  const db = newDb();
  const c = seed(db, { kind: 'open', levels: [{ free: false, missions: [{ xp: 12, coins: 30, check: { type: 'read', question: 'อ่านจบ' } }] }] });
  const r = await L.submitAnswer(db, user(), c.missionIds[0], true);
  assert.equal(r.ok, true); assert.deepEqual([r.xp, r.coins], [12, 0]);
});

test('โหมดทดลอง/แบบร่าง: ผู้ใช้ทั่วไปมองไม่เห็น (404) · draft ไม่ได้เหรียญจริง', async () => {
  noBuyer();
  const db = newDb();
  const c = seed(db, { status: 'draft', levels: [{ free: true, missions: [{}] }] });
  const r = await L.submitAnswer(db, user(), c.missionIds[0], 1);
  assert.equal(r.ok, false); assert.equal(r.status, 404);
  const admin = user('adm', 'a@example.invalid', { role: 'super_admin' });
  const a = await L.submitAnswer(db, admin, c.missionIds[0], 1);
  assert.equal(a.ok, true); assert.equal(a.coins, 0); // ดูตัวอย่าง = ไม่ได้เหรียญ
  assert.ok(rewards(db, 'adm').every((x) => x.source_ref.startsWith('exp-')));
});

test('ภารกิจที่เป็นแบบร่าง (draft) ผู้เรียนทั่วไปส่งคำตอบไม่ได้', async () => {
  noBuyer();
  const db = newDb();
  const c = seed(db, { levels: [{ free: true, missions: [{ status: 'draft' }] }] });
  const r = await L.submitAnswer(db, user(), c.missionIds[0], 1);
  assert.equal(r.ok, false); assert.equal(r.status, 404);
});

test('ส่งคำตอบพร้อมกัน: รางวัลภารกิจเดียวมีแถวเดียว (UNIQUE) ไม่ว่าจะกี่คำขอ', async () => {
  noBuyer();
  const db = newDb();
  const c = seed(db, { levels: [{ free: true, missions: [{ xp: 10, coins: 7 }, { xp: 10, coins: 7 }] }] });
  await Promise.all(Array.from({ length: 8 }, () => L.submitAnswer(db, user(), c.missionIds[0], 1)));
  assert.equal(rewards(db, 'u1').length, 1);
  assert.equal(sum(rewards(db, 'u1'), 'coins'), 7);
});

test('ผู้ใช้สองคนไม่ปะปนกัน', async () => {
  noBuyer();
  const db = newDb();
  const c = seed(db, { levels: [{ free: true, missions: [{ xp: 10, coins: 7 }, { xp: 10, coins: 7 }] }] });
  await L.submitAnswer(db, user('a', 'a@example.invalid'), c.missionIds[0], 1);
  assert.equal(rewards(db, 'b').length, 0);
  assert.equal((await L.getLearnerStats(db, 'a')).xp, 10);
  assert.equal((await L.getLearnerStats(db, 'b')).xp, 0);
});

// ---------- คลังคำถามสุ่ม ----------
const pool = (n) => ({ type: 'pool', questions: Array.from({ length: n }, (_, i) => ({ type: 'choice', question: `Q${i}`, options: ['w', 'r', 'x'], answer: 1 })) });

test('คลังสุ่ม: ได้ 1 ข้อ, ใช้ข้อเดิมซ้ำจนกว่าจะตอบ, ไม่เปิดเฉลย', async () => {
  noBuyer();
  const db = newDb();
  const c = seed(db, { levels: [{ free: true, missions: [{ check: pool(5) }] }] });
  const m = db.raw.prepare('SELECT * FROM lms_missions').get();
  const d1 = await L.getDrawnCheck(db, 'u1', m);
  const d2 = await L.getDrawnCheck(db, 'u1', m);
  assert.equal(d1.qid, d2.qid);
  assert.ok(!('answer' in L.publicDrawn(d1)));
});

test('คลังสุ่ม: ตรวจตามโจทย์ที่เซิร์ฟเวอร์จับให้ (ตัวเลือกถูกสลับ) · หลังตอบสุ่มข้อใหม่ ไม่ซ้ำจนครบคลัง', async () => {
  noBuyer();
  const db = newDb();
  const c = seed(db, { levels: [{ free: true, missions: [{ check: pool(5) }] }] });
  const m = db.raw.prepare('SELECT * FROM lms_missions').get();
  const seen = new Set();
  for (let i = 0; i < 5; i++) {
    const d = await L.getDrawnCheck(db, 'u1', m);
    assert.ok(!seen.has(d.qid), 'ต้องไม่ซ้ำภายในรอบเดียวกัน');
    seen.add(d.qid);
    const shown = L.publicDrawn(d).options; // ตำแหน่งที่แสดง
    const rightIdx = shown.indexOf('r');
    const res = await L.submitAnswer(db, user(), c.missionIds[0], rightIdx);
    assert.equal(res.passed, true, 'ตอบตามตำแหน่งที่แสดงต้องถูก');
  }
  assert.equal(seen.size, 5);
});

test('คลังสุ่ม: ตอบผิดตำแหน่งที่แสดง = ผิด และคำขอที่ index นอกช่วงไม่ผ่าน', async () => {
  noBuyer();
  const db = newDb();
  const c = seed(db, { levels: [{ free: true, missions: [{ check: pool(5) }] }] });
  const m = db.raw.prepare('SELECT * FROM lms_missions').get();
  const d = await L.getDrawnCheck(db, 'u1', m);
  const wrongIdx = L.publicDrawn(d).options.indexOf('w');
  assert.equal((await L.submitAnswer(db, user(), c.missionIds[0], wrongIdx)).passed, false);
  assert.equal((await L.submitAnswer(db, user(), c.missionIds[0], 99)).passed, false);
  assert.equal((await L.submitAnswer(db, user(), c.missionIds[0], -1)).passed, false);
  assert.equal(rewards(db, 'u1').length, 0);
});

test('คลังสุ่ม: ผู้เรียนแต่ละคนมีสถานะการจับโจทย์ของตัวเอง', async () => {
  noBuyer();
  const db = newDb();
  seed(db, { levels: [{ free: true, missions: [{ check: pool(20) }] }] });
  const m = db.raw.prepare('SELECT * FROM lms_missions').get();
  await L.getDrawnCheck(db, 'a', m); await L.getDrawnCheck(db, 'b', m);
  const rows = db.raw.prepare('SELECT user_sub FROM lms_check_draws').all().map((r) => r.user_sub).sort();
  assert.deepEqual(rows, ['a', 'b']);
});
