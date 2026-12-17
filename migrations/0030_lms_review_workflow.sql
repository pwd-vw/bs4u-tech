-- LMS ขั้น D — workflow ตรวจและอนุมัติเนื้อหาภารกิจ: draft → in_review → approved → published (+ ย้อนกลับเป็น draft)
-- additive: lms_missions.status ยังเป็น TEXT (ไม่มี CHECK) หน้าสาธารณะดูเฉพาะ status = 'published' จึงไม่กระทบ
-- ภารกิจที่เผยแพร่อยู่เดิมยังเป็น published (ไม่ต้องผ่าน review ย้อนหลัง)
-- apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0030_lms_review_workflow.sql  (สำรอง D1 ก่อนเสมอ)

ALTER TABLE lms_missions ADD COLUMN updated_by TEXT;       -- อีเมลผู้แก้ล่าสุด
ALTER TABLE lms_missions ADD COLUMN reviewed_by TEXT;      -- ผู้ส่งตรวจ / ผู้ปฏิเสธล่าสุด
ALTER TABLE lms_missions ADD COLUMN reviewed_at TEXT;
ALTER TABLE lms_missions ADD COLUMN approved_by TEXT;      -- ผู้อนุมัติ (ล้างเมื่อกลับเป็น draft)
ALTER TABLE lms_missions ADD COLUMN approved_at TEXT;
ALTER TABLE lms_missions ADD COLUMN review_note TEXT;      -- เหตุผลที่ปฏิเสธ / หมายเหตุอนุมัติ

-- บันทึกการเปลี่ยนสถานะและการนำเข้า (ตรวจสอบย้อนหลังได้) — ไม่ผูก FK เพื่อให้ประวัติอยู่ต่อแม้ลบภารกิจ
CREATE TABLE lms_content_log (
  id INTEGER PRIMARY KEY,
  mission_id INTEGER,
  mission_slug TEXT,
  action TEXT NOT NULL,                      -- status | import | demote
  from_status TEXT,
  to_status TEXT,
  actor TEXT NOT NULL,
  note TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE INDEX idx_lms_content_log_mission ON lms_content_log (mission_id, id);
