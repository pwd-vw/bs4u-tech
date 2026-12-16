-- คลังคำถามเช็กพอยต์แบบสุ่ม: จำโจทย์ที่ผู้เรียนแต่ละคนได้รับ (ตรวจเฉลยฝั่งเซิร์ฟเวอร์ตามโจทย์ที่จับได้)
-- perm = ลำดับตัวเลือกที่แสดง (ดัชนีของตัวเลือกเดิม) · seen = id โจทย์ที่เคยได้ เพื่อให้ข้อใหม่ไม่ซ้ำจนกว่าจะครบคลัง
CREATE TABLE IF NOT EXISTS lms_check_draws (
  user_sub   TEXT NOT NULL,
  mission_id INTEGER NOT NULL,
  q_id       TEXT NOT NULL,
  perm       TEXT,
  seen       TEXT NOT NULL DEFAULT '[]',
  drawn_at   TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (user_sub, mission_id)
);
