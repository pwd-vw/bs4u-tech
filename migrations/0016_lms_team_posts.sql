-- LMS ระยะ C — บล็อกและ Stories → โพสต์ "จากทีมงาน" ใน /showcase (เจ้าของเลือก 12 ธ.ค. 2569)
-- ต้องสร้าง lms_posts ใหม่ เพราะโพสต์ทีมงานไม่ต้องผูกหลักสูตร (course_id เป็น NULL ได้) — SQLite แก้ NOT NULL ด้วย ALTER ไม่ได้
-- ตารางเดิม blog_posts / stories ไม่ถูกแก้หรือลบ (ย้อนกลับได้โดยลบแถว lms_legacy ของ /blog/* และ /stories/)
-- apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0016_lms_team_posts.sql

CREATE TABLE lms_posts_new (
  id INTEGER PRIMARY KEY,
  user_sub TEXT NOT NULL,                    -- 'team' = โพสต์ทีมงาน
  author_name TEXT NOT NULL,
  course_id INTEGER REFERENCES lms_courses(id),
  mission_id INTEGER REFERENCES lms_missions(id),
  kind TEXT NOT NULL DEFAULT 'showcase',     -- showcase | question | tip | story (เรื่องจากหน้างาน — ทีมงาน)
  title TEXT NOT NULL,
  body_md TEXT NOT NULL DEFAULT '',
  images_json TEXT NOT NULL DEFAULT '[]',
  status TEXT NOT NULL DEFAULT 'published',  -- draft (ทีมงาน/AI รอเผยแพร่) | published | hidden | deleted
  hidden_reason TEXT,
  hidden_by TEXT,
  like_count INTEGER NOT NULL DEFAULT 0,
  report_count INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  is_team INTEGER NOT NULL DEFAULT 0,        -- 1 = โพสต์ทีมงาน: Markdown เต็ม (รูปในเนื้อหาได้) + SEO/FAQ
  slug TEXT UNIQUE,                          -- โพสต์ทีมงาน (กันส่งซ้ำจาก AI)
  hook TEXT,
  seo_title TEXT,
  seo_description TEXT,
  faq_json TEXT,
  tags TEXT,
  legacy_ref TEXT UNIQUE,                    -- blog:<id> / story:<id>
  published_at TEXT
);
INSERT INTO lms_posts_new (id, user_sub, author_name, course_id, mission_id, kind, title, body_md, images_json, status, hidden_reason, hidden_by, like_count, report_count, created_at, updated_at)
SELECT id, user_sub, author_name, course_id, mission_id, kind, title, body_md, images_json, status, hidden_reason, hidden_by, like_count, report_count, created_at, updated_at FROM lms_posts;
-- ตารางลูก (ถูกใจ/รายงาน) อ้างอิง lms_posts — พักข้อมูลไว้ก่อนลบตารางแม่ แล้วใส่กลับ (กัน FK violation ตอน DROP)
CREATE TABLE lms_post_likes_bak AS SELECT * FROM lms_post_likes;
CREATE TABLE lms_post_reports_bak AS SELECT * FROM lms_post_reports;
DELETE FROM lms_post_likes;
DELETE FROM lms_post_reports;
DROP TABLE lms_posts;
ALTER TABLE lms_posts_new RENAME TO lms_posts;
INSERT INTO lms_post_likes (post_id, user_sub, created_at) SELECT post_id, user_sub, created_at FROM lms_post_likes_bak;
INSERT INTO lms_post_reports (post_id, user_sub, reason, created_at) SELECT post_id, user_sub, reason, created_at FROM lms_post_reports_bak;
DROP TABLE lms_post_likes_bak;
DROP TABLE lms_post_reports_bak;
CREATE INDEX idx_lms_posts_course ON lms_posts (course_id, status, created_at);
CREATE INDEX idx_lms_posts_mission ON lms_posts (mission_id, status, created_at);
CREATE INDEX idx_lms_posts_user ON lms_posts (user_sub, created_at);
CREATE INDEX idx_lms_posts_team ON lms_posts (is_team, status, created_at);

-- ===== บล็อก → โพสต์ทีมงาน (ผูกภารกิจเมื่อบล็อกอ้างอิงบทความพื้นฐานที่ย้ายเข้า LMS แล้ว) =====
INSERT INTO lms_posts (user_sub, author_name, course_id, mission_id, kind, title, body_md, images_json, status, is_team, slug, hook,
                       seo_title, seo_description, faq_json, tags, legacy_ref, published_at, created_at)
SELECT 'team', 'ทีม PWD Vision Works', m.course_id, m.id, 'story', b.title, b.body_md, '[]',
       CASE WHEN b.status = 'published' THEN 'published' ELSE 'draft' END, 1,
       replace(b.slug, char(8203), ''), b.hook, b.seo_title, b.seo_description, b.faq_json, b.tags, 'blog:' || b.id,
       b.published_at, COALESCE(b.published_at, datetime('now'))
  FROM blog_posts b
  LEFT JOIN foundation_articles a ON a.id = b.related_foundation_id
  LEFT JOIN subjects s ON s.id = a.subject_id
  LEFT JOIN lms_courses c ON c.slug = s.slug AND c.kind = 'open'
  LEFT JOIN lms_missions m ON m.course_id = c.id AND m.slug = a.slug
 WHERE NOT EXISTS (SELECT 1 FROM lms_posts p WHERE p.legacy_ref = 'blog:' || b.id);

-- ===== Stories → โพสต์ทีมงาน (สรุป + ตัวเลข + ลิงก์ต้นทาง) =====
INSERT INTO lms_posts (user_sub, author_name, kind, title, body_md, status, is_team, slug, hook, legacy_ref, published_at, created_at)
SELECT 'team', 'ทีม PWD Vision Works', 'story', s.title,
       s.summary || char(10) || char(10) ||
       COALESCE((SELECT group_concat('- **' || j.key || ':** ' || j.value, char(10)) FROM json_each(CASE WHEN json_valid(s.metrics_json) THEN s.metrics_json ELSE '{}' END) j) || char(10) || char(10), '') ||
       CASE WHEN s.source_url LIKE 'https://%' THEN '[อ่านรายละเอียดต้นทาง](' || s.source_url || ')' ELSE '' END,
       CASE WHEN s.status = 'published' THEN 'published' ELSE 'draft' END, 1,
       'story-' || s.id, s.summary, 'story:' || s.id, s.submitted_at, COALESCE(s.submitted_at, datetime('now'))
  FROM stories s
 WHERE s.status IN ('published', 'pending')
   AND NOT EXISTS (SELECT 1 FROM lms_posts p WHERE p.legacy_ref = 'story:' || s.id);

-- ===== redirect URL เดิม =====
INSERT OR IGNORE INTO lms_legacy (path, target)
SELECT '/blog/' || b.slug || '/', '/showcase/' || p.id || '/' FROM blog_posts b JOIN lms_posts p ON p.legacy_ref = 'blog:' || b.id;
INSERT OR IGNORE INTO lms_legacy (path, target)
SELECT '/blog/' || replace(b.slug, char(8203), '') || '/', '/showcase/' || p.id || '/' FROM blog_posts b JOIN lms_posts p ON p.legacy_ref = 'blog:' || b.id WHERE instr(b.slug, char(8203)) > 0;
INSERT OR IGNORE INTO lms_legacy (path, target) VALUES ('/blog/', '/showcase/?from=team'), ('/stories/', '/showcase/?from=team');
