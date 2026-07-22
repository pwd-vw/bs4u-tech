-- Spoke registry (context.md section 1) + an internal "www" row for stories
-- that don't originate from a Spoke's build log (e.g. the pre-existing
-- Edge Lab story, authored directly by the PWD team on www.).

INSERT INTO projects (slug, name, subdomain_url, description, status) VALUES
  ('www', 'BS4U Tech (Hub)', 'https://www.bs4u-tech.com', 'พื้นฐานความรู้ + สารบัญรวม ไม่ใช่ Spoke', 'active'),
  ('pwd', 'PWD', 'https://pwd.bs4u-tech.com', 'Middleware เชื่อมต่อ Element14 และ ODOO', 'active'),
  ('iris', 'IRIS', 'https://iris.bs4u-tech.com', 'Microscope Imaging บน Radxa Dragon Q6A', 'active'),
  ('terra', 'TERRA', 'https://terra.bs4u-tech.com', 'IoT เกษตรอัจฉริยะ — ESP32, Raspberry Pi, เซนเซอร์', 'active'),
  ('grow', 'GROW', 'https://grow.bs4u-tech.com', 'เกษตรโรงเรือน — เซนเซอร์ตรวจวัดและควบคุมอุปกรณ์', 'active'),
  ('ftia', 'FTIA', 'https://ftia.bs4u-tech.com', 'Local AI สำหรับวิเคราะห์ข่าว', 'active'),
  ('synthlab', 'SynthLab', 'https://synthlab.bs4u-tech.com', 'ให้เช่าเวลาใช้งานเครื่องมือ/ทรัพยากร', 'active'),
  ('lpr-aicam', 'LPR/AICAM', '', 'โปรเจกต์ในอนาคต — ยังไม่มี subdomain', 'planned');
