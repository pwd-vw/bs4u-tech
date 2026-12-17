// ทดสอบ src/lib/lmsContent.ts — workflow ตรวจ/อนุมัติ, ยืนยันเขียนทับ, นำเข้า/ส่งออก JSON
// รัน: npm run test:unit
import test from 'node:test';
import assert from 'node:assert/strict';
import { loadModule, newDb, seed } from './harness.mjs';

globalThis.__TEST_ENV = {};
const W = await loadModule('src/lib/lmsContent.ts');
const five = (pre = 'Q') => ({ type: 'pool', questions: [0, 1, 2, 3, 4].map((i) => ({ type: 'choice', question: `${pre}${i}`, options: ['a', 'b'], answer: 0 })) });
const status = (db, id) => db.raw.prepare('SELECT status FROM lms_missions WHERE id = ?').get(id).status;
const log = (db, id) => db.raw.prepare('SELECT action, from_status, to_status, actor, note FROM lms_content_log WHERE mission_id = ? ORDER BY id').all(id).map((r) => ({ ...r }));
const draftMission = (db, check = five()) => {
  const c = seed(db, { levels: [{ free: true, missions: [{ check, status: 'draft' }] }] });
  return { ...c, id: c.missionIds[0] };
};

test('transitionBlocker: ลำดับที่อนุญาต · ข้ามขั้นไม่ได้ · ปฏิเสธต้องมีเหตุผล · อนุมัติ/เผยแพร่ต้อง ≥5 โจทย์', () => {
  const ok = { mode: 'questions', activeQuestions: 5 };
  assert.equal(W.transitionBlocker('draft', 'in_review', ok), null);
  assert.equal(W.transitionBlocker('in_review', 'approved', ok), null);
  assert.equal(W.transitionBlocker('approved', 'published', ok), null);
  assert.equal(W.transitionBlocker('published', 'draft', ok), null);
  assert.equal(W.transitionBlocker('approved', 'draft', ok), null);
  for (const [f, t] of [['draft', 'approved'], ['draft', 'published'], ['in_review', 'published'], ['published', 'approved'], ['published', 'in_review'], ['draft', 'draft']])
    assert.ok(W.transitionBlocker(f, t, ok), `${f}→${t}`);
  assert.ok(W.transitionBlocker('in_review', 'draft', { ...ok, note: '  ' }));
  assert.equal(W.transitionBlocker('in_review', 'draft', { ...ok, note: 'แก้โจทย์ข้อ 2' }), null);
  assert.ok(W.transitionBlocker('in_review', 'approved', { mode: 'questions', activeQuestions: 4 }));
  assert.equal(W.transitionBlocker('in_review', 'approved', { mode: 'read', activeQuestions: 0 }), null);
  assert.equal(W.transitionBlocker('draft', 'in_review', { mode: 'questions', activeQuestions: 0 }), null);   // ส่งตรวจได้ แต่ยังอนุมัติไม่ได้
});

test('changeMissionStatus: เดินครบ draft→in_review→approved→published พร้อมบันทึกผู้ทำและ log', async () => {
  const db = newDb(); const m = draftMission(db);
  assert.deepEqual(await W.changeMissionStatus(db, m.id, 'in_review', 'a@x.invalid'), { ok: true, from: 'draft', to: 'in_review' });
  assert.equal((await W.changeMissionStatus(db, m.id, 'approved', 'b@x.invalid', 'ผ่าน')).ok, true);
  const row = db.raw.prepare('SELECT approved_by, reviewed_by, review_note FROM lms_missions WHERE id = ?').get(m.id);
  assert.equal(row.approved_by, 'b@x.invalid'); assert.equal(row.reviewed_by, 'a@x.invalid'); assert.equal(row.review_note, 'ผ่าน');
  assert.equal((await W.changeMissionStatus(db, m.id, 'published', 'b@x.invalid')).ok, true);
  assert.equal(status(db, m.id), 'published');
  assert.deepEqual(log(db, m.id).map((l) => `${l.from_status}>${l.to_status}:${l.actor}`), ['draft>in_review:a@x.invalid', 'in_review>approved:b@x.invalid', 'approved>published:b@x.invalid']);
});

