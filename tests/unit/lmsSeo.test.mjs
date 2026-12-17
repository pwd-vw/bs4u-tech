// ทดสอบ src/lib/lmsSeo.ts (ขั้น E) — รายการข้อความ, JSON-LD, ปุ่มข้ามหัวข้อ, โครงภารกิจมาตรฐาน + การส่งต่อฟิลด์ใหม่ผ่านส่งออก/นำเข้า
import test from 'node:test';
import assert from 'node:assert/strict';
import { loadModule, newDb, seed } from './harness.mjs';

globalThis.__TEST_ENV = {};
const S = await loadModule('src/lib/lmsSeo.ts');
const W = await loadModule('src/lib/lmsContent.ts');

test('parseTextList: บรรทัดละข้อ ตัดสัญลักษณ์หัวข้อ/ช่องว่าง · ผิดกติกา = null', () => {
  assert.deepEqual(S.parseTextList('- ก\n• ข\n\n  ค  \n'), ['ก', 'ข', 'ค']);
  assert.deepEqual(S.parseTextList(['a', ' b ']), ['a', 'b']);
  assert.deepEqual(S.parseTextList(''), []);
  assert.deepEqual(S.parseTextList(undefined), []);
  assert.equal(S.parseTextList(Array.from({ length: 13 }, (_, i) => `x${i}`)), null);
  assert.equal(S.parseTextList('x'.repeat(201)), null);
  assert.equal(S.parseTextList([1, 2]), null);
  assert.equal(S.parseTextList(42), null);
});

test('textList: อ่าน JSON ที่เสีย/ผิดชนิดได้อย่างปลอดภัย', () => {
  assert.deepEqual(S.textList('["a"," ","b"]'), ['a', 'b']);
  assert.deepEqual(S.textList('{"a":1}'), []);
  assert.deepEqual(S.textList('not json'), []);
  assert.deepEqual(S.textList(null), []);
  assert.deepEqual(S.textList('[1,"x"]'), ['x']);
});

test('normDifficulty', () => {
  assert.deepEqual(['easy', 'medium', 'hard', 'x', '', null].map(S.normDifficulty), ['easy', 'medium', 'hard', null, null, null]);
});

test('JSON-LD: Course / LearningResource / BreadcrumbList ถูกรูปแบบและไม่มีฟิลด์ว่างหลุด', () => {
  const c = S.courseJsonLd({ origin: 'https://www.bs4u-tech.com', slug: 'pico', title: 'Pico', description: 'd', objectives: ['o'], prerequisites: [], board: 'Pico 2' });
  assert.equal(c['@type'], 'Course'); assert.equal(c.url, 'https://www.bs4u-tech.com/courses/pico/'); assert.equal(c.isAccessibleForFree, true);
  assert.deepEqual(c.teaches, ['o']); assert.ok(!('coursePrerequisites' in c));
  const m = S.missionJsonLd({ origin: 'https://www.bs4u-tech.com', courseSlug: 'pico', courseTitle: 'Pico', slug: 'm1', title: 'M', description: 'd', minutes: 15, difficulty: 'hard', software: [] });
  assert.equal(m['@type'], 'LearningResource'); assert.equal(m.timeRequired, 'PT15M'); assert.equal(m.educationalLevel, 'ยาก');
  assert.equal(m.isPartOf.url, 'https://www.bs4u-tech.com/courses/pico/'); assert.ok(!('teaches' in m));
  const m2 = S.missionJsonLd({ origin: 'https://x', courseSlug: 'a', courseTitle: 'A', slug: 'b', title: 'B', description: 'd', minutes: null, difficulty: null, software: [] });
  assert.ok(!('timeRequired' in m2) && !('educationalLevel' in m2));
  const b = S.breadcrumbJsonLd([{ name: 'a', url: 'u1' }, { name: 'b', url: 'u2' }]);
  assert.deepEqual(b.itemListElement.map((x) => x.position), [1, 2]);
  JSON.stringify([c, m, b]);   // serialise ได้
});

