// ทดสอบหน่วย src/lib/courses.ts — รางวัล เหรียญ 300 ลำดับภารกิจ รางวัลครั้งเดียว คลังคำถาม
// รัน: npm run test:unit
import test from 'node:test';
import assert from 'node:assert/strict';
import { loadCourses, newDb, seed, user } from './harness.mjs';

globalThis.__TEST_ENV = {};
const L = await loadCourses();
const rewards = (db, sub) => db.raw.prepare('SELECT source_ref, xp, coins FROM lms_rewards WHERE user_sub = ? ORDER BY id').all(sub).map((r) => ({ ...r }));
const sum = (rows, k) => rows.reduce((a, r) => a + r[k], 0);
// ส่งคำตอบ "ตามตำแหน่งที่แสดงจริง" (ตัวเลือกถูกสลับต่อผู้เรียน) — right=false ส่งตัวเลือกที่ผิด
async function submit(db, u, mid, right = true) {
  const m = db.raw.prepare('SELECT * FROM lms_missions WHERE id = ?').get(mid);
  let a;
  if (m.check_mode === 'read') a = right;
  else {
    const d = await L.getDrawnCheck(db, u.id, { ...m });
    const shown = L.publicDrawn(d).options;
    const correct = d.check.options[d.check.answer];
    a = right ? shown.indexOf(correct) : shown.findIndex((o) => o !== correct);
  }
  return L.submitAnswer(db, u, mid, a);
}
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
  const r = await submit(db, u, m1, true);
  assert.equal(r.ok, true); assert.equal(r.passed, true); assert.equal(r.xp, 10); assert.equal(r.coins, 7);
  assert.deepEqual(rewards(db, 'u1'), [{ source_ref: `mission:${m1}`, xp: 10, coins: 7 }]);
  const again = await submit(db, u, m1, true);
  assert.equal(again.ok, true); assert.equal(again.already, true); assert.equal(again.review, true); assert.equal(again.xp, 0); assert.equal(again.coins, 0);
  assert.equal(rewards(db, 'u1').length, 1);
});

test('ตอบผิดไม่ได้รางวัล แต่นับ attempts และยังไม่ผ่าน', async () => {
  noBuyer();
  const db = newDb();
  const { missionIds: [m1] } = seed(db, { levels: [{ free: true, missions: [{}] }] });
  const r = await submit(db, user(), m1, false);
  assert.equal(r.passed, false); assert.equal(rewards(db, 'u1').length, 0);
  const p = db.raw.prepare('SELECT status, attempts FROM lms_progress WHERE user_sub=? AND mission_id=?').get('u1', m1);
  assert.deepEqual({ ...p }, { status: 'started', attempts: 1 });
});

test('ต้องผ่านภารกิจก่อนหน้า (409) · ผ่านแล้วถึงจะไปข้อถัดไปได้', async () => {
  noBuyer();
  const db = newDb();
  const { missionIds: [m1, m2] } = seed(db, { levels: [{ free: true, missions: [{}, {}] }] });
  const blocked = await submit(db, user(), m2, true);
  assert.equal(blocked.ok, false); assert.equal(blocked.status, 409);
  assert.equal(rewards(db, 'u1').length, 0);
  await submit(db, user(), m1, true);
  const ok = await submit(db, user(), m2, true);
  assert.equal(ok.ok, true); assert.equal(ok.passed, true);
});