test('changeMissionStatus: ปฏิเสธ → draft ล้างการอนุมัติและเก็บเหตุผล · ข้ามขั้น/สถานะเพี้ยน/ไม่พบ ถูกปฏิเสธ', async () => {
  const db = newDb(); const m = draftMission(db);
  assert.equal((await W.changeMissionStatus(db, m.id, 'published', 'a@x.invalid')).status, 409);
  assert.equal((await W.changeMissionStatus(db, m.id, 'nonsense', 'a@x.invalid')).status, 400);
  assert.equal((await W.changeMissionStatus(db, 999999, 'in_review', 'a@x.invalid')).status, 404);
  await W.changeMissionStatus(db, m.id, 'in_review', 'a@x.invalid');
  assert.equal((await W.changeMissionStatus(db, m.id, 'draft', 'b@x.invalid', '')).status, 409);          // ไม่มีเหตุผล
  assert.equal((await W.changeMissionStatus(db, m.id, 'draft', 'b@x.invalid', 'โจทย์ข้อ 3 กำกวม')).ok, true);
  const r = db.raw.prepare('SELECT status, approved_by, review_note FROM lms_missions WHERE id = ?').get(m.id);
  assert.deepEqual({ ...r }, { status: 'draft', approved_by: null, review_note: 'โจทย์ข้อ 3 กำกวม' });
});

test('changeMissionStatus: อนุมัติ/เผยแพร่ไม่ได้ถ้าโจทย์ที่ใช้งานอยู่ <5 · โหมดอ่านจบผ่านได้', async () => {
  const db = newDb();
  const few = draftMission(db, { type: 'choice', question: 'one', options: ['a', 'b'], answer: 0 });
  await W.changeMissionStatus(db, few.id, 'in_review', 'a@x.invalid');
  const r = await W.changeMissionStatus(db, few.id, 'approved', 'a@x.invalid');
  assert.equal(r.ok, false); assert.equal(r.status, 409); assert.match(r.error, /5/);
  const rd = draftMission(db, { type: 'read', question: 'อ่านจบ' });
  await W.changeMissionStatus(db, rd.id, 'in_review', 'a@x.invalid');
  assert.equal((await W.changeMissionStatus(db, rd.id, 'approved', 'a@x.invalid')).ok, true);
});

test('changeMissionStatus: กดซ้ำ/พร้อมกัน — สำเร็จครั้งเดียว มี log แถวเดียว', async () => {
  const db = newDb(); const m = draftMission(db);
  await W.changeMissionStatus(db, m.id, 'in_review', 'a@x.invalid');
  const rs = await Promise.all([1, 2, 3, 4].map(() => W.changeMissionStatus(db, m.id, 'approved', 'a@x.invalid')));
  assert.equal(rs.filter((r) => r.ok).length, 1);
  assert.equal(log(db, m.id).filter((l) => l.to_status === 'approved').length, 1);
});

test('guardContentEdit: เผยแพร่แล้วต้อง confirm · รอตรวจ/อนุมัติแล้วแก้ → กลับ draft + log', async () => {
  const db = newDb(); const m = draftMission(db);
  assert.deepEqual(await W.guardContentEdit(db, m.id, false, 'a@x.invalid'), { ok: true, demoted: false });   // draft แก้ได้เลย
  await W.changeMissionStatus(db, m.id, 'in_review', 'a@x.invalid');
  await W.changeMissionStatus(db, m.id, 'approved', 'b@x.invalid');
  assert.deepEqual(await W.guardContentEdit(db, m.id, false, 'c@x.invalid'), { ok: true, demoted: true });
  assert.equal(status(db, m.id), 'draft');
  assert.equal(db.raw.prepare('SELECT approved_by FROM lms_missions WHERE id = ?').get(m.id).approved_by, null);
  assert.equal(log(db, m.id).at(-1).action, 'demote');
  await W.changeMissionStatus(db, m.id, 'in_review', 'a@x.invalid'); await W.changeMissionStatus(db, m.id, 'approved', 'a@x.invalid'); await W.changeMissionStatus(db, m.id, 'published', 'a@x.invalid');
  const no = await W.guardContentEdit(db, m.id, false, 'c@x.invalid');
  assert.equal(no.ok, false); assert.equal(no.status, 409); assert.equal(no.needs_confirm, true);
  assert.equal(status(db, m.id), 'published');                                                          // ไม่ถูกแตะ
  assert.deepEqual(await W.guardContentEdit(db, m.id, true, 'c@x.invalid'), { ok: true, demoted: false });
  assert.equal((await W.guardContentEdit(db, 424242, true, 'c@x.invalid')).status, 404);
});

