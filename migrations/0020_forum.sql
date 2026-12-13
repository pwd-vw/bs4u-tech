-- กระดานถาม-ตอบสมาชิก (/forum) — เกม ด่าน เหรียญ XP การสั่งซื้อ · อ่านและโพสต์ได้เฉพาะสมาชิกที่ล็อกอิน
-- เผยแพร่ทันที แอดมินระงับภายหลัง · ถูกรายงานครบ 3 คนซ่อนอัตโนมัติ · ไม่มี XP/เหรียญจากการโพสต์ (กันปั๊ม)
-- ใช้ข้อตกลงการโพสต์ชุดเดียวกับโชว์ผลงาน (lms_ugc_terms) และชื่อที่แสดงจาก lms_profiles
-- apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0020_forum.sql
CREATE TABLE forum_topics (
  id INTEGER PRIMARY KEY,
  user_sub TEXT NOT NULL,
  author_name TEXT NOT NULL,                 -- ชื่อที่แสดง ณ ตอนโพสต์ (ไม่แสดงอีเมล)
  is_team INTEGER NOT NULL DEFAULT 0,        -- โพสต์โดยแอดมิน → ป้าย "ทีมงาน"
  category TEXT NOT NULL,                    -- game | coins | xp | orders | general
  title TEXT NOT NULL,
  body_md TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'published',  -- published | hidden | deleted
  hidden_reason TEXT,
  hidden_by TEXT,                            -- อีเมลแอดมิน หรือ 'auto-report'
  is_pinned INTEGER NOT NULL DEFAULT 0,
  is_locked INTEGER NOT NULL DEFAULT 0,      -- ปิดรับคำตอบ
  solved_reply_id INTEGER,                   -- คำตอบที่เจ้าของกระทู้/ทีมงานเลือก
  reply_count INTEGER NOT NULL DEFAULT 0,    -- เฉพาะคำตอบที่เผยแพร่
  team_replied INTEGER NOT NULL DEFAULT 0,   -- ทีมงานตอบแล้ว (แอดมินกรอง "รอทีมงานตอบ")
  report_count INTEGER NOT NULL DEFAULT 0,
  last_activity_at TEXT NOT NULL DEFAULT (datetime('now')),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE INDEX idx_forum_topics_list ON forum_topics (status, is_pinned, last_activity_at);
CREATE INDEX idx_forum_topics_cat ON forum_topics (category, status, last_activity_at);
CREATE INDEX idx_forum_topics_user ON forum_topics (user_sub, created_at);

CREATE TABLE forum_replies (
  id INTEGER PRIMARY KEY,
  topic_id INTEGER NOT NULL REFERENCES forum_topics(id),
  user_sub TEXT NOT NULL,
  author_name TEXT NOT NULL,
  is_team INTEGER NOT NULL DEFAULT 0,
  body_md TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'published',  -- published | hidden | deleted
  hidden_reason TEXT,
  hidden_by TEXT,
  helpful_count INTEGER NOT NULL DEFAULT 0,
  report_count INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE INDEX idx_forum_replies_topic ON forum_replies (topic_id, status, id);
CREATE INDEX idx_forum_replies_user ON forum_replies (user_sub, created_at);

-- "มีประโยชน์" คนละครั้งต่อคำตอบ
CREATE TABLE forum_helpful (
  reply_id INTEGER NOT NULL REFERENCES forum_replies(id),
  user_sub TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (reply_id, user_sub)
);

-- รายงานกระทู้/คำตอบ คนละครั้ง
CREATE TABLE forum_reports (
  target TEXT NOT NULL,                      -- topic | reply
  target_id INTEGER NOT NULL,
  user_sub TEXT NOT NULL,
  reason TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (target, target_id, user_sub)
);

-- เปิดกระทู้ล่าสุดเมื่อไร — ใช้แสดง "มีคำตอบใหม่" ในกระทู้ที่ตั้งหรือเคยตอบ
CREATE TABLE forum_reads (
  topic_id INTEGER NOT NULL,
  user_sub TEXT NOT NULL,
  seen_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (topic_id, user_sub)
);