test('ผู้ไม่มีสิทธิ์ซื้อ: ด่านไม่ฟรีได้ XP 50% เหรียญ 25% · ด่านฟรีได้เต็ม', async () => {
  noBuyer();
  const db = newDb();
  const { missionIds: [m1, m2] } = seed(db, {
    products: [{ sku: 'SKU1', name: 'B', slug: 'b' }],
    levels: [{ free: true, missions: [{ xp: 10, coins: 8 }] }, { free: false, missions: [{ xp: 20, coins: 40 }] }],
  });
  const a = await submit(db, user(), m1, true);
  assert.deepEqual([a.xp, a.coins], [10, 8]);
  const b = await submit(db, user(), m2, true);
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
  await submit(db, u, m1, true);
  const b = await submit(db, u, m2, true);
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
  await submit(db, u, m1, true); // มาตรฐาน 10 XP / 10 เหรียญ
  assert.equal(sum(rewards(db, 'buyer2'), 'coins'), 10);
  asBuyer(['SKU1']);
  await submit(db, u, m2, true); // ผ่านข้อ 2 ตอนมีสิทธิ์ → เติมส่วนต่างข้อ 1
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
  for (const m of c.missionIds) last = await submit(db, u, m, true);
  assert.equal(last.courseCompleted, true); assert.equal(last.bonusCoins, 45);
  const rows = rewards(db, 'u1');
  assert.equal(rows.filter((r) => r.source_ref.startsWith('course:')).length, 1);
  assert.equal(sum(rows, 'coins'), 300);
  // เริ่มใหม่แล้วผ่านซ้ำ → ไม่ได้เพิ่ม
  await L.restartCourse(db, 'u1', c.courseId);
  for (const m of c.missionIds) last = await submit(db, u, m, true);
  assert.equal(last.bonusCoins, 0);
  assert.equal(sum(rewards(db, 'u1'), 'coins'), 300);
  assert.equal(rewards(db, 'u1').length, 5);
});

test('ไม่ได้โบนัสจบ ถ้ามีด่านที่ยังไม่มีภารกิจเผยแพร่', async () => {
  noBuyer();
  const db = newDb();
  const c = seed(db, { levels: [{ free: true, missions: [{}] }, { free: true, missions: [{ status: 'draft' }] }] });
  const r = await submit(db, user(), c.missionIds[0], true);
  assert.equal(r.courseCompleted, false);
  assert.ok(!rewards(db, 'u1').some((x) => x.source_ref.startsWith('course:')));
});

test('หลักสูตร open: ได้ XP อย่างเดียว เหรียญ 0', async () => {
  noBuyer();
  const db = newDb();
  const c = seed(db, { kind: 'open', levels: [{ free: false, missions: [{ xp: 12, coins: 30, check: { type: 'read', question: 'อ่านจบ' } }] }] });
  const r = await submit(db, user(), c.missionIds[0], true);
  assert.equal(r.ok, true); assert.deepEqual([r.xp, r.coins], [12, 0]);
});

test('โหมดทดลอง/แบบร่าง: ผู้ใช้ทั่วไปมองไม่เห็น (404) · draft ไม่ได้เหรียญจริง', async () => {
  noBuyer();
  const db = newDb();
  const c = seed(db, { status: 'draft', levels: [{ free: true, missions: [{}] }] });
  const r = await submit(db, user(), c.missionIds[0], true);
  assert.equal(r.ok, false); assert.equal(r.status, 404);
  const admin = user('adm', 'a@example.invalid', { role: 'super_admin' });
  const a = await submit(db, admin, c.missionIds[0], true);
  assert.equal(a.ok, true); assert.equal(a.coins, 0); // ดูตัวอย่าง = ไม่ได้เหรียญ
  assert.ok(rewards(db, 'adm').every((x) => x.source_ref.startsWith('exp-')));
});

test('ภารกิจที่เป็นแบบร่าง (draft) ผู้เรียนทั่วไปส่งคำตอบไม่ได้', async () => {
  noBuyer();
  const db = newDb();
  const c = seed(db, { levels: [{ free: true, missions: [{ status: 'draft' }] }] });
  const r = await submit(db, user(), c.missionIds[0], true);
  assert.equal(r.ok, false); assert.equal(r.status, 404);
});

test('ส่งคำตอบพร้อมกัน: รางวัลภารกิจเดียวมีแถวเดียว (UNIQUE) ไม่ว่าจะกี่คำขอ', async () => {
  noBuyer();
  const db = newDb();
  const c = seed(db, { levels: [{ free: true, missions: [{ xp: 10, coins: 7 }, { xp: 10, coins: 7 }] }] });
  const u = user();
  const d = await L.getDrawnCheck(db, u.id, db.raw.prepare('SELECT * FROM lms_missions WHERE id = ?').get(c.missionIds[0]));
  const idx = L.publicDrawn(d).options.indexOf(d.check.options[d.check.answer]);
  await Promise.all(Array.from({ length: 8 }, () => L.submitAnswer(db, u, c.missionIds[0], idx)));
  assert.equal(rewards(db, 'u1').length, 1);
  assert.equal(sum(rewards(db, 'u1'), 'coins'), 7);
});