test('guardContentEdit: แก้พร้อมกันหลายคำขอ — demote และ log ครั้งเดียว', async () => {
  const db = newDb(); const m = draftMission(db);
  await W.changeMissionStatus(db, m.id, 'in_review', 'a@x.invalid'); await W.changeMissionStatus(db, m.id, 'approved', 'a@x.invalid');
  const rs = await Promise.all([1, 2, 3].map(() => W.guardContentEdit(db, m.id, false, 'c@x.invalid')));
  assert.ok(rs.every((r) => r.ok));
  assert.equal(log(db, m.id).filter((l) => l.action === 'demote').length, 1);
  assert.equal(status(db, m.id), 'draft');
});

test('validateMission: ตรวจฟิลด์ (slug, ตัวเลข, ลิงก์ https, FAQ, kit, โหมดอ่านจบ)', () => {
  const base = { order_index: 1, slug: 'ok-slug', title: 'T', body_md: 'x' };
  assert.equal(W.validateMission(base).ok, true);
  const bad = [{ ...base, slug: 'Bad Slug' }, { ...base, title: '' }, { ...base, body_md: '  ' }, { ...base, order_index: 0 }, { ...base, xp: -1 }, { ...base, coins: 301 },
    { ...base, links_json: [{ label: 'x', url: 'http://insecure.example' }] }, { ...base, faq_json: [{ q: 1 }] }, { ...base, kit_json: [{ name: 'x', slug: 'javascript:alert(1)' }] }, { ...base, check_mode: 'pool' }];
  for (const b of bad) assert.equal(W.validateMission(b).ok, false, JSON.stringify(b));
  const rd = W.validateMission({ ...base, check_mode: 'read', read_prompt: 'อ่านจบแล้ว' });
  assert.equal(rd.ok, true); assert.deepEqual(JSON.parse(rd.v.check_json), { type: 'read', question: 'อ่านจบแล้ว' });
  assert.equal(W.validateMission(base).v.check_json, null);
});

// ---------- นำเข้า / ส่งออก ----------
const srcCourse = (db) => seed(db, { kind: 'product', completion: { xp: 100, coins: 45 }, levels: [
  { free: true, missions: [{ xp: 10, coins: 20, check: five('A') }, { xp: 10, coins: 20, check: { type: 'read', question: 'อ่านจบ' } }] },
  { free: false, missions: [{ xp: 20, coins: 40, check: five('B') }] },
] });

test('ส่งออก→นำเข้า: สร้างหลักสูตรใหม่ในฐานข้อมูลเปล่า ได้ครบและทุกภารกิจเป็น draft', async () => {
  const a = newDb(); const c = srcCourse(a);
  a.raw.exec(`UPDATE lms_check_questions SET explanation = 'EXP', learning_objective = 'OBJ', difficulty = 'hard' WHERE question = 'A0'`);
  const doc = JSON.parse(JSON.stringify(await W.exportCourse(a, c.courseId)));
  assert.equal(doc.format, 'bs4u-lms-content'); assert.equal(doc.levels.length, 2);
  assert.equal(doc.levels[0].missions[0].questions.length, 5);
  assert.equal(doc.levels[0].missions[1].check_mode, 'read'); assert.deepEqual(doc.levels[0].missions[1].questions, []);
  const b = newDb();
  const { report, statements } = await W.planImport(b, doc, 'imp@x.invalid');
  assert.equal(report.ok, true, report.errors.join('|'));
  assert.deepEqual([report.totals.missions_create, report.totals.questions_create, report.totals.levels], [3, 10, 2]);
  await b.batch(statements);
  assert.equal(b.raw.prepare('SELECT COUNT(*) n FROM lms_missions').get().n, 3);
  assert.equal(b.raw.prepare("SELECT COUNT(*) n FROM lms_missions WHERE status = 'draft'").get().n, 3);
  assert.equal(b.raw.prepare('SELECT COUNT(*) n FROM lms_check_questions').get().n, 10);
  assert.equal(b.raw.prepare("SELECT status FROM lms_courses").get().status, 'draft');
  const q = b.raw.prepare("SELECT explanation, learning_objective, difficulty FROM lms_check_questions WHERE question = 'A0'").get();
  assert.deepEqual({ ...q }, { explanation: 'EXP', learning_objective: 'OBJ', difficulty: 'hard' });
  assert.equal(b.raw.prepare("SELECT check_mode FROM lms_missions WHERE check_mode = 'read'").all().length, 1);
  assert.equal(b.raw.prepare("SELECT COUNT(*) n FROM lms_content_log WHERE action = 'import'").get().n, 3);
  // ส่งออกจาก B แล้วเทียบกับ A (เนื้อหาเท่ากัน ยกเว้นสถานะ)
  const back = JSON.parse(JSON.stringify(await W.exportCourse(b, b.raw.prepare('SELECT id FROM lms_courses').get().id)));
  const strip = (d) => JSON.stringify(d.levels.map((l) => ({ ...l, missions: l.missions.map(({ status: _s, ...m }) => m) })));
  assert.equal(strip(back), strip(doc));
});

