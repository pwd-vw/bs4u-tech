-- LMS — โครงร่างแล็บถัดไป (สถานะ coming_soon · ภารกิจเป็น draft ยังไม่แสดงให้ผู้ใช้) ตามที่เจ้าของสั่ง 13 ธ.ค. 2569
-- 1) esp32-classic — Keyestudio KS5019 และ KS0413 (ESP32-WROOM-32 รุ่นคลาสสิก ซื้อบอร์ดใดก็ปลดล็อก) · MicroPython
-- 2) nucleo-f030r8 — STM32 NUCLEO-F030R8 · STM32CubeIDE + HAL
-- เหรียญ/XP ตามสูตรเดียวกับแล็บอื่น (17/34/68/136 + 45 = 300, XP 420) · เขียนเนื้อหาจริงแล้วเปลี่ยนภารกิจเป็น published และแล็บเป็น published
-- สร้างจาก scratchpad gen_0024.py · apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0024_lms_outline_esp32_classic_nucleo.sql

INSERT INTO lms_courses (slug, title, board, summary, products_json, completion_coins, completion_xp, sort_order, status, kind, experiment_coin_rate) VALUES
  ('esp32-classic', 'ESP32 คลาสสิก — MicroPython, Bluetooth และเครือข่าย ESP-NOW', 'Keyestudio ESP32 (KS5019 / KS0413)', 'เขียน MicroPython บน ESP32 รุ่นคลาสสิก อ่านเซนเซอร์ ต่อ Wi-Fi และ Bluetooth จนถึงเครือข่ายเซนเซอร์ไร้สายระหว่างบอร์ดด้วย ESP-NOW', '[{"sku": "SBC-MCU-KYS-KS5019", "name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"sku": "SBC-MCU-KYS-KS0413", "name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', 45, 200, 3, 'coming_soon', 'product', 0.2);
