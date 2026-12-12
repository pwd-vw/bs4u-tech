-- LMS ระยะ 2 — แอดมินให้สิทธิ์เรียนรายอีเมล (ลูกค้าที่ซื้อหน้าร้าน/Shopee/TikTok หรือซื้อด้วยอีเมลอื่น)
-- สิทธิ์ปกติตรวจอัตโนมัติจากประวัติการซื้อใน piwd-os (src/lib/piwd.ts) — ตารางนี้ใช้เสริมเท่านั้น
CREATE TABLE lms_grants (
  course_id INTEGER NOT NULL REFERENCES lms_courses(id),
  email TEXT NOT NULL,                       -- ตัวพิมพ์เล็กเสมอ
  note TEXT,
  created_by TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (course_id, email)
);
CREATE INDEX idx_lms_rewards_user_unsynced ON lms_rewards (user_sub, synced_at);
