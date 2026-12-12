-- ระบบหลักสูตร (LMS) ระยะ 1 — แผนเต็ม: piwd-os/docs/LMS_PLAN.md
-- หลักสูตร → ด่าน (level) → ภารกิจ (mission) ที่มีจุดตรวจ ผ่านแล้วได้ XP และเหรียญ
-- เหรียญเก็บใน lms_rewards (บัญชีรอโอน) — ระยะ 2 จะส่งเข้ากระเป๋าเหรียญใน piwd-os (synced_at)
-- check_json เก็บเฉลย: ห้ามส่งไปหน้าเว็บ ตรวจที่เซิร์ฟเวอร์เท่านั้น (src/lib/courses.ts)

CREATE TABLE lms_courses (
  id INTEGER PRIMARY KEY,
  slug TEXT UNIQUE NOT NULL,
  title TEXT NOT NULL,
  board TEXT NOT NULL,                       -- ชื่อบอร์ดที่แสดง
  summary TEXT,
  description_md TEXT,
  cover_url TEXT,
  products_json TEXT NOT NULL DEFAULT '[]',  -- [{sku, name, slug}] สินค้าที่ซื้อแล้วปลดล็อกด่านถัดไป (slug = หน้าสินค้า pwdvisionworks.com/products/<slug>)
  completion_coins INTEGER NOT NULL DEFAULT 150,
  completion_xp INTEGER NOT NULL DEFAULT 200,
  sort_order INTEGER NOT NULL DEFAULT 0,
  status TEXT NOT NULL DEFAULT 'draft',      -- draft | coming_soon | published
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE lms_levels (
  id INTEGER PRIMARY KEY,
  course_id INTEGER NOT NULL REFERENCES lms_courses(id) ON DELETE CASCADE,
  order_index INTEGER NOT NULL,
  title TEXT NOT NULL,
  summary TEXT,
  is_free INTEGER NOT NULL DEFAULT 0,        -- 1 = สมาชิกทุกคนเรียนได้ (ด่าน 1) · 0 = ต้องซื้อสินค้าของหลักสูตร
  UNIQUE (course_id, order_index)
);

CREATE TABLE lms_missions (
  id INTEGER PRIMARY KEY,
  course_id INTEGER NOT NULL REFERENCES lms_courses(id) ON DELETE CASCADE,
  level_id INTEGER NOT NULL REFERENCES lms_levels(id) ON DELETE CASCADE,
  order_index INTEGER NOT NULL,
  slug TEXT NOT NULL,
  title TEXT NOT NULL,
  summary TEXT,
  body_md TEXT NOT NULL,
  kit_json TEXT NOT NULL DEFAULT '[]',       -- [{name, slug}] อุปกรณ์ที่ใช้ ลิงก์หน้าสินค้า
  check_json TEXT NOT NULL,                  -- {type: choice|value|range, question, ...เฉลย}
  xp INTEGER NOT NULL DEFAULT 10,
  coins INTEGER NOT NULL DEFAULT 5,
  minutes INTEGER,
  status TEXT NOT NULL DEFAULT 'draft',      -- draft | published
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE (course_id, slug),
  UNIQUE (level_id, order_index)
);

CREATE TABLE lms_progress (
  user_sub TEXT NOT NULL,                    -- id ผู้ใช้จาก bs4u-auth (JWT sub)
  mission_id INTEGER NOT NULL REFERENCES lms_missions(id) ON DELETE CASCADE,
  status TEXT NOT NULL DEFAULT 'started',    -- started | passed
  attempts INTEGER NOT NULL DEFAULT 0,
  first_attempt_at TEXT NOT NULL DEFAULT (datetime('now')),
  passed_at TEXT,
  PRIMARY KEY (user_sub, mission_id)
);

-- บัญชีรางวัล: 1 แถวต่อแหล่งที่มา (mission:<id> / course:<id>) ให้ซ้ำไม่ได้
CREATE TABLE lms_rewards (
  id INTEGER PRIMARY KEY,
  user_sub TEXT NOT NULL,
  email TEXT NOT NULL,
  source_ref TEXT NOT NULL,
  xp INTEGER NOT NULL,
  coins INTEGER NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  synced_at TEXT,                            -- ระยะ 2: เวลาที่ส่งเข้ากระเป๋าเหรียญ piwd-os แล้ว
  UNIQUE (user_sub, source_ref)
);
CREATE INDEX idx_lms_rewards_unsynced ON lms_rewards (synced_at);

-- ===== หลักสูตรนำร่อง (ลำดับตามที่เจ้าของกำหนด) =====
INSERT INTO lms_courses (id, slug, title, board, summary, products_json, sort_order, status) VALUES
  (1, 'raspberry-pi-pico-2', 'Raspberry Pi Pico 2 ตั้งแต่ศูนย์', 'Raspberry Pi Pico 2',
   'เริ่มเขียนโปรแกรมไมโครคอนโทรลเลอร์ด้วย MicroPython ตั้งแต่ไฟกะพริบ อ่านเซนเซอร์ จนถึงโปรเจกต์จริง',
   '[{"sku":"SBC-RPI-PICO2","name":"Raspberry Pi Pico 2","slug":"rpi-pico-2-sbc"},{"sku":"RPI-PICO2-H-4667137","name":"Raspberry Pi Pico 2 (พร้อม Header)","slug":"rpi-pico-2-h"}]',
   1, 'published'),
  (2, 'raspberry-pi-pico-2-w', 'Raspberry Pi Pico 2 W — IoT ผ่าน Wi-Fi', 'Raspberry Pi Pico 2 W',
   'ต่อ Wi-Fi ส่งค่าเซนเซอร์ขึ้นเว็บ ควบคุมอุปกรณ์จากมือถือ',
   '[{"sku":"RPI-PICO2W-4568690","name":"Raspberry Pi Pico 2 W","slug":"rpi-pico-2-w"},{"sku":"RPI-PICO2W-H-4667138","name":"Raspberry Pi Pico 2 W Header","slug":"rpi-pico-2-wh"}]',
   2, 'coming_soon'),
  (3, 'esp32', 'ESP32 รุ่นต่าง ๆ — Wi-Fi, Bluetooth และกล้อง', 'ESP32 / ESP32-S3 / ESP32-C3 / ESP32-C6',
   'เลือกรุ่น ESP32 ให้เหมาะกับงาน ตั้งแต่ IoT พื้นฐานถึงกล้อง AI',
   '[{"sku":"SBC-MCU-KYS-KS5019","name":"Keyestudio KS5019 ESP32 Core Board","slug":"keyestudio-ks5019"},{"sku":"SBC-ESP-KYS-MB0184","name":"Keyestudio ESP32-S3 CAM","slug":"keyestudio-mb0184"},{"sku":"SBC-ESP-KYS-MD0750","name":"Keyestudio ESP32-S3 AI Smartie","slug":"keyestudio-md0750"},{"sku":"4308187","name":"DFRobot FireBeetle 2 ESP32-E","slug":"dfrobot-dfr0654"},{"sku":"4308194","name":"DFRobot Beetle ESP32-C3","slug":"dfrobot-dfr0868"},{"sku":"4457345","name":"DFRobot ESP32-C6 Mini","slug":"dfrobot-dfr1117"}]',
   3, 'coming_soon'),
  (4, 'raspberry-pi-5', 'Raspberry Pi 5 — คอมพิวเตอร์บอร์ดเดียวสู่ Edge AI', 'Raspberry Pi 5',
   'ติดตั้งระบบ ใช้ GPIO กล้อง และงาน AI บน Raspberry Pi 5',
   '[{"sku":"4834077","name":"Raspberry Pi 5 1GB","slug":"raspberry-pi-raspberry-pi-5-1g"},{"sku":"4531087","name":"Raspberry Pi 5 2GB","slug":"raspberry-pi-raspberry-pi-5-2g"},{"sku":"4255998","name":"Raspberry Pi 5 4GB","slug":"raspberry-pi-rpi5-4gb-single"},{"sku":"4256000","name":"Raspberry Pi 5 8GB","slug":"raspberry-pi-rpi5-8gb-single"},{"sku":"4623090","name":"Raspberry Pi 5 16GB","slug":"raspberry-pi-rpi5-16gb-single"}]',
   4, 'coming_soon'),
  (5, 'radxa-dragon-q6a', 'Radxa DRAGON Q6A — Edge AI ด้วย Qualcomm QCS6490', 'Radxa DRAGON Q6A',
   'รันโมเดล AI บน NPU ของ Qualcomm สำหรับงานกล้องและวิชันในภาคสนาม',
   '[{"sku":"SBC-RX-RDX-Q6A-8G","name":"Radxa Dragon Q6A (8GB)","slug":"sbc-rx-rdx-q6a-8g"}]',
   5, 'coming_soon');

INSERT INTO lms_levels (id, course_id, order_index, title, summary, is_free) VALUES
  (1, 1, 1, 'ด่าน 1 — ปลุกบอร์ดให้ตื่น', 'รู้จักบอร์ด ติดตั้ง MicroPython ไฟกะพริบ และอ่านอุณหภูมิชิป', 1),
  (2, 1, 2, 'ด่าน 2 — ปุ่มกดและ PWM', 'รับค่าจากปุ่ม หรี่ไฟ LED และสร้างเสียงด้วย PWM', 0),
  (3, 1, 3, 'ด่าน 3 — เซนเซอร์และจอแสดงผล', 'อ่านค่าเซนเซอร์แบบ Analog/I2C และแสดงผลบนจอ OLED', 0),
  (4, 1, 4, 'ด่าน 4 — โปรเจกต์จริง', 'รวมทุกอย่างเป็นเครื่องวัดสภาพแวดล้อมของตัวเอง', 0);

INSERT INTO lms_missions (id, course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (1, 1, 1, 1, 'meet-pico-2', 'รู้จัก Raspberry Pi Pico 2', 'บอร์ดนี้ทำอะไรได้ และขาแต่ละขาคืออะไร',
'Raspberry Pi Pico 2 เป็นบอร์ดไมโครคอนโทรลเลอร์ขนาดเล็ก ราคาไม่แพง เหมาะสำหรับเริ่มเรียนเขียนโปรแกรมควบคุมฮาร์ดแวร์

## สเปกที่ควรรู้

| รายการ | ค่า |
|---|---|
| ชิป | RP2350 (ออกแบบโดย Raspberry Pi) |
| CPU | Arm Cortex-M33 2 คอร์ หรือ RISC-V Hazard3 2 คอร์ (เลือกได้) ความเร็ว 150 MHz |
| หน่วยความจำ | SRAM 520 KB, Flash 4 MB |
| ขา GPIO | 26 ขา ใช้ได้หลายหน้าที่ (ดิจิทัล, PWM, I2C, SPI, UART) |
| ADC | 3 ขาที่ต่อภายนอกได้ (GP26–GP28) + เซนเซอร์อุณหภูมิในชิป |
| ระดับสัญญาณ | 3.3 V |
| การเชื่อมต่อ | micro-USB (จ่ายไฟและอัปโหลดโปรแกรม) |

## ไมโครคอนโทรลเลอร์ต่างจากคอมพิวเตอร์อย่างไร

- ไม่มีระบบปฏิบัติการ เปิดเครื่องแล้วรันโปรแกรมของเราทันที
- ใช้ไฟน้อย ทำงานได้ทั้งวันด้วยแบตเตอรี่
- เหมาะกับงานควบคุม เช่น อ่านเซนเซอร์ สั่งรีเลย์ ควบคุมมอเตอร์

## ขาที่ต้องจำในด่านนี้

- **VBUS / VSYS** — ไฟเข้า 5 V จาก USB
- **3V3(OUT)** — ไฟ 3.3 V สำหรับเลี้ยงเซนเซอร์
- **GND** — กราวด์ (มีหลายขา)
- **GP0–GP28** — ขาอเนกประสงค์ที่เราจะเขียนโปรแกรมสั่ง

> สัญญาณของ Pico 2 เป็น 3.3 V — ก่อนต่ออุปกรณ์ 5 V ให้ตรวจเอกสารของอุปกรณ์ก่อนทุกครั้ง',
   '[{"name":"Raspberry Pi Pico 2","slug":"rpi-pico-2-sbc"},{"name":"Raspberry Pi Pico 2 (พร้อม Header)","slug":"rpi-pico-2-h"}]',
   '{"type":"choice","question":"Raspberry Pi Pico 2 ใช้ชิปประมวลผลรุ่นใด","options":["RP2040","RP2350","ESP32-S3","BCM2712"],"answer":1}',
   10, 5, 5, 'published'),

  (2, 1, 1, 2, 'install-micropython', 'ติดตั้ง MicroPython', 'ลงเฟิร์มแวร์และเชื่อมต่อกับโปรแกรม Thonny',
'MicroPython คือภาษา Python ฉบับย่อสำหรับไมโครคอนโทรลเลอร์ เขียนง่าย เห็นผลทันที

## ขั้นตอน

1. ดาวน์โหลดไฟล์ `.uf2` สำหรับ **RPI_PICO2** จาก https://micropython.org/download/RPI_PICO2/
2. **กดปุ่ม BOOTSEL ค้างไว้** แล้วเสียบสาย USB เข้าคอมพิวเตอร์ จากนั้นจึงปล่อยปุ่ม
3. คอมพิวเตอร์จะเห็นไดรฟ์ใหม่ชื่อ `RP2350` — ลากไฟล์ `.uf2` ไปวาง
4. บอร์ดจะรีสตาร์ตเองและไดรฟ์จะหายไป แปลว่าติดตั้งสำเร็จ
5. ติดตั้งโปรแกรม Thonny จาก https://thonny.org
6. ใน Thonny เลือกเมนู **Run → Configure interpreter** แล้วเลือก **MicroPython (Raspberry Pi Pico)** และพอร์ตของบอร์ด

## ทดสอบ

พิมพ์คำสั่งนี้ในช่อง Shell ด้านล่างของ Thonny แล้วกด Enter

```python
import machine
print(machine.freq())
```

ตัวเลขที่บอร์ดตอบกลับคือความเร็วสัญญาณนาฬิกาของ CPU หน่วยเป็นเฮิรตซ์ (Hz) — นำตัวเลขนี้ไปตอบในจุดตรวจ

> ถ้าไม่เห็นไดรฟ์ RP2350 ให้ลองเปลี่ยนสาย USB — สายชาร์จบางเส้นไม่มีสายสัญญาณข้อมูล',
   '[{"name":"Raspberry Pi Pico 2","slug":"rpi-pico-2-sbc"}]',
   '{"type":"value","question":"machine.freq() ตอบกลับเป็นตัวเลขใด","placeholder":"เช่น 125000000","accept":["150000000","150mhz","150"]}',
   20, 10, 15, 'published'),

  (3, 1, 1, 3, 'first-blink', 'ไฟกะพริบดวงแรก', 'สั่งไฟ LED บนบอร์ดให้กะพริบด้วยโค้ด 6 บรรทัด',
'ทุกคนที่เริ่มเรียนไมโครคอนโทรลเลอร์ต้องผ่านด่านนี้ — ทำให้ไฟบนบอร์ดกะพริบ

## โค้ด

สร้างไฟล์ใหม่ใน Thonny วางโค้ดนี้ แล้วกด Run (F5)

```python
from machine import Pin
import time

led = Pin("LED", Pin.OUT)   # ไฟ LED บนบอร์ด

for i in range(10):
    led.toggle()            # สลับ ติด ↔ ดับ
    time.sleep(0.5)         # รอ 0.5 วินาที
```

## อธิบายทีละบรรทัด

- `Pin("LED", Pin.OUT)` — เลือกขาของไฟ LED บนบอร์ด และตั้งเป็นขาส่งออก (output)
- `led.toggle()` — ถ้าไฟติดอยู่ให้ดับ ถ้าดับอยู่ให้ติด
- `time.sleep(0.5)` — หยุดรอครึ่งวินาที
- `range(10)` — ทำซ้ำ 10 ครั้ง ไฟจึงติด-ดับครบ 5 รอบ

## ลองเล่น

- เปลี่ยนตัวเลขใน `time.sleep()` แล้วสังเกตความเร็ว
- เปลี่ยน `for i in range(10):` เป็น `while True:` ให้กะพริบไม่หยุด (กด Stop ใน Thonny เพื่อหยุด)',
   '[{"name":"Raspberry Pi Pico 2","slug":"rpi-pico-2-sbc"}]',
   '{"type":"choice","question":"ถ้าต้องการให้ไฟกะพริบเร็วขึ้นเป็น 2 เท่า ต้องเปลี่ยน time.sleep(0.5) เป็นค่าใด","options":["time.sleep(1)","time.sleep(0.25)","time.sleep(0.5)","time.sleep(2)"],"answer":1}',
   20, 10, 10, 'published'),

  (4, 1, 1, 4, 'chip-temperature', 'วัดอุณหภูมิในชิป', 'ใช้ ADC อ่านเซนเซอร์อุณหภูมิที่อยู่ในชิป RP2350',
'RP2350 มีเซนเซอร์อุณหภูมิอยู่ในชิป อ่านผ่านตัวแปลงสัญญาณแอนะล็อกเป็นดิจิทัล (ADC) ช่องที่ 4 — ไม่ต้องต่ออุปกรณ์เพิ่ม

## โค้ด

```python
from machine import ADC
import time

sensor = ADC(4)                      # ช่อง 4 = เซนเซอร์อุณหภูมิในชิป

while True:
    raw = sensor.read_u16()          # ค่า 0–65535
    volt = raw * 3.3 / 65535         # แปลงเป็นแรงดัน
    temp = 27 - (volt - 0.706) / 0.001721
    print(round(temp, 1))
    time.sleep(1)
```

## ทำความเข้าใจ

- `read_u16()` คืนค่า 0–65535 แทนแรงดัน 0–3.3 V
- สูตรแปลงอุณหภูมิมาจากเอกสารของชิป: ที่ 27 °C แรงดันประมาณ 0.706 V และลดลง 1.721 mV ทุก 1 °C
- ค่าที่อ่านได้คืออุณหภูมิของ **ชิป** ซึ่งมักสูงกว่าอุณหภูมิห้องเล็กน้อย

## ลองเล่น

เอานิ้วแตะชิปตรงกลางบอร์ดสักครู่ แล้วดูว่าตัวเลขเปลี่ยนไหม',
   '[{"name":"Raspberry Pi Pico 2","slug":"rpi-pico-2-sbc"}]',
   '{"type":"range","question":"อุณหภูมิที่บอร์ดของคุณอ่านได้ (°C)","placeholder":"เช่น 31.5","unit":"°C","min":5,"max":70}',
   20, 10, 10, 'published'),

  (5, 1, 1, 5, 'level-1-boss', 'ภารกิจบอส: ไฟเตือนความร้อน', 'รวมไฟ LED กับเซนเซอร์อุณหภูมิเป็นระบบเตือนจริง',
'ถึงเวลารวมความรู้ทั้งด่าน — ให้ไฟ LED **ติดค้าง** เมื่ออุณหภูมิชิปสูงกว่าที่กำหนด และ **ดับ** เมื่อต่ำกว่า

## โค้ดตั้งต้น

```python
from machine import Pin, ADC
import time

led = Pin("LED", Pin.OUT)
sensor = ADC(4)
LIMIT = 30            # องศาที่ต้องการเตือน

while True:
    volt = sensor.read_u16() * 3.3 / 65535
    temp = 27 - (volt - 0.706) / 0.001721
    if temp > LIMIT:
        led.on()
    else:
        led.off()
    print(round(temp, 1))
    time.sleep(1)
```

## ทดลอง

1. ตั้ง `LIMIT` ให้ต่ำกว่าอุณหภูมิที่อ่านได้ 1 องศา แล้วดูว่าไฟติด
2. ตั้ง `LIMIT` ให้สูงกว่า แล้วดูว่าไฟดับ
3. ลองแตะชิปให้อุ่นขึ้น แล้วดูไฟเปลี่ยนสถานะเอง

ผ่านภารกิจนี้แล้วคุณจบด่าน 1 — ด่าน 2 จะใช้ปุ่มกดและ PWM ควบคุมความสว่างของไฟ',
   '[{"name":"Raspberry Pi Pico 2","slug":"rpi-pico-2-sbc"}]',
   '{"type":"choice","question":"ถ้าอ่านอุณหภูมิได้ 28.4 °C และตั้ง LIMIT = 30 ไฟ LED จะเป็นอย่างไร","options":["ติดค้าง","ดับ","กะพริบ","บอร์ดรีสตาร์ต"],"answer":1}',
   30, 15, 15, 'published');