test('ผู้ใช้สองคนไม่ปะปนกัน', async () => {
  noBuyer();
  const db = newDb();
  const c = seed(db, { levels: [{ free: true, missions: [{ xp: 10, coins: 7 }, { xp: 10, coins: 7 }] }] });
  await submit(db, user('a', 'a@example.invalid'), c.missionIds[0], true);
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

// ---------- คลังคำถามแบบตาราง (migration 0029) ----------
test('publishBlocker: ต้องมีโจทย์ที่ใช้งานอยู่ ≥5 ข้อ (ยกเว้นโหมดอ่านจบ)', () => {
  assert.equal(L.MIN_ACTIVE_QUESTIONS, 5);
  assert.match(L.publishBlocker('questions', 4), /5/);
  assert.equal(L.publishBlocker('questions', 5), null);
  assert.equal(L.publishBlocker('questions', 0) !== null, true);
  assert.equal(L.publishBlocker('read', 0), null);
});

test('reductionBlocker: เผยแพร่แล้วลดต่ำกว่า 5 ไม่ได้ · เพิ่มได้ · draft ลดได้', () => {
  assert.ok(L.reductionBlocker('published', 5, 4));
  assert.equal(L.reductionBlocker('published', 6, 5), null);
  assert.equal(L.reductionBlocker('published', 3, 4), null);   // ภารกิจเก่าที่ต่ำกว่าขั้นต่ำ: เพิ่มได้
  assert.ok(L.reductionBlocker('published', 3, 2));            // …แต่ลดไม่ได้
  assert.equal(L.reductionBlocker('draft', 5, 1), null);
});

test('buildQuestion: ตรวจโจทย์จากแอดมิน', () => {
  const ok = L.buildQuestion({ type: 'choice', question: '  ชิปคืออะไร ', options: ['a', 'b'], answer: 1 });
  assert.equal(ok.ok, true); assert.equal(ok.question, 'ชิปคืออะไร');
  assert.deepEqual(JSON.parse(ok.spec_json), { options: ['a', 'b'], answer: 1 });
  for (const bad of [
    { type: 'read', question: 'q' }, { type: 'pool', question: 'q' }, { type: 'choice', question: '', options: ['a', 'b'], answer: 0 },
    { type: 'choice', question: 'q', options: ['a'], answer: 0 }, { type: 'choice', question: 'q', options: ['a', 'b'], answer: 2 },
    { type: 'value', question: 'q', accept: [] }, { type: 'range', question: 'q', min: 5, max: 1 },
  ]) assert.equal(L.buildQuestion(bad).ok, false, JSON.stringify(bad));
  assert.equal(L.buildQuestion({ type: 'range', question: 'q', min: 1, max: 2, unit: '°C' }).ok, true);
});

test('questionToCheck: spec เสีย/ไม่ครบ → null (ข้ามข้อนั้น) · ค่า null ใน spec ถือว่าไม่มี', () => {
  assert.equal(L.questionToCheck({ id: 'x', type: 'choice', question: 'q', spec_json: 'not json' }), null);
  assert.equal(L.questionToCheck({ id: 'x', type: 'choice', question: 'q', spec_json: '{"options":["a"],"answer":0}' }), null);
  const v = L.questionToCheck({ id: 'x', type: 'value', question: 'q', spec_json: '{"accept":["1"],"placeholder":null}' });
  assert.equal(v.type, 'value'); assert.equal(v.id, 'x');
});

test('โจทย์ที่ปิดใช้งาน (is_active=0) ไม่ถูกสุ่มและไม่นับ', async () => {
  noBuyer();
  const db = newDb();
  const qs = [0, 1, 2, 3, 4].map((i) => ({ type: 'choice', question: `Q${i}`, options: ['w', 'r'], answer: 1, is_active: i < 2 ? 1 : 0 }));
  seed(db, { levels: [{ free: true, missions: [{ check: { type: 'pool', questions: qs } }] }] });
  const m = { ...db.raw.prepare('SELECT * FROM lms_missions').get() };
  const spec = await L.getCheckSpec(db, m);
  assert.equal(spec.questions.length, 2);
  for (let i = 0; i < 20; i++) {
    const d = await L.getDrawnCheck(db, `u${i}`, m);
    assert.ok(['Q0', 'Q1'].includes(d.check.question));
  }
});

test('ไม่มีโจทย์ที่ใช้งานอยู่ → ส่งคำตอบไม่ได้ (500 แจ้งผู้ดูแล) ไม่ใช่ผ่านฟรี', async () => {
  noBuyer();
  const db = newDb();
  const c = seed(db, { levels: [{ free: true, missions: [{ check: { type: 'choice', question: 'Q', options: ['a', 'b'], answer: 0, is_active: 0 } }] }] });
  const r = await L.submitAnswer(db, user(), c.missionIds[0], 0);
  assert.equal(r.ok, false); assert.equal(r.status, 500);
  assert.equal(rewards(db, 'u1').length, 0);
});

test('เฉลย/คำอธิบายไม่หลุดออกไปกับโจทย์ที่ส่งหน้าเว็บ', async () => {
  noBuyer();
  const db = newDb();
  seed(db, { levels: [{ free: true, missions: [{}] }] });
  db.raw.exec(`UPDATE lms_check_questions SET explanation = 'SECRET-EXPLANATION', learning_objective = 'SECRET-OBJECTIVE'`);
  const m = { ...db.raw.prepare('SELECT * FROM lms_missions').get() };
  const pub = JSON.stringify(L.publicDrawn(await L.getDrawnCheck(db, 'u1', m)));
  assert.ok(!pub.includes('SECRET') && !pub.includes('answer'));
});

test('ข้อจำกัดของตาราง: โจทย์ซ้ำในภารกิจเดียว / type ผิด / difficulty ผิด ถูกปฏิเสธ', () => {
  const db = newDb();
  const c = seed(db, { levels: [{ free: true, missions: [{}] }] });
  const ins = (id, type, q, diff = 'medium') => db.raw.prepare(`INSERT INTO lms_check_questions (id, mission_id, type, question, spec_json, difficulty) VALUES (?,?,?,?,?,?)`).run(id, c.missionIds[0], type, q, '{}', diff);
  const existing = db.raw.prepare('SELECT question FROM lms_check_questions').get().question;
  assert.throws(() => ins('d1', 'choice', existing), /UNIQUE|constraint/i);   // โจทย์ซ้ำกับข้อเดิมในภารกิจเดียวกัน
  assert.throws(() => ins('d2', 'read', 'new'), /CHECK|constraint/i);
  assert.throws(() => ins('d3', 'choice', 'new2', 'impossible'), /CHECK|constraint/i);
  assert.throws(() => ins('d4', 'choice', '   '), /CHECK|constraint/i);
});

test('ลบภารกิจ → โจทย์ถูกลบตาม (CASCADE)', () => {
  const db = newDb();
  const c = seed(db, { levels: [{ free: true, missions: [{}] }] });
  assert.equal(db.raw.prepare('SELECT COUNT(*) n FROM lms_check_questions').get().n, 1);
  db.raw.prepare('DELETE FROM lms_missions WHERE id = ?').run(c.missionIds[0]);
  assert.equal(db.raw.prepare('SELECT COUNT(*) n FROM lms_check_questions').get().n, 0);
});

test('checkpointGaps: รายงานภารกิจที่เผยแพร่แล้วแต่โจทย์ที่ใช้งานอยู่ <5 (ไม่รวมโหมดอ่านจบ/แบบร่าง)', async () => {
  const db = newDb();
  const five = { type: 'pool', questions: [0, 1, 2, 3, 4].map((i) => ({ type: 'choice', question: `Q${i}`, options: ['a', 'b'], answer: 0 })) };
  const c = seed(db, { levels: [{ free: true, missions: [
    { check: five },                                                              // ครบ
    {},                                                                           // 1 ข้อ → ขาด
    { status: 'draft' },                                                          // ร่าง → ไม่รายงาน
    { check: { type: 'read', question: 'อ่านจบ' } },                              // อ่านจบ → ไม่รายงาน
  ] }] });
  const gaps = await L.checkpointGaps(db);
  assert.deepEqual(gaps.map((g) => [g.mission_id, g.active]), [[c.missionIds[1], 1]]);
});

test('ย้ายข้อมูล 0029: pool/ข้อเดียว/อ่านจบ ย้ายถูก · ตรวจคำตอบได้เหมือนเดิม · ล้าง lms_check_draws', async () => {
  const db = newDb({ legacy: true });
  const raw = db.raw;
  raw.exec('DELETE FROM lms_missions; DELETE FROM lms_levels; DELETE FROM lms_courses;');
  raw.exec(`INSERT INTO lms_courses (id, slug, title, board) VALUES (1,'c','T','B'); INSERT INTO lms_levels (id, course_id, order_index, title) VALUES (1,1,1,'L')`);
  const ins = (id, check) => raw.prepare(`INSERT INTO lms_missions (id, course_id, level_id, order_index, slug, title, body_md, check_json, status) VALUES (?,1,1,?,?,?,'x',?, 'published')`).run(id, id, `m${id}`, `M${id}`, JSON.stringify(check));
  ins(1, { type: 'pool', questions: [
    { type: 'choice', question: 'A', options: ['x', 'y', 'z'], answer: 2 },
    { type: 'value', question: 'B', placeholder: 'ph', accept: ['150', '150mhz'] },
    { type: 'range', question: 'C', min: 20, max: 30, unit: '°C' } ] });
  ins(2, { type: 'choice', question: 'S', options: ['p', 'q'], answer: 0 });
  ins(3, { type: 'read', question: 'อ่านจบ' });
  raw.exec(`INSERT INTO lms_check_draws (user_sub, mission_id, q_id) VALUES ('u', 1, 'oldhash')`);
  db.runMigration('0029_lms_check_questions.sql');
  assert.equal(raw.prepare('SELECT COUNT(*) n FROM lms_check_questions').get().n, 4);
  assert.equal(raw.prepare('SELECT COUNT(*) n FROM lms_check_draws').get().n, 0);
  assert.deepEqual(raw.prepare('SELECT id, check_mode FROM lms_missions ORDER BY id').all().map((r) => [r.id, r.check_mode]), [[1, 'questions'], [2, 'questions'], [3, 'read']]);
  const spec1 = await L.getCheckSpec(db, { ...raw.prepare('SELECT * FROM lms_missions WHERE id = 1').get() });
  assert.equal(spec1.questions.length, 3);
  const by = Object.fromEntries(spec1.questions.map((q) => [q.question, q]));
  assert.ok(L.gradeAnswer(by.A, 2) && !L.gradeAnswer(by.A, 0));
  assert.ok(L.gradeAnswer(by.B, '150 MHz') && by.B.placeholder === 'ph');
  assert.ok(L.gradeAnswer(by.C, '25') && !L.gradeAnswer(by.C, '31') && by.C.unit === '°C');
  const spec2 = await L.getCheckSpec(db, { ...raw.prepare('SELECT * FROM lms_missions WHERE id = 2').get() });
  assert.equal(spec2.questions.length, 1); assert.ok(L.gradeAnswer(spec2.questions[0], 0));
  const spec3 = await L.getCheckSpec(db, { ...raw.prepare('SELECT * FROM lms_missions WHERE id = 3').get() });
  assert.equal(spec3.kind, 'single'); assert.equal(spec3.check.type, 'read');
  // check_json เดิมยังอยู่ (ย้อนกลับโค้ดได้)
  assert.equal(JSON.parse(raw.prepare('SELECT check_json FROM lms_missions WHERE id = 2').get().check_json).type, 'choice');
});

test('ย้ายข้อมูล 0029 กับข้อมูลตั้งต้นจริงใน migration 0007: ทุกภารกิจที่มีโจทย์ย้ายครบ ไม่มีโจทย์ว่าง', async () => {
  const db = newDb({ legacy: true });
  const raw = db.raw;
  const before = raw.prepare(`SELECT COUNT(*) n FROM lms_missions WHERE json_extract(check_json,'$.type') IN ('choice','value','range')`).get().n;
  assert.ok(before > 0);
  db.runMigration('0029_lms_check_questions.sql');
  const q = raw.prepare('SELECT COUNT(*) n FROM lms_check_questions').get().n;
  assert.ok(q >= before);
  const bad = raw.prepare(`SELECT id FROM lms_check_questions`).all();
  for (const r of bad) {
    const row = raw.prepare('SELECT * FROM lms_check_questions WHERE id = ?').get(r.id);
    assert.ok(L.questionToCheck(row), `โจทย์ ${r.id} ต้องตรวจคำตอบได้`);
  }
});
