-- LMS ขั้น E — ข้อมูลหน้าผู้เรียน/SEO ที่สเปกต้องการ (additive ทั้งหมด ค่าว่างได้ — หน้าที่ไม่มีข้อมูลจะไม่แสดงส่วนนั้น)
-- แล็บ: seo_title/seo_description · เป้าหมายการเรียนรู้ · ความรู้พื้นฐานที่ควรมี
-- ด่าน: ระดับความยาก · เป้าหมาย · เกณฑ์ผ่านด่าน   ภารกิจ: ระดับความยาก · ซอฟต์แวร์ที่ใช้
-- apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0031_lms_learner_meta.sql  (สำรอง D1 ก่อนเสมอ)

ALTER TABLE lms_courses ADD COLUMN seo_title TEXT;
ALTER TABLE lms_courses ADD COLUMN seo_description TEXT;
ALTER TABLE lms_courses ADD COLUMN objectives_json TEXT;        -- ["...", ...] ข้อความล้วน
ALTER TABLE lms_courses ADD COLUMN prerequisites_json TEXT;     -- ["...", ...]

ALTER TABLE lms_levels ADD COLUMN difficulty TEXT CHECK (difficulty IS NULL OR difficulty IN ('easy', 'medium', 'hard'));
ALTER TABLE lms_levels ADD COLUMN objectives_json TEXT;
ALTER TABLE lms_levels ADD COLUMN completion_criteria TEXT;

ALTER TABLE lms_missions ADD COLUMN difficulty TEXT CHECK (difficulty IS NULL OR difficulty IN ('easy', 'medium', 'hard'));
ALTER TABLE lms_missions ADD COLUMN software_json TEXT;         -- ["Thonny", "MicroPython", ...]