test('นำเข้าซ้ำ (ไฟล์เดิม) = อัปเดต ไม่สร้างซ้ำ · โจทย์จับคู่ด้วยข้อความ · ไม่ลบสิ่งที่ไม่อยู่ในไฟล์', async () => {
  const a = newDb(); const c = srcCourse(a);
  const doc = JSON.parse(JSON.stringify(await W.exportCourse(a, c.courseId)));
  const b = newDb();
  await b.batch((await W.planImport(b, doc, 'i@x.invalid')).statements);
  b.raw.exec(`INSERT INTO lms_check_questions (id, mission_id, position, type, question, spec_json) SELECT 'extra', id, 99, 'value', 'ข้อเพิ่มเอง', '{"accept":["1"]}' FROM lms_missions WHERE slug = (SELECT slug FROM lms_missions LIMIT 1)`);
  const again = await W.planImport(b, doc, 'i@x.invalid');
  assert.equal(again.report.ok, true);
  assert.deepEqual([again.report.totals.missions_create, again.report.totals.missions_update, again.report.totals.questions_create, again.report.totals.questions_update], [0, 3, 0, 10]);
  await b.batch(again.statements);
  assert.equal(b.raw.prepare('SELECT COUNT(*) n FROM lms_missions').get().n, 3);
  assert.equal(b.raw.prepare('SELECT COUNT(*) n FROM lms_check_questions').get().n, 11);   // 10 + ข้อเพิ่มเองยังอยู่
});

test('นำเข้าทับภารกิจที่เผยแพร่อยู่: ต้อง confirm · หลังนำเข้ากลับเป็น draft · ภารกิจนอกไฟล์ไม่ถูกแตะ', async () => {
  const db = newDb(); const c = srcCourse(db);
  const doc = JSON.parse(JSON.stringify(await W.exportCourse(db, c.courseId)));
  const course = db.raw.prepare('SELECT slug FROM lms_courses').get();
  doc.levels[0].missions[0].title = 'ชื่อใหม่ที่นำเข้า';
  doc.levels[1].missions = [];            // ภารกิจด่าน 2 ไม่อยู่ในไฟล์ → ต้องไม่ถูกลบ/แก้
  doc.levels[1].missions = [];
  const { report, statements } = await W.planImport(db, doc, 'i@x.invalid');
  assert.equal(report.ok, true); assert.equal(report.needs_confirm, true);
  assert.ok(report.warnings.some((w) => w.includes('draft')));
  await db.batch(statements);   // (API จะไม่เรียกถ้าไม่ confirm — ที่นี่จำลองหลัง confirm)
  const rows = db.raw.prepare('SELECT title, status FROM lms_missions ORDER BY id').all().map((r) => ({ ...r }));
  assert.equal(rows[0].title, 'ชื่อใหม่ที่นำเข้า'); assert.equal(rows[0].status, 'draft');
  assert.equal(rows[2].status, 'published');   // ภารกิจนอกไฟล์ยังเผยแพร่เหมือนเดิม
  assert.equal(rows.length, 3); void course;
});

