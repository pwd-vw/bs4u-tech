-- LMS ระยะ B — ผลงานผู้เรียน (UGC) · เผยแพร่ทันที แอดมินระงับภายหลัง · XP อย่างเดียว (เจ้าของสั่ง 12 ธ.ค. 2569)
-- apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0015_lms_posts.sql
CREATE TABLE lms_posts (
  id INTEGER PRIMARY KEY,
  user_sub TEXT NOT NULL,
  author_name TEXT NOT NULL,                 -- ชื่อที่แสดง ณ ตอนโพสต์ (ไม่แสดงอีเมล)
  course_id INTEGER NOT NULL REFERENCES lms_courses(id),
  mission_id INTEGER REFERENCES lms_missions(id),
  kind TEXT NOT NULL DEFAULT 'showcase',     -- showcase | question | tip
  title TEXT NOT NULL,
  body_md TEXT NOT NULL DEFAULT '',
  images_json TEXT NOT NULL DEFAULT '[]',    -- [url] เฉพาะรูปที่ผู้โพสต์อัปโหลดเอง (asset.bs4u-tech.com/ugc/…)
  status TEXT NOT NULL DEFAULT 'published',  -- published | hidden | deleted
  hidden_reason TEXT,
  hidden_by TEXT,                            -- อีเมลแอดมิน หรือ 'auto-report'
  like_count INTEGER NOT NULL DEFAULT 0,
  report_count INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE INDEX idx_lms_posts_course ON lms_posts (course_id, status, created_at);
CREATE INDEX idx_lms_posts_mission ON lms_posts (mission_id, status, created_at);
CREATE INDEX idx_lms_posts_user ON lms_posts (user_sub, created_at);

CREATE TABLE lms_post_likes (
  post_id INTEGER NOT NULL REFERENCES lms_posts(id),
  user_sub TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (post_id, user_sub)
);

CREATE TABLE lms_post_reports (
  post_id INTEGER NOT NULL REFERENCES lms_posts(id),
  user_sub TEXT NOT NULL,
  reason TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (post_id, user_sub)
);

-- ยอมรับข้อตกลงการโพสต์ (ลิขสิทธิ์รูป, ไม่เปิดเผยข้อมูลส่วนบุคคลผู้อื่น — PDPA) ครั้งแรกครั้งเดียว
CREATE TABLE lms_ugc_terms (
  user_sub TEXT PRIMARY KEY,
  accepted_at TEXT NOT NULL DEFAULT (datetime('now'))
);

-- นับการอัปโหลดรูป (จำกัด 20 รูป/ชั่วโมง/คน กันใช้ที่เก็บไฟล์เกินจำเป็น)
CREATE TABLE lms_ugc_uploads (
  id INTEGER PRIMARY KEY,
  user_sub TEXT NOT NULL,
  url TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE INDEX idx_lms_ugc_uploads_user ON lms_ugc_uploads (user_sub, created_at);