INSERT INTO lms_levels (course_id, order_index, title, summary, is_free) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), 1, 'ด่าน 1 — ปลุก ESP32', 'รู้จัก ESP32 รุ่นคลาสสิก ติดตั้งไดรเวอร์ CP2102 และ MicroPython คุมไฟ ปุ่ม PWM และขาสัมผัส', 1),
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), 2, 'ด่าน 2 — เซนเซอร์และพลังงาน', 'อ่าน ADC, DHT22, BMP280 ผ่าน I2C บันทึกข้อมูล และหลับลึกเพื่อใช้แบตเตอรี่', 0),
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), 3, 'ด่าน 3 — Wi-Fi และ Bluetooth', 'เว็บเซิร์ฟเวอร์บนบอร์ด MQTT Bluetooth LE กับมือถือ และ ESP-NOW ส่งข้อมูลตรงระหว่างบอร์ด', 0),
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), 4, 'ด่าน 4 — โปรเจกต์จริง: เครือข่ายเซนเซอร์ไร้สาย', 'โหนดเซนเซอร์ใช้แบตเตอรี่ส่ง ESP-NOW ไปยังเกตเวย์ที่ส่งต่อขึ้น MQTT พร้อมอัปเดตและดูแลระยะไกล', 0);
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 1), 1, 'meet-esp32', 'รู้จัก ESP32 รุ่นคลาสสิก (KS5019 / KS0413)', 'ESP32-WROOM-32 กับ 32D ต่างกันอย่างไร ขาที่ใช้ได้และขาที่ควรเลี่ยง', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- สเปก ESP32 (Xtensa LX6 2 คอร์ Wi-Fi 4 + Bluetooth 4.2 Classic/BLE)
- เทียบ KS5019 (USB-C) กับ KS0413 (WROOM-32D) และเทียบกับ ESP32-S3
- ขา strapping, ขาอินพุตอย่างเดียว (GPIO34–39), ADC1/ADC2', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 10, 3, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 1), 2, 'install-micropython', 'ติดตั้งไดรเวอร์และ MicroPython', 'ไดรเวอร์ CP2102 ลงเฟิร์มแวร์ด้วย Thonny และใช้ REPL', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- ไดรเวอร์ CP2102 บน Windows / macOS
- ลงเฟิร์มแวร์ ESP32_GENERIC ด้วย Thonny (esptool)
- REPL และการบันทึก main.py', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 3, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 1), 3, 'gpio-pwm', 'GPIO, ปุ่ม และ PWM', 'ไฟจราจร สวิตช์ และหรี่ไฟด้วย PWM', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- Pin.OUT / Pin.IN และ pull-up
- นับการกดแบบกันเด้ง
- PWM หรี่ไฟและสร้างเสียง', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 3, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 1), 4, 'touch-dac', 'ขาสัมผัสและ DAC', 'ปุ่มสัมผัสในตัวชิป และสร้างสัญญาณแอนะล็อกด้วย DAC 8 บิต', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- TouchPad อ่านค่าสัมผัส
- DAC บน GPIO25/26
- เปรียบเทียบ PWM กับ DAC', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 3, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 1), 5, 'level-1-boss', 'ภารกิจบอส: โคมไฟสัมผัสหรี่แสงได้', 'แตะสลับโหมด แตะค้างเพื่อหรี่ไฟ', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- รวม touch + PWM
- จำโหมดล่าสุดด้วยไฟล์', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 30, 5, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 2), 1, 'adc-soil', 'ADC: เซนเซอร์ความชื้นดิน', 'ADC1 กับ ADC2 การตั้งช่วงแรงดัน และคาลิเบรต', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- ADC.atten และ read_uv
- ทำไม ADC2 ใช้ไม่ได้ขณะเปิด Wi-Fi', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 5, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 2), 2, 'dht22', 'อุณหภูมิและความชื้นด้วย DHT22', 'อ่านค่าอย่างถูกจังหวะและรับมืออ่านพลาด', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- โมดูล dht ของ MicroPython
- ค่าเฉลี่ยเคลื่อนที่', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 6, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 2), 3, 'i2c-bmp280', 'I2C: ความกดอากาศด้วย BMP280', 'สแกนบัส I2C และอ่านค่าด้วยไลบรารี', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- SoftI2C / I2C บน GPIO21/22
- แปลงความกดอากาศเป็นความสูง', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 6, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 2), 4, 'deep-sleep', 'Deep Sleep และ RTC memory', 'ตื่นด้วยตัวจับเวลาหรือปุ่ม แล้วหลับลึกประหยัดไฟ', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- machine.deepsleep
- ตื่นด้วย ext0 / touch
- คำนวณอายุแบตเตอรี่', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 6, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 2), 5, 'level-2-boss', 'ภารกิจบอส: สถานีวัดสภาพแวดล้อมใช้แบตเตอรี่', 'วัดทุก 10 นาที บันทึกลงไฟล์ แล้วหลับลึก', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- รวมเซนเซอร์ + deep sleep
- ไฟสถานะ', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 30, 11, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 3), 1, 'wifi-web', 'เว็บเซิร์ฟเวอร์และแดชบอร์ด', 'ต่อ Wi-Fi ทำหน้าเว็บสั่งไฟและดูค่าเซนเซอร์', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- network.WLAN
- asyncio web server
- JSON API', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 11, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 3), 2, 'mqtt', 'MQTT: ส่งข้อมูลขึ้นคลาวด์', 'publish ค่าเซนเซอร์และรับคำสั่ง พร้อม Last Will', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- umqtt.simple
- retain / LWT
- แดชบอร์ดมือถือ', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 11, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 3), 3, 'ble', 'Bluetooth LE กับมือถือ', 'ส่งค่าเซนเซอร์ผ่าน BLE ด้วย aioble', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- GATT service / characteristic
- notify ไปมือถือ', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 11, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 3), 4, 'esp-now', 'ESP-NOW: คุยกันระหว่างบอร์ดโดยไม่ใช้เราเตอร์', 'ส่งข้อความตรงระหว่าง ESP32 สองบอร์ด', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- espnow ของ MicroPython
- MAC address และ peer
- ระยะและความหน่วง', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 12, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 3), 5, 'level-3-boss', 'ภารกิจบอส: รีโมตไร้สายข้ามห้อง', 'บอร์ดหนึ่งเป็นปุ่ม อีกบอร์ดเป็นไฟ สั่งผ่าน ESP-NOW พร้อมยืนยันกลับ', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- ส่งคำสั่ง + ACK
- ต่อใหม่เมื่อหลุด', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 30, 23, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 4), 1, 'sensor-node', 'โหนดเซนเซอร์ประหยัดพลังงาน', 'ตื่น อ่านค่า ส่ง ESP-NOW แล้วหลับลึก', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- รูปแบบข้อความ
- ใช้ไฟน้อยกว่า Wi-Fi หลายเท่า', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 27, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 4), 2, 'gateway', 'เกตเวย์ ESP-NOW → MQTT', 'รับจากหลายโหนดแล้วส่งต่อขึ้นคลาวด์', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- ใช้ ESP-NOW และ Wi-Fi พร้อมกัน
- ช่องสัญญาณ (channel)', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 27, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 4), 3, 'remote-care', 'ดูแลระยะไกล: WebREPL และ Watchdog', 'แก้โค้ดผ่าน Wi-Fi และกันบอร์ดค้าง', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- WebREPL
- machine.WDT
- บันทึกเหตุขัดข้อง', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 27, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'esp32-classic'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-classic') AND order_index = 4), 4, 'sensor-network-boss', 'ภารกิจบอส: เครือข่ายเซนเซอร์ทั้งบ้าน', 'หลายโหนด + เกตเวย์ + แดชบอร์ด MQTT ที่ทำงานเองทั้งวัน', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- รวมทุกด่าน
- แจ้งเตือนโหนดเงียบ', '[{"name": "Keyestudio KS5019 ESP32 Core Board (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 40, 55, NULL, 'draft');

INSERT INTO lms_courses (slug, title, board, summary, products_json, completion_coins, completion_xp, sort_order, status, kind, experiment_coin_rate) VALUES
  ('nucleo-f030r8', 'STM32 Nucleo-F030R8 — ไมโครคอนโทรลเลอร์ระดับอุตสาหกรรม', 'STM32 NUCLEO-F030R8', 'เรียน STM32 แบบที่ใช้ในงานอุตสาหกรรม ด้วย STM32CubeIDE และ HAL — GPIO, interrupt, timer, ADC + DMA, UART, I2C, watchdog และโหมดประหยัดพลังงาน พร้อมดีบักด้วย ST-LINK ในตัว', '[{"sku": "MCU-NUC-STM-F030R8", "name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', 45, 200, 6, 'coming_soon', 'product', 0.2);
INSERT INTO lms_levels (course_id, order_index, title, summary, is_free) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), 1, 'ด่าน 1 — เริ่มต้น STM32', 'รู้จัก Nucleo-64 ติดตั้ง STM32CubeIDE ไฟกะพริบด้วย HAL ปุ่มแบบ interrupt และดีบักด้วย ST-LINK', 1),
  ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), 2, 'ด่าน 2 — อุปกรณ์ต่อพ่วงในชิป', 'Timer และ PWM, ADC กับ DMA, UART รับคำสั่ง และ I2C อ่านเซนเซอร์', 0),
  ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), 3, 'ด่าน 3 — ความน่าเชื่อถือแบบอุตสาหกรรม', 'State machine, Watchdog, การจัดการข้อผิดพลาด และ Modbus RTU', 0),
  ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), 4, 'ด่าน 4 — โปรเจกต์จริง: ตัวควบคุมอุณหภูมิ', 'ลงลึกรีจิสเตอร์ ประหยัดพลังงาน ควบคุมแบบ PID และรวมเป็นตัวควบคุมที่ใช้งานได้จริง', 0);
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 1), 1, 'meet-nucleo', 'รู้จัก STM32 และบอร์ด Nucleo-F030R8', 'Cortex-M0 48 MHz, ST-LINK ในตัว และขาแบบ Arduino / Morpho', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- สเปก STM32F030R8T6 (Flash 64 KB, RAM 8 KB)
- ST-LINK/V2-1, Virtual COM, Mass storage
- LED ผู้ใช้ LD2 และปุ่ม B1', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 10, 3, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 1), 2, 'cubeide-setup', 'ติดตั้ง STM32CubeIDE และสร้างโปรเจกต์แรก', 'เลือกบอร์ด ตั้งค่าขาด้วยหน้าต่าง .ioc และ generate โค้ด', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- STM32CubeIDE / CubeMX
- โครงสร้างโปรเจกต์ HAL
- อัปโหลดผ่าน ST-LINK', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 3, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 1), 3, 'hal-blink', 'ไฟกะพริบด้วย HAL', 'HAL_GPIO_TogglePin และ HAL_Delay', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- ตั้ง PA5 เป็น GPIO output
- นาฬิการะบบ (clock tree)', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 3, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 1), 4, 'exti-button', 'ปุ่มแบบ Interrupt (EXTI)', 'ตอบสนองปุ่ม B1 ทันทีโดยไม่ต้องวนลูปเช็ก', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- EXTI และ NVIC
- callback HAL_GPIO_EXTI_Callback
- กันสัญญาณเด้ง', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 3, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 1), 5, 'level-1-boss', 'ภารกิจบอส: printf ผ่าน Virtual COM และดีบักเกอร์', 'ส่งข้อความออก UART และหยุดโปรแกรมด้วย breakpoint', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- USART2 → ST-LINK Virtual COM
- breakpoint / watch ตัวแปร', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 30, 5, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 2), 1, 'timer-pwm', 'Timer และ PWM', 'สร้างจังหวะเวลาแม่นยำ และหรี่ไฟด้วย PWM ฮาร์ดแวร์', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- Prescaler / Period
- PWM channel
- timer interrupt', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 5, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 2), 2, 'adc-dma', 'ADC และ DMA', 'อ่านแอนะล็อกหลายช่องต่อเนื่องโดย CPU ไม่ต้องรอ', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- ADC 12 บิต
- DMA circular mode', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 6, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 2), 3, 'uart-commands', 'UART: รับคำสั่งจากคอมพิวเตอร์', 'รับข้อความแบบ interrupt แล้วแปลเป็นคำสั่ง', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- HAL_UART_Receive_IT
- บัฟเฟอร์และโปรโตคอลง่าย ๆ', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 6, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 2), 4, 'i2c-sensor', 'I2C: อ่านเซนเซอร์ BMP280', 'สื่อสาร I2C ด้วย HAL และแปลงค่าตามเอกสารชิป', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- HAL_I2C_Mem_Read
- อ่าน datasheet', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 6, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 2), 5, 'level-2-boss', 'ภารกิจบอส: เครื่องบันทึกข้อมูลผ่าน Serial', 'อ่านเซนเซอร์ด้วย timer ส่ง CSV และรับคำสั่งตั้งค่า', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- รวม timer + ADC + I2C + UART', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 30, 11, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 3), 1, 'state-machine', 'ออกแบบโปรแกรมแบบ State machine', 'เขียนลอจิกควบคุมที่อ่านง่ายและทดสอบได้', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- state / event / transition
- ไม่ใช้ delay บล็อก', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 11, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 3), 2, 'watchdog', 'Independent Watchdog (IWDG)', 'รีเซ็ตตัวเองเมื่อโปรแกรมค้าง', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- IWDG prescaler / reload
- ตรวจสาเหตุการรีเซ็ต', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 11, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 3), 3, 'fault-handling', 'รับมือข้อผิดพลาด', 'HardFault, assert และบันทึกเหตุผิดปกติ', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- HardFault handler
- Error_Handler', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 11, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 3), 4, 'modbus-rtu', 'Modbus RTU ผ่าน UART', 'โปรโตคอลมาตรฐานในโรงงาน เชื่อมกับ PLC และ HMI', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- เฟรม Modbus และ CRC
- อ่าน/เขียน register จากคอมพิวเตอร์', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 12, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 3), 5, 'level-3-boss', 'ภารกิจบอส: ตัวควบคุมสัญญาณไฟจราจรอุตสาหกรรม', 'State machine + ปุ่มคนข้าม + watchdog + สั่งผ่าน Modbus', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- รวมทุกภารกิจในด่าน', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 30, 23, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 4), 1, 'registers', 'เขียนโค้ดระดับรีจิสเตอร์', 'เทียบ HAL กับการเขียนรีจิสเตอร์ตรง ขนาดโค้ดและความเร็ว', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- RCC / GPIO registers
- อ่าน reference manual', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 27, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 4), 2, 'low-power', 'โหมดประหยัดพลังงาน Sleep / Stop', 'ลดกระแสไฟและปลุกด้วย interrupt', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- HAL_PWR_EnterSTOPMode
- วัดกระแสผ่านจัมเปอร์ IDD', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 27, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 4), 3, 'pid-control', 'ควบคุมแบบ PID', 'ปรับกำลัง PWM ตามค่าที่วัดให้เข้าใกล้ค่าเป้าหมาย', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- P, I, D คืออะไร
- จูนค่าเบื้องต้น', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 27, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f030r8') AND order_index = 4), 4, 'temp-controller-boss', 'ภารกิจบอส: ตัวควบคุมอุณหภูมิ', 'เซนเซอร์ + PID + PWM + Modbus + watchdog เป็นอุปกรณ์ครบชุด', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- รวมทุกด่าน
- หน้าจอสถานะผ่าน Serial', '[{"name": "NUCLEO-F030R8 (STM32F030R8T6)", "slug": "nucleo-f030r8-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 40, 55, NULL, 'draft');

