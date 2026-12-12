-- LMS ระยะ A (piwd-os/docs/LMS_PLAN.md ข้อ 15) — หลักสูตรแบบ open + ย้ายบทความพื้นฐานและ Tutorial OpenCV เข้า LMS
-- open = เรียนฟรีทุกด่าน ได้ XP อย่างเดียว (ไม่มีเหรียญ) · จุดตรวจแบบ "read" = กดอ่านจบ
-- URL เดิม redirect 301 ผ่าน lms_legacy (หน้า /foundations/* และ /tutorials/<slug> ตรวจก่อน render)
-- คัดลอกเนื้อหาด้วย INSERT … SELECT (ไม่แก้/ลบตารางเดิม — ย้อนกลับได้โดยลบแถวใน lms_legacy)
-- apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0014_lms_open_courses.sql

ALTER TABLE lms_courses ADD COLUMN kind TEXT NOT NULL DEFAULT 'product';   -- product | open
ALTER TABLE lms_missions ADD COLUMN seo_title TEXT;
ALTER TABLE lms_missions ADD COLUMN seo_description TEXT;
ALTER TABLE lms_missions ADD COLUMN faq_json TEXT;
ALTER TABLE lms_missions ADD COLUMN links_json TEXT NOT NULL DEFAULT '[]';  -- [{label, url}] เช่น GitHub / Colab
ALTER TABLE lms_missions ADD COLUMN tags TEXT;

CREATE TABLE lms_legacy (
  path TEXT PRIMARY KEY,                     -- path เดิมลงท้ายด้วย / เช่น /foundations/computer-vision/01-intro/
  target TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

-- ===== วิชาพื้นฐานที่มีบทความ → หลักสูตร open (slug เดียวกับวิชา) =====
INSERT INTO lms_courses (slug, title, board, summary, description_md, products_json, completion_coins, completion_xp, sort_order, status, kind, experiment_coin_rate)
SELECT s.slug, 'พื้นฐาน' || s.name_th, s.name_en, s.description, NULL, '[]', 0, 100, 50 + s.sort_order,
       CASE WHEN EXISTS (SELECT 1 FROM foundation_articles a WHERE a.subject_id = s.id AND a.status = 'published') THEN 'published' ELSE 'draft' END,
       'open', 0
  FROM subjects s
 WHERE EXISTS (SELECT 1 FROM foundation_articles a WHERE a.subject_id = s.id)
   AND NOT EXISTS (SELECT 1 FROM lms_courses c WHERE c.slug = s.slug);

INSERT INTO lms_levels (course_id, order_index, title, summary, is_free)
SELECT c.id, 1, 'บทเรียน', 'อ่านทีละบท กดอ่านจบเพื่อเก็บ XP', 1
  FROM lms_courses c JOIN subjects s ON s.slug = c.slug WHERE c.kind = 'open';

INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status,
                          seo_title, seo_description, faq_json, links_json, tags)
SELECT c.id, l.id, COALESCE(a.order_index, 100 + a.id), a.slug, a.title, a.summary, a.body_md, '[]', '{"type":"read","question":"อ่านบทนี้จบแล้ว"}', 5, 0, NULL,
       CASE WHEN a.status = 'published' THEN 'published' ELSE 'draft' END,
       a.seo_title, a.seo_description, a.faq_json,
       json_array(
         CASE WHEN a.github_url LIKE 'https://%' THEN json_object('label', 'ดูโค้ดบน GitHub', 'url', a.github_url) END,
         CASE WHEN a.colab_url LIKE 'https://%' THEN json_object('label', 'เปิดใน Google Colab', 'url', a.colab_url) END
       ),
       a.tags
  FROM foundation_articles a
  JOIN subjects s ON s.id = a.subject_id
  JOIN lms_courses c ON c.slug = s.slug AND c.kind = 'open'
  JOIN lms_levels l ON l.course_id = c.id AND l.order_index = 1;
-- json_array ใส่ null เมื่อไม่มีลิงก์ — ตัดออก
UPDATE lms_missions SET links_json = COALESCE((SELECT json_group_array(json(value)) FROM json_each(links_json) WHERE type = 'object'), '[]')
 WHERE course_id IN (SELECT id FROM lms_courses WHERE kind = 'open');

-- ===== Tutorial OpenCV (edge-generic) → ด่าน 2 ของหลักสูตร computer-vision =====
INSERT INTO lms_levels (course_id, order_index, title, summary, is_free)
SELECT c.id, 2, 'ฝึกปฏิบัติ OpenCV', 'ลงมือประมวลผลภาพด้วย Python และ OpenCV', 1
  FROM lms_courses c WHERE c.slug = 'computer-vision' AND c.kind = 'open'
   AND EXISTS (SELECT 1 FROM tutorials t WHERE t.device = 'edge-generic');

INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, status,
                          seo_title, seo_description, faq_json, links_json, tags)
SELECT c.id, l.id, ROW_NUMBER() OVER (ORDER BY t.order_index, t.id), t.slug, t.title, t.description, t.body_md, '[]', '{"type":"read","question":"อ่านบทนี้จบแล้ว"}', 5, 0,
       CASE WHEN t.status = 'published' THEN 'published' ELSE 'draft' END,
       t.seo_title, t.seo_description, t.faq_json, '[]', t.tags
  FROM tutorials t
  JOIN lms_courses c ON c.slug = 'computer-vision' AND c.kind = 'open'
  JOIN lms_levels l ON l.course_id = c.id AND l.order_index = 2
 WHERE t.device = 'edge-generic'
   AND NOT EXISTS (SELECT 1 FROM lms_missions m WHERE m.course_id = c.id AND m.slug = t.slug);

-- ===== redirect URL เดิม =====
INSERT OR IGNORE INTO lms_legacy (path, target)
SELECT '/foundations/' || s.slug || '/' || a.slug || '/', '/courses/' || s.slug || '/' || a.slug || '/'
  FROM foundation_articles a JOIN subjects s ON s.id = a.subject_id JOIN lms_courses c ON c.slug = s.slug AND c.kind = 'open';
INSERT OR IGNORE INTO lms_legacy (path, target)
SELECT '/foundations/' || c.slug || '/', '/courses/' || c.slug || '/' FROM lms_courses c WHERE c.kind = 'open';
INSERT OR IGNORE INTO lms_legacy (path, target) VALUES ('/foundations/', '/courses/');
INSERT OR IGNORE INTO lms_legacy (path, target)
SELECT '/tutorials/' || m.slug || '/', '/courses/computer-vision/' || m.slug || '/'
  FROM lms_missions m JOIN lms_levels l ON l.id = m.level_id JOIN lms_courses c ON c.id = m.course_id
 WHERE c.slug = 'computer-vision' AND l.order_index = 2;

-- ===== ความคืบหน้าการอ่านเดิม → ผ่านภารกิจที่ย้ายมา (XP เดิม read:* คงอยู่ จึงไม่ได้ซ้ำ) =====
INSERT OR IGNORE INTO lms_progress (user_sub, mission_id, status, attempts, passed_at, mode)
SELECT r.user_sub, m.id, 'passed', 1, r.read_at, 'live'
  FROM lms_reads r
  JOIN foundation_articles a ON r.kind = 'foundation' AND a.id = r.item_id
  JOIN subjects s ON s.id = a.subject_id
  JOIN lms_courses c ON c.slug = s.slug AND c.kind = 'open'
  JOIN lms_missions m ON m.course_id = c.id AND m.slug = a.slug;
INSERT OR IGNORE INTO lms_progress (user_sub, mission_id, status, attempts, passed_at, mode)
SELECT r.user_sub, m.id, 'passed', 1, r.read_at, 'live'
  FROM lms_reads r
  JOIN tutorials t ON r.kind = 'tutorial' AND t.id = r.item_id AND t.device = 'edge-generic'
  JOIN lms_courses c ON c.slug = 'computer-vision' AND c.kind = 'open'
  JOIN lms_missions m ON m.course_id = c.id AND m.slug = t.slug;
