-- LMS — จัดโครงแล็บ NUCLEO-F103RB ใหม่ (เจ้าของเลือกแนวทาง B, 17 ธ.ค. 2569)
--   nucleo-f103rb          = แล็บพื้นฐาน 6 ด่าน (ตามไฟล์ NUCLEO-F103RB-LAB.md) — เนื้อหานำเข้าแยกด้วย content/nucleo-f103rb/lab-stage1-2.json
--   nucleo-f103rb-advanced = แล็บขั้นสูง FreeRTOS + CAN (ย้ายร่างด่าน 3–4 เดิมมาเก็บ สถานะ draft ซ่อนจากสาธารณะ)
-- ปลอดภัยเพราะตรวจแล้วว่าแล็บเดิมไม่มีความคืบหน้า/รางวัล (0/0) · ร่างด่าน 1–2 เดิมเป็นหัวข้อสั้นๆ ดูได้ใน 0025_lms_outline_nucleo_f103rb.sql
-- ขั้นตอน: สำรอง D1 → apply ไฟล์นี้ → นำเข้า lab-stage1-2.json ผ่านหน้าแอดมิน (dry-run ก่อน)

-- 1) แล็บขั้นสูง (draft) คัดลอกค่ามาจากแล็บเดิม
INSERT INTO lms_courses (slug, title, board, summary, products_json, completion_coins, completion_xp, sort_order, status, kind, experiment_coin_rate)
SELECT 'nucleo-f103rb-advanced', 'STM32 Nucleo-F103RB ขั้นสูง — FreeRTOS และ CAN bus', board,
  'ต่อยอดจากแล็บพื้นฐาน NUCLEO-F103RB ด้วยการแบ่งงานด้วย FreeRTOS และสื่อสารแบบอุตสาหกรรมผ่าน CAN bus (ต้องใช้ CAN transceiver ภายนอกสำหรับการทดลองบนบัสจริง)',
  products_json, completion_coins, completion_xp, sort_order, 'draft', 'product', experiment_coin_rate
FROM lms_courses WHERE slug = 'nucleo-f103rb';

INSERT INTO lms_levels (course_id, order_index, title, summary, is_free)
SELECT (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb-advanced'), order_index - 2, title, summary, 0
FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index IN (3, 4);

-- 2) ย้ายภารกิจร่าง FreeRTOS (ด่าน 3) และ CAN (ด่าน 4) ไปแล็บขั้นสูง
UPDATE lms_missions SET
  course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb-advanced'),
  level_id = (SELECT n.id FROM lms_levels o JOIN lms_levels n
               ON n.course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb-advanced') AND n.order_index = o.order_index - 2
              WHERE o.id = lms_missions.level_id)
WHERE level_id IN (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index IN (3, 4));

DELETE FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index IN (3, 4);

-- 3) ลบร่างหัวข้อสั้นๆ ที่เหลือของแล็บพื้นฐาน (ด่าน 1–2 เดิม) เฉพาะภารกิจที่ไม่มีความคืบหน้า
DELETE FROM lms_missions
WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb')
  AND NOT EXISTS (SELECT 1 FROM lms_progress p WHERE p.mission_id = lms_missions.id);

-- 4) ข้อมูลหลักสูตรของแล็บพื้นฐาน (นำเข้าด้วย JSON ไม่แก้ฟิลด์ระดับหลักสูตร) — สถานะยังเป็น coming_soon
UPDATE lms_courses SET
  title = 'STM32F103RB: จาก Embedded C สู่ระบบตรวจวัดอัจฉริยะ',
  summary = 'เรียนรู้การพัฒนา Embedded System ด้วย STM32 NUCLEO-F103RB ตั้งแต่การติดตั้งเครื่องมือ เขียน Embedded C ควบคุม GPIO อ่าน Sensor และสื่อสารกับอุปกรณ์ภายนอก จนสร้างระบบตรวจวัดและแจ้งเตือนที่ทำงานได้จริง',
  seo_title = 'STM32 NUCLEO-F103RB Maker Lab เรียนรู้ Embedded System จากพื้นฐาน',
  seo_description = 'เรียนรู้ STM32 NUCLEO-F103RB ตั้งแต่ Embedded C, GPIO, ADC, Timer, PWM, UART และ I²C ผ่านภารกิจทดลองกับบอร์ดจริง พร้อมสร้าง Smart Environment Monitor',
  objectives_json = '["สร้างโปรเจกต์ STM32F103RB และ Download Firmware ได้","เขียนโปรแกรมควบคุม Digital Input / Output ได้","อ่านค่า ADC และแปลงเป็นค่าทางวิศวกรรมเบื้องต้นได้","ตั้งค่า Timer และ PWM ได้","รับส่งข้อมูลผ่าน UART และ I²C ได้","ตรวจสอบข้อผิดพลาดจาก Hardware, Wiring และ Firmware ได้","ออกแบบระบบตรวจวัดขนาดเล็ก พร้อมทดสอบและอธิบายการทำงานได้"]',
  prerequisites_json = '["ใช้คอมพิวเตอร์และติดตั้งโปรแกรมได้","อ่านค่าตัวต้านทานและเข้าใจขั้วไฟฟ้าเบื้องต้น","เข้าใจแรงดันไฟฟ้า กระแสไฟฟ้า และ GND","อ่าน Wiring Diagram อย่างง่ายได้"]',
  updated_at = datetime('now')
WHERE slug = 'nucleo-f103rb';
