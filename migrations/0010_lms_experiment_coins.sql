-- LMS — ขั้นทดลอง (experiment) + งบเหรียญไม่เกิน 300 ต่อหลักสูตรแบบ exponential (piwd-os/docs/LMS_PLAN.md ข้อ 12)
-- apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0010_lms_experiment_coins.sql

-- สถานะหลักสูตรเพิ่ม 'experiment' (lms_courses.status เป็น TEXT ไม่มี CHECK — ไม่ต้องสร้างตารางใหม่)
-- อัตราเหรียญช่วงทดลอง 0–1 (0.2 = ได้ 20% ของเหรียญจริง) บันทึกเป็น exp-mission:/exp-course:
ALTER TABLE lms_courses ADD COLUMN experiment_coin_rate REAL NOT NULL DEFAULT 0.2;

-- ความคืบหน้าบันทึกโหมดที่ทำ: live = หลักสูตรเผยแพร่แล้ว · experiment = ช่วงทดลอง/แอดมินดูตัวอย่าง
ALTER TABLE lms_progress ADD COLUMN mode TEXT NOT NULL DEFAULT 'live';

-- อีเมลผู้ทดสอบของหลักสูตร experiment (เห็นหลักสูตรและเรียนได้ทุกด่านโดยไม่ต้องซื้อ)
CREATE TABLE lms_testers (
  course_id INTEGER NOT NULL REFERENCES lms_courses(id) ON DELETE CASCADE,
  email TEXT NOT NULL,                       -- ตัวพิมพ์เล็กเสมอ
  note TEXT,
  created_by TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (course_id, email)
);

-- ความคืบหน้าช่วงทดลองที่ปิดแล้ว (ย้ายมาตอนเปลี่ยนหลักสูตรเป็น published) — ใช้ดูสถิติย้อนหลัง
CREATE TABLE lms_progress_archive (
  id INTEGER PRIMARY KEY,
  user_sub TEXT NOT NULL,
  mission_id INTEGER NOT NULL,
  mode TEXT NOT NULL,
  status TEXT NOT NULL,
  attempts INTEGER NOT NULL,
  first_attempt_at TEXT,
  passed_at TEXT,
  archived_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE INDEX idx_lms_progress_archive_mission ON lms_progress_archive (mission_id);

-- ===== งบเหรียญ 300 ต่อหลักสูตร (สูตร planCoins ใน src/lib/courses.ts) =====
-- โบนัสจบ 45 (15%) · ด่าน 1:2:4:8 = 17 / 34 / 68 / 136 · ภารกิจสุดท้ายของด่าน (บอส) ได้ 2 เท่า
UPDATE lms_missions SET coins = CASE id
  WHEN 1 THEN 3 WHEN 2 THEN 3 WHEN 3 THEN 3 WHEN 4 THEN 3 WHEN 5 THEN 5
  WHEN 6 THEN 5 WHEN 7 THEN 6 WHEN 8 THEN 6 WHEN 9 THEN 6 WHEN 10 THEN 11
  WHEN 11 THEN 11 WHEN 12 THEN 11 WHEN 13 THEN 11 WHEN 14 THEN 12 WHEN 15 THEN 23
  WHEN 16 THEN 27 WHEN 17 THEN 27 WHEN 18 THEN 27 WHEN 19 THEN 55
  ELSE coins END
WHERE course_id = 1;
-- หลักสูตรอื่นยังไม่มีภารกิจ — ตั้งโบนัสจบตามงบใหม่ไว้ก่อน (แอดมินกด "คำนวณเหรียญอัตโนมัติ" เมื่อมีเนื้อหา)
UPDATE lms_courses SET completion_coins = 45, updated_at = datetime('now');
