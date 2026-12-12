-- LMS ระยะ D — โปรไฟล์ผู้เรียนสาธารณะ + ผลงานเด่น (XP อย่างเดียว)
-- apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0017_lms_profiles.sql
CREATE TABLE lms_profiles (
  user_sub TEXT PRIMARY KEY,
  handle TEXT UNIQUE NOT NULL,               -- 16 hex จาก SHA-256 ของ sub (ไม่เปิดเผย id บัญชี/อีเมล) — ใช้ใน /learners/<handle>/
  display_name TEXT NOT NULL,
  bio TEXT,
  is_public INTEGER NOT NULL DEFAULT 1,      -- 0 = ซ่อนโปรไฟล์และไม่ขึ้นอันดับ (โพสต์ยังแสดงโดยไม่มีลิงก์โปรไฟล์)
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

ALTER TABLE lms_posts ADD COLUMN is_featured INTEGER NOT NULL DEFAULT 0;   -- ผลงานเด่น (แอดมินเลือก)
ALTER TABLE lms_posts ADD COLUMN featured_at TEXT;
CREATE INDEX idx_lms_posts_featured ON lms_posts (is_featured, status, featured_at);
