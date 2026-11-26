-- Catalog entry for the Thai LPR dataset crop tool. The tool itself is a
-- static, purely client-side page at src/pages/tools/computer-vision/
-- thai-lpr-dataset.astro (Astro resolves it ahead of the [subject]/[slug]
-- dynamic route, so this row exists only for the /tools/computer-vision/
-- catalog listing, SEO fields, and FAQ schema — visiting the slug renders
-- the static file, not body_md).

INSERT INTO tools (
  id, subject_id, related_foundation_id, slug, title, summary, body_md,
  status, seo_title, seo_description, tags, faq_json
) VALUES (
  2, 1, 5, 'thai-lpr-dataset', 'Thai License Plate Crop Tool',
  'ครอปป้ายทะเบียนไทยและตั้งชื่อไฟล์ตามมาตรฐานสำหรับเทรนโมเดล LPR — ทำงานในเบราว์เซอร์ทั้งหมด',
  'เครื่องมือนี้เป็นเครื่องมือแบบ interactive ทำงานสดในหน้าเว็บ — เนื้อหาอธิบายเต็มอยู่ในหน้าเครื่องมือเอง',
  'published',
  'Thai License Plate Crop Tool — เตรียม Dataset สำหรับเทรน LPR',
  'ลากกล่องเลือกป้ายทะเบียนไทยในรูป ตั้งชื่อไฟล์ตามมาตรฐาน (ตัวอักษร_ตัวเลข_จังหวัด) แล้วดาวน์โหลดเป็นชุดข้อมูลสำหรับเทรนโมเดล License Plate Recognition ทั้งหมดทำงานในเบราว์เซอร์ ไม่มีการอัพโหลดรูปขึ้นเซิร์ฟเวอร์',
  'thai license plate dataset, LPR, ป้ายทะเบียนไทย, dataset labeling, crop tool',
  '[{"q":"เครื่องมือนี้อัพโหลดรูปขึ้นเซิร์ฟเวอร์หรือไม่","a":"ไม่ ทุกขั้นตอนตั้งแต่ครอปจนถึงดาวน์โหลดทำงานในเบราว์เซอร์ของคุณเท่านั้นผ่าน Canvas API รูปต้นฉบับไม่ถูกส่งออกจากเครื่อง"},{"q":"ทำไมต้องใช้ชื่อจังหวัดเต็ม เช่น กรุงเทพมหานคร แทน กรุงเทพ","a":"เพื่อให้ label ของ dataset สอดคล้องกันทุกภาพ ชื่อจังหวัดที่ไม่ตรงกันเป็นสาเหตุทั่วไปที่ทำให้เกิด class ซ้ำซ้อนโดยไม่ตั้งใจเวลาเทรนโมเดล"},{"q":"ขนาดภาพที่ครอปออกมาคือเท่าไหร่","a":"300×75 พิกเซล ซึ่งเป็นขนาดมาตรฐานที่ใช้กับโมเดล License Plate Recognition ทั่วไป"}]'
);
