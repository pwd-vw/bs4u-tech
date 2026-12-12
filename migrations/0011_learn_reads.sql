-- LMS ข้อ 3 (แนวทางผสม) ขั้นที่ 1 — บทความพื้นฐาน / Tutorial / บล็อก ใช้การติดตามความคืบหน้าแบบเดียวกับหลักสูตร
-- "อ่านจบแล้ว" ได้ XP (ไม่ให้เหรียญ) บันทึกรางวัลใน lms_rewards source_ref read:<kind>:<id> (coins = 0 ไม่ส่งเข้ากระเป๋า)
-- apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0011_learn_reads.sql
CREATE TABLE lms_reads (
  user_sub TEXT NOT NULL,
  kind TEXT NOT NULL,                        -- foundation | tutorial | blog
  item_id INTEGER NOT NULL,
  read_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (user_sub, kind, item_id)
);