test('jumpLinks: เฉพาะ H2 ที่มี id และจำกัดจำนวน', () => {
  const hs = [{ id: 'a', text: 'A', depth: 2 }, { id: 'b', text: 'B', depth: 3 }, { id: '', text: 'C', depth: 2 }, ...Array.from({ length: 10 }, (_, i) => ({ id: `h${i}`, text: `H${i}`, depth: 2 }))];
  const j = S.jumpLinks(hs);
  assert.equal(j.length, 8); assert.ok(j.every((h) => h.depth === 2 && h.id));
});

test('โครงภารกิจมาตรฐาน: เทมเพลตมีครบ 5 หัวข้อ และ missingSections ตรวจถูก', () => {
  assert.deepEqual(S.missingSections(S.MISSION_TEMPLATE_MD), []);
  assert.deepEqual(S.missingSections('## ลองเล่น\n\n## โค้ด'), ['LEARN', 'PREPARE', 'BUILD', 'TEST', 'CHALLENGE']);
  assert.deepEqual(S.missingSections('## learn เรียนรู้\n## BUILD ลงมือ'), ['PREPARE', 'TEST', 'CHALLENGE']);
});

test('ส่งออก→นำเข้า: ฟิลด์ขั้น E (เป้าหมาย/ความรู้พื้นฐาน/SEO/ความยาก/เกณฑ์ด่าน/ซอฟต์แวร์) ไม่หาย', async () => {
  const a = newDb();
  const c = seed(a, { levels: [{ free: true, missions: [{}] }] });
  a.raw.exec(`UPDATE lms_courses SET seo_title='ST', seo_description='SD', objectives_json='["O1","O2"]', prerequisites_json='["P1"]';
    UPDATE lms_levels SET difficulty='hard', objectives_json='["L1"]', completion_criteria='CC';
    UPDATE lms_missions SET difficulty='easy', software_json='["Thonny"]'`);
  const doc = JSON.parse(JSON.stringify(await W.exportCourse(a, c.courseId)));
  assert.deepEqual(doc.course.objectives, ['O1', 'O2']); assert.deepEqual(doc.course.prerequisites, ['P1']); assert.equal(doc.course.seo_title, 'ST');
  assert.equal(doc.levels[0].difficulty, 'hard'); assert.equal(doc.levels[0].completion_criteria, 'CC');
  assert.deepEqual(doc.levels[0].missions[0].software, ['Thonny']); assert.equal(doc.levels[0].missions[0].difficulty, 'easy');
  const b = newDb();
  const { report, statements } = await W.planImport(b, doc, 'i@x.invalid');
  assert.equal(report.ok, true, report.errors.join('|'));
  await b.batch(statements);
  const course = b.raw.prepare('SELECT seo_title, seo_description, objectives_json, prerequisites_json FROM lms_courses').get();
  assert.deepEqual({ ...course }, { seo_title: 'ST', seo_description: 'SD', objectives_json: '["O1","O2"]', prerequisites_json: '["P1"]' });
  const lv = b.raw.prepare('SELECT difficulty, objectives_json, completion_criteria FROM lms_levels').get();
  assert.deepEqual({ ...lv }, { difficulty: 'hard', objectives_json: '["L1"]', completion_criteria: 'CC' });
  const m = b.raw.prepare('SELECT difficulty, software_json FROM lms_missions').get();
  assert.deepEqual({ ...m }, { difficulty: 'easy', software_json: '["Thonny"]' });
  // ค่าไม่ถูกต้องถูกปฏิเสธทั้งไฟล์
  for (const mutate of [(d) => { d.levels[0].difficulty = 'insane'; }, (d) => { d.levels[0].missions[0].difficulty = 'x'; }, (d) => { d.levels[0].objectives = Array.from({ length: 13 }, (_, i) => `x${i}`); }, (d) => { d.levels[0].missions[0].software = Array.from({ length: 13 }, (_, i) => `s${i}`); }]) {
    const d = JSON.parse(JSON.stringify(doc)); mutate(d);
    const r = await W.planImport(newDb(), d, 'i'); assert.equal(r.report.ok, false); assert.equal(r.statements.length, 0);
  }
});
