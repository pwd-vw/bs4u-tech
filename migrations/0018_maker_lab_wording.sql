-- ธีม "แล็บเมกเกอร์" (เจ้าของสั่ง 12 ธ.ค. 2569) — เปลี่ยนคำในเนื้อหาภารกิจ: หลักสูตร → แล็บ · จบหลักสูตร → พิชิตแล็บ · เรียนหลักสูตร → เล่นแล็บ
-- URL และ slug ไม่เปลี่ยน · apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0018_maker_lab_wording.sql
UPDATE lms_missions
   SET body_md = replace(replace(replace(body_md, 'จบหลักสูตร', 'พิชิตแล็บ'), 'เรียนหลักสูตร', 'เล่นแล็บ'), 'หลักสูตร', 'แล็บ'),
       summary = replace(replace(summary, 'จบหลักสูตร', 'พิชิตแล็บ'), 'หลักสูตร', 'แล็บ'),
       updated_at = datetime('now')
 WHERE body_md LIKE '%หลักสูตร%' OR summary LIKE '%หลักสูตร%';
UPDATE lms_courses
   SET summary = replace(summary, 'หลักสูตร', 'แล็บ'), description_md = replace(description_md, 'หลักสูตร', 'แล็บ'), updated_at = datetime('now')
 WHERE summary LIKE '%หลักสูตร%' OR description_md LIKE '%หลักสูตร%';