test('นำเข้าสลับลำดับภารกิจที่มีอยู่ได้ (ไม่ชน UNIQUE)', async () => {
  const db = newDb();
  const c = seed(db, { levels: [{ free: true, missions: [{ check: five('A') }, { check: five('B') }] }] });
  const doc = JSON.parse(JSON.stringify(await W.exportCourse(db, c.courseId)));
  const [m1, m2] = doc.levels[0].missions; m1.order_index = 2; m2.order_index = 1;
  const { report, statements } = await W.planImport(db, doc, 'i@x.invalid');
  assert.equal(report.ok, true, report.errors.join('|'));
  await db.batch(statements);
  const order = db.raw.prepare('SELECT slug, order_index FROM lms_missions ORDER BY order_index').all().map((r) => r.slug);
  assert.deepEqual(order, [m2.slug, m1.slug]);
});

test('นำเข้า: ไฟล์ผิดรูปแบบถูกปฏิเสธทั้งไฟล์ (ไม่มีคำสั่งเขียน)', async () => {
  const db = newDb(); const c = srcCourse(db);
  const good = JSON.parse(JSON.stringify(await W.exportCourse(db, c.courseId)));
  const clone = () => JSON.parse(JSON.stringify(good));
  const cases = {
    'format ผิด': (d) => { d.format = 'x'; },
    'version ผิด': (d) => { d.version = 2; },
    'course.slug ผิด': (d) => { d.course.slug = 'Bad Slug'; },
    'ไม่มี levels': (d) => { d.levels = []; },
    'slug ภารกิจซ้ำ': (d) => { d.levels[0].missions[1].slug = d.levels[0].missions[0].slug; },
    'ลำดับซ้ำในด่าน': (d) => { d.levels[0].missions[1].order_index = d.levels[0].missions[0].order_index; },
    'ด่านซ้ำ': (d) => { d.levels[1].order_index = d.levels[0].order_index; },
    'โจทย์ผิดรูปแบบ': (d) => { d.levels[0].missions[0].questions[0].options = ['a']; },
    'โจทย์ซ้ำในภารกิจ': (d) => { d.levels[0].missions[0].questions[1].question = d.levels[0].missions[0].questions[0].question; },
    'difficulty ผิด': (d) => { d.levels[0].missions[0].questions[0].difficulty = 'insane'; },
    'โหมดอ่านจบมีโจทย์': (d) => { d.levels[0].missions[1].questions = [{ type: 'value', question: 'x', accept: ['1'] }]; },
    'เหรียญเกินงบ 300': (d) => { d.levels[1].missions[0].coins = 250; },
    'ลิงก์ไม่ใช่ https': (d) => { d.levels[0].missions[0].links = [{ label: 'x', url: 'http://a.example' }]; },
  };
  for (const [name, mutate] of Object.entries(cases)) {
    const d = clone(); mutate(d);
    const r = await W.planImport(db, d, 'i@x.invalid');
    assert.equal(r.report.ok, false, name); assert.equal(r.statements.length, 0, name); assert.ok(r.report.errors.length, name);
  }
  assert.equal((await W.planImport(db, null, 'i')).report.ok, false);
  assert.equal((await W.planImport(db, 'text', 'i')).report.ok, false);
});

test('นำเข้า: ลำดับของไฟล์ชนกับภารกิจเดิมที่ไม่อยู่ในไฟล์ → ปฏิเสธ', async () => {
  const db = newDb();
  const c = seed(db, { levels: [{ free: true, missions: [{ check: five('A') }, { check: five('B') }] }] });
  const doc = JSON.parse(JSON.stringify(await W.exportCourse(db, c.courseId)));
  doc.levels[0].missions = [{ ...doc.levels[0].missions[0], slug: 'brand-new', order_index: 2 }];   // ชน order 2 ของภารกิจเดิมที่ไม่อยู่ในไฟล์
  doc.levels[0].missions[0].questions = [];
  const r = await W.planImport(db, doc, 'i@x.invalid');
  assert.equal(r.report.ok, false); assert.ok(r.report.errors.some((e) => e.includes('ชน')));
});
