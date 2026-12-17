-- LMS ขั้น B+C — คลังคำถามเช็กพอยต์เป็นตารางแยก (เดิมเป็น JSON ใน lms_missions.check_json)
-- additive ทั้งหมด: ไม่ลบ/ไม่แก้ check_json เดิม (โค้ดรุ่นก่อนหน้ายังอ่านได้ถ้าต้องย้อนกลับ)
-- ระบบยังไม่มีผู้เล่นจริง (เจ้าของยืนยัน 17 ธ.ค. 2569) จึงไม่ทำระบบสำรองอ่านจาก JSON และล้างโจทย์ที่จับค้างไว้ใน lms_check_draws
-- apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0029_lms_check_questions.sql  (สำรอง D1 ก่อนเสมอ)

CREATE TABLE lms_check_questions (
  id TEXT PRIMARY KEY,                       -- id คงที่ (ไม่ผูกกับข้อความโจทย์) แก้ข้อความได้โดยประวัติการจับโจทย์ไม่หลุด
  mission_id INTEGER NOT NULL REFERENCES lms_missions(id) ON DELETE CASCADE,
  position INTEGER NOT NULL DEFAULT 0,
  type TEXT NOT NULL CHECK (type IN ('choice', 'value', 'range')),
  question TEXT NOT NULL CHECK (length(trim(question)) > 0),
  spec_json TEXT NOT NULL,                   -- เฉลย: choice {options, answer} · value {accept, placeholder?} · range {min, max, unit?, placeholder?} — ห้ามส่งไปหน้าเว็บ
  explanation TEXT,                          -- คำอธิบายเฉลย (ยังไม่แสดงผู้เรียน — กันเฉลยรั่วผ่านการเดา)
  difficulty TEXT NOT NULL DEFAULT 'medium' CHECK (difficulty IN ('easy', 'medium', 'hard')),
  learning_objective TEXT,
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE (mission_id, question)
);
CREATE INDEX idx_lms_check_questions_mission ON lms_check_questions (mission_id, is_active, position);

-- questions = ใช้คลังคำถาม · read = จุดตรวจ "อ่านจบ" (หลักสูตร open) ใช้ข้อความจาก check_json
ALTER TABLE lms_missions ADD COLUMN check_mode TEXT NOT NULL DEFAULT 'questions' CHECK (check_mode IN ('questions', 'read'));
UPDATE lms_missions SET check_mode = 'read' WHERE json_valid(check_json) AND json_extract(check_json, '$.type') = 'read';

-- ย้ายคลังคำถามแบบ pool
INSERT OR IGNORE INTO lms_check_questions (id, mission_id, position, type, question, spec_json)
SELECT 'q' || m.id || '-' || je.key, m.id, je.key, json_extract(je.value, '$.type'), trim(json_extract(je.value, '$.question')),
  CASE json_extract(je.value, '$.type')
    WHEN 'choice' THEN json_object('options', json(json_extract(je.value, '$.options')), 'answer', json_extract(je.value, '$.answer'))
    WHEN 'value'  THEN json_object('accept', json(json_extract(je.value, '$.accept')), 'placeholder', json_extract(je.value, '$.placeholder'))
    ELSE json_object('min', json_extract(je.value, '$.min'), 'max', json_extract(je.value, '$.max'), 'unit', json_extract(je.value, '$.unit'), 'placeholder', json_extract(je.value, '$.placeholder'))
  END
FROM lms_missions m, json_each(m.check_json, '$.questions') je
WHERE json_valid(m.check_json) AND json_extract(m.check_json, '$.type') = 'pool'
  AND json_extract(je.value, '$.type') IN ('choice', 'value', 'range') AND length(trim(COALESCE(json_extract(je.value, '$.question'), ''))) > 0;

-- ย้ายเช็กพอยต์แบบข้อเดียว (choice / value / range) เป็นคลัง 1 ข้อ — ต้องเพิ่มเป็น ≥5 ข้อก่อนเผยแพร่ภารกิจใหม่
INSERT OR IGNORE INTO lms_check_questions (id, mission_id, position, type, question, spec_json)
SELECT 'q' || m.id || '-0', m.id, 0, json_extract(m.check_json, '$.type'), trim(json_extract(m.check_json, '$.question')),
  CASE json_extract(m.check_json, '$.type')
    WHEN 'choice' THEN json_object('options', json(json_extract(m.check_json, '$.options')), 'answer', json_extract(m.check_json, '$.answer'))
    WHEN 'value'  THEN json_object('accept', json(json_extract(m.check_json, '$.accept')), 'placeholder', json_extract(m.check_json, '$.placeholder'))
    ELSE json_object('min', json_extract(m.check_json, '$.min'), 'max', json_extract(m.check_json, '$.max'), 'unit', json_extract(m.check_json, '$.unit'), 'placeholder', json_extract(m.check_json, '$.placeholder'))
  END
FROM lms_missions m
WHERE json_valid(m.check_json) AND json_extract(m.check_json, '$.type') IN ('choice', 'value', 'range')
  AND length(trim(COALESCE(json_extract(m.check_json, '$.question'), ''))) > 0;

-- id โจทย์เปลี่ยนรูปแบบ — ล้างโจทย์ที่จับค้างไว้ (ผู้เรียนจะได้รับข้อใหม่ตอนเปิดภารกิจ)
DELETE FROM lms_check_draws;
