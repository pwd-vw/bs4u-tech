-- LMS — หลักสูตร Raspberry Pi 5 (course id 4) ด่าน 1-4 · 19 ภารกิจ · เหรียญ 17/34/68/136 + โบนัส 45 = 300
-- เริ่มในสถานะ experiment (ผู้ทดสอบ: admin@pwdvisionworks.com · เหรียญทดลอง 20%) — แอดมินเปลี่ยนเป็น published ที่ /admin/courses/
-- สร้างจาก scratchpad gen_0012.py · apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0012_lms_pi5_course.sql

UPDATE lms_courses SET status = 'experiment', experiment_coin_rate = 0.2, completion_coins = 45, title = 'Raspberry Pi 5 — คอมพิวเตอร์บอร์ดเดียวสู่ Edge AI',
  summary = 'ติดตั้งระบบ ควบคุม GPIO อ่านเซนเซอร์ ใช้กล้องและ OpenCV จนถึงตรวจจับวัตถุด้วย YOLO บน Raspberry Pi 5', updated_at = datetime('now') WHERE id = 4;
INSERT OR IGNORE INTO lms_testers (course_id, email, note, created_by) VALUES (4, 'admin@pwdvisionworks.com', 'ผู้ทดสอบเริ่มต้น', 'migration');

INSERT INTO lms_levels (course_id, order_index, title, summary, is_free) VALUES
  (4, 1, 'ด่าน 1 — เปิดเครื่องให้พร้อมใช้งาน', 'รู้จักบอร์ด ติดตั้ง Raspberry Pi OS เข้าใช้งานผ่าน SSH ดูแลความร้อนและไฟเลี้ยง', 1),
  (4, 2, 'ด่าน 2 — Linux, Python และ GPIO', 'สร้าง Python virtual environment ควบคุม GPIO อ่านเซนเซอร์ I2C และให้โปรแกรมทำงานเป็น service', 0),
  (4, 3, 'ด่าน 3 — กล้องและ OpenCV', 'อ่านภาพจากกล้อง USB ประมวลผลภาพ ตรวจจับการเคลื่อนไหว และสตรีมขึ้นเว็บเบราว์เซอร์', 0),
  (4, 4, 'ด่าน 4 — Edge AI: โปรเจกต์จริง', 'บูตจาก NVMe ตรวจจับวัตถุด้วย YOLO ส่งข้อมูลออกเครือข่าย และสร้างเครื่องนับวัตถุอัจฉริยะ', 0);

INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 1), 1, 'meet-pi5', 'รู้จัก Raspberry Pi 5', 'สเปกสำคัญ และสิ่งที่ทำให้ Pi 5 ต่างจากรุ่นก่อน',
'Raspberry Pi 5 คือคอมพิวเตอร์บอร์ดเดียว (Single Board Computer) ที่รันระบบปฏิบัติการ Linux ได้เต็มรูปแบบ — เปิดเว็บ เขียนโปรแกรม ต่อกล้อง และรันโมเดล AI ขนาดเล็กได้ในบอร์ดขนาดเท่าบัตรเครดิต

## สเปกที่ควรรู้

| รายการ | ค่า |
|---|---|
| ชิปประมวลผล | Broadcom BCM2712 — Arm Cortex-A76 4 คอร์ 2.4 GHz |
| กราฟิก | VideoCore VII |
| หน่วยความจำ | LPDDR4X 1 / 2 / 4 / 8 / 16 GB |
| ชิป I/O | RP1 (ออกแบบโดย Raspberry Pi) ดูแล USB, Ethernet, GPIO, กล้อง |
| การเชื่อมต่อ | USB 3.0 × 2, USB 2.0 × 2, Gigabit Ethernet, Wi-Fi 5, Bluetooth 5.0 |
| ขยาย | PCIe 2.0 × 1 (ต่อ NVMe SSD ผ่าน M.2 HAT), GPIO 40 ขา |
| ไฟเลี้ยง | USB-C 5V 5A (27W) |
| ใหม่ในรุ่นนี้ | ปุ่มเปิด/ปิดเครื่อง, นาฬิกา RTC (ต่อแบตเตอรี่ได้) |

## ต่างจากไมโครคอนโทรลเลอร์อย่างไร

ถ้าเคยเรียนหลักสูตร Pico 2 มาแล้ว — Pico รันโปรแกรมเดียวทันทีที่เปิด ส่วน Pi 5 มีระบบปฏิบัติการ รันหลายโปรแกรมพร้อมกัน มีไฟล์ระบบ ต่อจอ คีย์บอร์ด และอินเทอร์เน็ตได้ แต่ใช้ไฟมากกว่าและต้องปิดเครื่องอย่างถูกวิธี

## เลือกรุ่นหน่วยความจำ

- **4GB** — เรียนรู้ เขียนโปรแกรม งาน IoT และ OpenCV พื้นฐาน
- **8GB ขึ้นไป** — งาน AI ที่โหลดโมเดลหลายตัว หรือใช้เป็นเครื่องเดสก์ท็อป

> ต้องใช้อะแดปเตอร์ USB-C ที่จ่าย **5V 5A** — อะแดปเตอร์มือถือทั่วไป (5V 3A) ใช้ได้ แต่บอร์ดจะจำกัดกระแสพอร์ต USB และอาจลดความเร็วเมื่อทำงานหนัก',
   '[{"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "Raspberry Pi 5 (8GB)", "slug": "raspberry-pi-rpi5-8gb-single"}, {"name": "SHCHV USB-C PD 27W 5.1V 5A", "slug": "pwr-psu-shchv-27w-us"}]', '{"type": "choice", "question": "Raspberry Pi 5 ใช้ชิปประมวลผลรุ่นใด", "options": ["BCM2711", "BCM2712", "RP2350", "RK3588"], "answer": 1}', 10, 3, 5, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 1), 2, 'flash-os', 'ติดตั้ง Raspberry Pi OS', 'เขียน OS ลง microSD ด้วย Raspberry Pi Imager พร้อมตั้งค่าล่วงหน้า',
'เราจะติดตั้ง **Raspberry Pi OS (64-bit)** ซึ่งเป็นระบบปฏิบัติการหลักของ Raspberry Pi และตั้งค่าชื่อเครื่อง ผู้ใช้ Wi-Fi และ SSH ไว้ก่อน จะได้ใช้งานผ่านเครือข่ายได้ทันทีโดยไม่ต้องต่อจอ

## สิ่งที่ต้องมี

- microSD 32 GB ขึ้นไป (Class A1/A2) และเครื่องอ่านการ์ด
- คอมพิวเตอร์ Windows / macOS / Linux

## ขั้นตอน

1. ดาวน์โหลด **Raspberry Pi Imager** จาก https://www.raspberrypi.com/software/
2. เลือก **Device:** Raspberry Pi 5 · **OS:** Raspberry Pi OS (64-bit) · **Storage:** microSD ของคุณ
3. กด **Next** แล้วเลือก **Edit settings** (ตั้งค่า OS ล่วงหน้า)
   - Hostname: เช่น `pi5` (จะเข้าเครื่องด้วยชื่อ `pi5.local`)
   - Username / Password: ตั้งเอง จำไว้ให้ดี
   - Wi-Fi: ชื่อและรหัสผ่าน · Wireless LAN country: **TH**
   - แท็บ **Services**: เปิด **Enable SSH** แบบใช้รหัสผ่าน
4. กด **Save** แล้ว **Yes** เพื่อเขียนลงการ์ด (ข้อมูลเดิมในการ์ดจะถูกลบ)
5. ใส่การ์ดในบอร์ด เสียบไฟ รอประมาณ 1–2 นาทีสำหรับการบูตครั้งแรก

## ตรวจสอบ

ถ้าต่อจอและคีย์บอร์ด เปิด Terminal แล้วพิมพ์ (หรือรอทำผ่าน SSH ในภารกิจถัดไป):

```bash
uname -m
```

คำสั่งนี้บอกสถาปัตยกรรมของระบบ — นำคำตอบไปกรอกในจุดตรวจ

> ระบบ 64-bit จำเป็นสำหรับไลบรารี AI ส่วนใหญ่ (เช่น PyTorch) อย่าเลือก OS แบบ 32-bit',
   '[{"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "SHCHV USB-C PD 27W 5.1V 5A", "slug": "pwr-psu-shchv-27w-us"}]', '{"type": "value", "question": "คำสั่ง uname -m แสดงผลว่าอะไร", "placeholder": "เช่น armv7l", "accept": ["aarch64", "arm64"]}', 20, 3, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 1), 3, 'ssh-update', 'เข้าใช้งานผ่าน SSH และอัปเดตระบบ', 'ควบคุม Pi 5 จากคอมพิวเตอร์อีกเครื่อง และอัปเดตแพ็กเกจให้ทันสมัย',
'SSH คือการเปิด Terminal ของ Pi 5 จากคอมพิวเตอร์อีกเครื่องผ่านเครือข่าย — ใช้งานได้โดยไม่ต้องมีจอ (headless)

## เชื่อมต่อ

บน Windows ใช้ PowerShell · บน macOS/Linux ใช้ Terminal (คอมพิวเตอร์ต้องอยู่ Wi-Fi เดียวกับ Pi)

```bash
ssh ผู้ใช้@pi5.local
```

- ครั้งแรกจะถามยืนยันลายนิ้วมือเครื่อง ให้พิมพ์ `yes`
- ถ้าหา `pi5.local` ไม่เจอ ให้ดู IP ของ Pi จากหน้าจัดการเราเตอร์ แล้วใช้ `ssh ผู้ใช้@192.168.x.x`

## อัปเดตระบบ

```bash
sudo apt update          # ดึงรายการแพ็กเกจล่าสุด
sudo apt full-upgrade -y # ติดตั้งเวอร์ชันใหม่ทั้งหมด
sudo reboot              # รีบูตเมื่ออัปเดตเคอร์เนล/เฟิร์มแวร์
```

- `sudo` = รันคำสั่งด้วยสิทธิ์ผู้ดูแลระบบ
- `apt update` ไม่ได้ติดตั้งอะไร แค่ดึง **รายการ** แพ็กเกจ — ต้องตามด้วย `upgrade` จึงจะติดตั้งจริง

## ตรวจรุ่นบอร์ด

```bash
cat /proc/device-tree/model
```

## ปิดเครื่องอย่างถูกวิธี

```bash
sudo poweroff
```

หรือกดปุ่มเปิด/ปิดบนบอร์ด 1 ครั้ง — อย่าดึงปลั๊กขณะเครื่องทำงาน เพราะไฟล์ในการ์ดอาจเสียหาย',
   '[{"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}]', '{"type": "choice", "question": "คำสั่งใด \"ดึงรายการแพ็กเกจล่าสุด\" โดยยังไม่ติดตั้งอะไร", "options": ["sudo apt full-upgrade", "sudo apt update", "sudo reboot", "sudo apt install"], "answer": 1}', 20, 3, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 1), 4, 'cooling-temp', 'ความร้อนและพัดลมระบายความร้อน', 'วัดอุณหภูมิ CPU ขณะทำงานหนัก และติดตั้ง Active Cooler',
'Pi 5 ทำงานเร็วขึ้นมากจากรุ่นก่อน จึงร้อนขึ้นด้วย — เมื่อ CPU ร้อนถึงประมาณ 85 °C ระบบจะลดความเร็วเองเพื่อป้องกันความเสียหาย (thermal throttling) งาน AI และกล้องจะช้าลงทันที

## ติดตั้ง Active Cooler

1. ปิดเครื่องและถอดปลั๊ก
2. ลอกฟิล์มแผ่นนำความร้อน วางให้ตรงชิป แล้วกดขาสปริงลงรูบนบอร์ด
3. เสียบสายพัดลมที่ช่อง **FAN** (ขั้วเล็ก 4 ขาใกล้พอร์ต USB)

พัดลมควบคุมความเร็วอัตโนมัติตามอุณหภูมิ ไม่ต้องตั้งค่าเพิ่ม

## วัดอุณหภูมิ

```bash
vcgencmd measure_temp
```

## ลองให้ CPU ทำงานหนัก

```bash
sudo apt install -y stress-ng
stress-ng --cpu 4 --timeout 60s &
watch -n 2 vcgencmd measure_temp
```

ดูอุณหภูมิขึ้นระหว่าง 60 วินาที แล้วกด `Ctrl+C` เพื่อออกจาก `watch`

## เปรียบเทียบ

| สภาพ | อุณหภูมิโดยประมาณขณะโหลดเต็ม |
|---|---|
| ไม่มีระบายความร้อน | 80–85 °C (เริ่มลดความเร็ว) |
| Active Cooler | 55–65 °C |',
   '[{"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "Raspberry Pi 5 Active Cooler", "slug": "col-act-rpi-pi5-v1"}, {"name": "Raspberry Pi 5 Box Case Kit-C", "slug": "col-cas-gen-pi5-kitc"}]', '{"type": "range", "question": "อุณหภูมิสูงสุดที่วัดได้ระหว่าง stress-ng (°C)", "placeholder": "เช่น 61.5", "unit": "°C", "min": 25, "max": 95}', 20, 3, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 1), 5, 'level-1-boss', 'ภารกิจบอส: ตรวจสุขภาพไฟเลี้ยงและความร้อน', 'อ่านสถานะ throttling ของบอร์ด เพื่อพิสูจน์ว่าระบบพร้อมทำงานหนัก',
'ก่อนเริ่มงานจริง ต้องแน่ใจว่าบอร์ดไม่เคย **ไฟตก** (undervoltage) หรือ **ร้อนจนลดความเร็ว** — สองปัญหานี้ทำให้โปรแกรมค้างหรือช้าแบบหาสาเหตุยาก

## คำสั่งตรวจสอบ

```bash
vcgencmd get_throttled
```

ผลลัพธ์เป็นเลขฐานสิบหก เช่น `throttled=0x0`

| ค่า (บิต) | ความหมาย |
|---|---|
| `0x0` | ปกติ ไม่เคยเกิดปัญหา |
| บิต 0 (`0x1`) | ไฟตกอยู่ **ขณะนี้** |
| บิต 2 (`0x4`) | กำลังลดความเร็ว **ขณะนี้** |
| บิต 16 (`0x10000`) | **เคย** ไฟตกตั้งแต่เปิดเครื่อง |
| บิต 18 (`0x40000`) | **เคย** ลดความเร็วตั้งแต่เปิดเครื่อง |

## สคริปต์ตรวจสุขภาพ

```bash
nano ~/health.sh
```

```bash
#!/bin/bash
echo "รุ่น: $(tr -d ''\0'' < /proc/device-tree/model)"
echo "อุณหภูมิ: $(vcgencmd measure_temp)"
echo "สถานะ: $(vcgencmd get_throttled)"
echo "หน่วยความจำ:"; free -h | head -2
```

```bash
chmod +x ~/health.sh
~/health.sh
```

ถ้าได้ค่าที่ไม่ใช่ `0x0` ให้ตรวจอะแดปเตอร์ไฟ (ต้อง 5V 5A) สาย USB-C และการระบายความร้อน

ผ่านภารกิจนี้แล้วคุณจบด่าน 1 — ด่าน 2 จะเขียน Python ควบคุมฮาร์ดแวร์ผ่าน GPIO',
   '[{"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "SHCHV USB-C PD 27W 5.1V 5A", "slug": "pwr-psu-shchv-27w-us"}, {"name": "Raspberry Pi 5 Active Cooler", "slug": "col-act-rpi-pi5-v1"}]', '{"type": "choice", "question": "vcgencmd get_throttled แสดง throttled=0x0 หมายความว่าอย่างไร", "options": ["ไฟตกอยู่ขณะนี้", "ไม่เคยไฟตกหรือลดความเร็วตั้งแต่เปิดเครื่อง", "พัดลมไม่ทำงาน", "ต้องอัปเดตเฟิร์มแวร์"], "answer": 1}', 30, 5, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 2), 1, 'python-venv', 'Python virtual environment', 'ติดตั้งไลบรารี Python อย่างถูกวิธีบน Raspberry Pi OS รุ่นใหม่',
'Raspberry Pi OS รุ่นใหม่ (Bookworm) **ไม่ให้** `pip install` ลงระบบโดยตรง จะขึ้น error `externally-managed-environment` เพื่อป้องกันไลบรารีชนกับแพ็กเกจของระบบ วิธีที่ถูกคือสร้าง **virtual environment** แยกต่อโปรเจกต์

## สร้างและเปิดใช้

```bash
sudo apt install -y python3-venv python3-opencv
python3 -m venv --system-site-packages ~/venv
source ~/venv/bin/activate
python -V
```

- `--system-site-packages` ให้ venv มองเห็นแพ็กเกจที่ติดตั้งผ่าน `apt` ด้วย (เช่น OpenCV ที่ปรับแต่งสำหรับ Pi แล้ว)
- เมื่อเปิดใช้แล้ว หน้าบรรทัดคำสั่งจะมี `(venv)` นำหน้า

## ติดตั้งไลบรารีใน venv

```bash
pip install smbus2 flask requests
```

## เปิดใช้ทุกครั้งที่เข้าเครื่อง

```bash
echo ''source ~/venv/bin/activate'' >> ~/.bashrc
```

## ทดสอบ

```bash
python -c "import cv2, smbus2, flask; print(''พร้อม'', cv2.__version__)"
```

> ออกจาก venv ด้วยคำสั่ง `deactivate`',
   '[{"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}]', '{"type": "choice", "question": "เมื่อ pip install แล้วขึ้น externally-managed-environment ควรทำอย่างไร", "options": ["ใช้ sudo pip install", "สร้างและเปิดใช้ virtual environment แล้วติดตั้งในนั้น", "ลบ Python ออกแล้วติดตั้งใหม่", "ติดตั้ง OS แบบ 32-bit"], "answer": 1}', 20, 5, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 2), 2, 'gpio-gpiozero', 'ควบคุม GPIO ด้วย gpiozero', 'ต่อโมดูลไฟจราจรกับขา GPIO แล้วสั่งไฟด้วย Python',
'GPIO 40 ขาของ Pi 5 ใช้ระดับสัญญาณ **3.3 V** เหมือน Pico — บน Pi 5 ใช้ไลบรารี **gpiozero** (มากับระบบแล้ว) ส่วน `RPi.GPIO` แบบเดิม **ใช้กับ Pi 5 ไม่ได้** เพราะ GPIO ย้ายไปอยู่ในชิป RP1

## ต่อสาย (ใช้หมายเลข GPIO ไม่ใช่เลขขา)

| โมดูลไฟจราจร | Pi 5 |
|---|---|
| R | GPIO17 (ขา 11) |
| Y | GPIO27 (ขา 13) |
| G | GPIO22 (ขา 15) |
| GND | GND (ขา 9) |

> ปิดเครื่องก่อนต่อสายทุกครั้ง และห้ามต่อขาใดเข้า 5V โดยตรง

## โค้ด

```python
from gpiozero import LED
from time import sleep

red, yellow, green = LED(17), LED(27), LED(22)

def show(r, y, g):
    red.value, yellow.value, green.value = r, y, g

while True:
    show(0, 0, 1); sleep(3)   # เขียว
    show(0, 1, 0); sleep(1)   # เหลือง
    show(1, 0, 0); sleep(3)   # แดง
```

บันทึกเป็น `~/traffic.py` แล้วรัน `python ~/traffic.py` · หยุดด้วย `Ctrl+C`

## ดูผังขา

```bash
pinout
```',
   '[{"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}]', '{"type": "choice", "question": "ไลบรารีใดใช้ควบคุม GPIO บน Raspberry Pi 5 ได้", "options": ["RPi.GPIO", "gpiozero", "machine.Pin", "Arduino.h"], "answer": 1}', 20, 6, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 2), 3, 'i2c-bmp280', 'อ่านเซนเซอร์ BMP280 ผ่าน I2C', 'เปิดใช้ I2C สแกนหาอุปกรณ์ และอ่านอุณหภูมิ/ความกดอากาศด้วย smbus2',
'เปิดบัส I2C แล้วอ่าน BMP280 — สูตรคำนวณเหมือนหลักสูตร Pico 2 แต่ใช้ไลบรารี `smbus2` แทน

## ต่อสาย

| BMP280 | Pi 5 |
|---|---|
| VCC | 3.3V (ขา 1) |
| GND | GND (ขา 6) |
| SDA | GPIO2 / SDA (ขา 3) |
| SCL | GPIO3 / SCL (ขา 5) |

## เปิด I2C และสแกน

```bash
sudo raspi-config nonint do_i2c 0   # 0 = เปิด
sudo apt install -y i2c-tools
i2cdetect -y 1
```

ตารางจะแสดงที่อยู่ของอุปกรณ์ที่พบ (เลขฐานสิบหก) — จดไว้

## อ่านค่า

```python
import struct, time
from smbus2 import SMBus

ADDR = 0x76          # เปลี่ยนเป็น 0x77 ถ้า i2cdetect แสดง 77
bus = SMBus(1)
cal = bytes(bus.read_i2c_block_data(ADDR, 0x88, 24))
T1, T2, T3, P1, P2, P3, P4, P5, P6, P7, P8, P9 = struct.unpack(''<HhhHhhhhhhhh'', cal)
bus.write_byte_data(ADDR, 0xF4, 0x27)   # วัดต่อเนื่อง

def read():
    d = bus.read_i2c_block_data(ADDR, 0xF7, 6)
    adc_p = (d[0] << 12) | (d[1] << 4) | (d[2] >> 4)
    adc_t = (d[3] << 12) | (d[4] << 4) | (d[5] >> 4)
    v1 = (adc_t / 16384 - T1 / 1024) * T2
    v2 = (adc_t / 131072 - T1 / 8192) ** 2 * T3
    t_fine = v1 + v2
    v1 = t_fine / 2 - 64000
    v2 = v1 * v1 * P6 / 32768 + v1 * P5 * 2
    v2 = v2 / 4 + P4 * 65536
    v1 = (P3 * v1 * v1 / 524288 + P2 * v1) / 524288
    v1 = (1 + v1 / 32768) * P1
    p = (1048576 - adc_p - v2 / 4096) * 6250 / v1
    p += (P9 * p * p / 2147483648 + p * P8 / 32768 + P7) / 16
    return t_fine / 5120, p / 100

while True:
    t, p = read()
    print(f"{t:.1f} °C  {p:.1f} hPa")
    time.sleep(1)
```',
   '[{"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "Keyestudio BMP280 (KS0405)", "slug": "keyestudio-ks0405"}]', '{"type": "value", "question": "i2cdetect -y 1 พบ BMP280 ที่อยู่ใด (ฐานสิบหก)", "placeholder": "เช่น 3c", "accept": ["76", "77", "0x76", "0x77"]}', 20, 6, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 2), 4, 'systemd-service', 'ให้โปรแกรมทำงานเองด้วย systemd', 'รันสคริปต์ Python อัตโนมัติเมื่อเปิดเครื่อง และดู log',
'โปรแกรมที่รันจาก SSH จะหยุดเมื่อปิดหน้าต่าง — งานจริงต้องรันเป็น **service** ของ systemd ให้เริ่มเองเมื่อบูต และเริ่มใหม่เองเมื่อล่ม

## สร้างไฟล์ service

```bash
sudo nano /etc/systemd/system/traffic.service
```

```ini
[Unit]
Description=Traffic light demo
After=network-online.target

[Service]
User=ผู้ใช้ของคุณ
ExecStart=/home/ผู้ใช้ของคุณ/venv/bin/python /home/ผู้ใช้ของคุณ/traffic.py
Restart=on-failure
Environment=PYTHONUNBUFFERED=1

[Install]
WantedBy=multi-user.target
```

## เปิดใช้

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now traffic.service
systemctl status traffic.service
```

## ดู log

```bash
journalctl -u traffic.service -f
```

`-f` = ติดตามบรรทัดใหม่แบบสด (กด `Ctrl+C` เพื่อออก) — ข้อความจาก `print()` จะแสดงที่นี่

## หยุด / ปิดการเริ่มอัตโนมัติ

```bash
sudo systemctl stop traffic.service
sudo systemctl disable traffic.service
```',
   '[{"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}]', '{"type": "choice", "question": "คำสั่งใดดู log ของ service ชื่อ traffic.service แบบสด", "options": ["systemctl log traffic", "journalctl -u traffic.service -f", "cat /var/log/traffic", "tail traffic.py"], "answer": 1}', 20, 6, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 2), 5, 'level-2-boss', 'ภารกิจบอส: สถานีบันทึกอากาศ', 'รวม BMP280 อุณหภูมิ CPU และไฟสถานะ เป็น service บันทึกข้อมูลทุกนาที',
'สร้างสถานีบันทึกอากาศที่ทำงานตลอด 24 ชั่วโมง

- อ่านอุณหภูมิ/ความกดอากาศจาก BMP280 และอุณหภูมิ CPU ทุก 60 วินาที
- บันทึกลง `~/weather.csv`
- ไฟ **เขียว** = ปกติ · **เหลือง** = CPU เกิน 70 °C · **แดง** = อ่านเซนเซอร์ไม่ได้

## โค้ดตั้งต้น (`~/weather.py`)

```python
import csv, time, subprocess
from datetime import datetime
from pathlib import Path
from gpiozero import LED
from bmp280 import read      # บันทึกโค้ดภารกิจที่แล้วเป็น ~/bmp280.py (ลบ while True ท้ายไฟล์)

red, yellow, green = LED(17), LED(27), LED(22)
LOG = Path.home() / "weather.csv"

def cpu_temp():
    out = subprocess.run(["vcgencmd", "measure_temp"], capture_output=True, text=True).stdout
    return float(out.split("=")[1].split("''")[0])

def show(r, y, g):
    red.value, yellow.value, green.value = r, y, g

while True:
    cpu = cpu_temp()
    try:
        t, p = read()
        show(0, 1 if cpu > 70 else 0, 0 if cpu > 70 else 1)
    except OSError:
        t = p = None
        show(1, 0, 0)
    new = not LOG.exists()
    with LOG.open("a", newline="") as f:
        w = csv.writer(f)
        if new:
            w.writerow(["time", "temp_c", "pressure_hpa", "cpu_c"])
        w.writerow([datetime.now().isoformat(timespec="seconds"), t and round(t, 1), p and round(p, 1), cpu])
    time.sleep(60)
```

## ขั้นตอน

1. ปรับ `~/bmp280.py` ให้เหลือเฉพาะฟังก์ชัน `read()` (ลบลูป `while True`)
2. ทดสอบ `python ~/weather.py`
3. สร้าง `weather.service` ตามภารกิจที่แล้ว เปลี่ยน `ExecStart` เป็น `weather.py` และ `WorkingDirectory=/home/ผู้ใช้ของคุณ`
4. ดูข้อมูล: `tail -f ~/weather.csv`

ผ่านภารกิจนี้แล้วคุณจบด่าน 2 — ด่าน 3 จะใช้กล้องและ OpenCV',
   '[{"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "Keyestudio BMP280 (KS0405)", "slug": "keyestudio-ks0405"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}]', '{"type": "choice", "question": "ในโค้ดตั้งต้น ถ้าอ่าน BMP280 ไม่ได้ (OSError) ไฟดวงใดติด", "options": ["เขียว", "เหลือง", "แดง", "ดับทุกดวง"], "answer": 2}', 30, 11, 30, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 3), 1, 'usb-camera', 'อ่านภาพจากกล้อง USB', 'ตรวจหากล้อง และจับภาพด้วย OpenCV',
'กล้อง USB ส่วนใหญ่ใช้มาตรฐาน **UVC** — เสียบแล้วใช้ได้ทันทีโดยไม่ต้องลงไดรเวอร์

## ตรวจหากล้อง

```bash
sudo apt install -y v4l-utils
v4l2-ctl --list-devices
```

กล้อง USB มักอยู่ที่ `/dev/video0` (Pi 5 มีอุปกรณ์ video ภายในหลายตัว ให้ดูชื่อกล้องในรายการ)

## จับภาพ 1 เฟรม

```python
import cv2

cap = cv2.VideoCapture(0)              # เปลี่ยนเลขถ้ากล้องอยู่ /dev/videoN อื่น
cap.set(cv2.CAP_PROP_FRAME_WIDTH, 640)
cap.set(cv2.CAP_PROP_FRAME_HEIGHT, 480)
ok, frame = cap.read()
cap.release()
if not ok:
    raise SystemExit("อ่านภาพไม่ได้ — ตรวจหมายเลขกล้อง")
print("ขนาดภาพ:", frame.shape)      # (สูง, กว้าง, ช่องสี)
cv2.imwrite("snap.jpg", frame)
```

ดูภาพที่ได้: คัดลอกมาที่คอมพิวเตอร์ด้วย `scp ผู้ใช้@pi5.local:~/snap.jpg .`

## ทำความเข้าใจ

- `cap.read()` คืนค่า **2 ตัว** — `ok` (อ่านสำเร็จหรือไม่) และ `frame` (ภาพเป็น NumPy array)
- OpenCV เก็บสีเรียงเป็น **BGR** ไม่ใช่ RGB',
   '[{"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "กล้อง USB Supereyes Y002", "slug": "supereyes-y002"}]', '{"type": "choice", "question": "cap.read() ของ OpenCV คืนค่าอะไร", "options": ["ภาพอย่างเดียว", "(ok, frame) — สถานะการอ่าน และภาพ", "ชื่อไฟล์ภาพ", "ความละเอียดของกล้อง"], "answer": 1}', 20, 11, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 3), 2, 'opencv-processing', 'ประมวลผลภาพด้วย OpenCV', 'แปลงเป็นภาพขาวดำ เบลอ และหาขอบวัตถุด้วย Canny',
'ขั้นตอนพื้นฐานของงาน Computer Vision ส่วนใหญ่: **ลดสี → ลดสัญญาณรบกวน → หาลักษณะเด่น**

## โค้ด

```python
import cv2

frame = cv2.imread("snap.jpg")
gray = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)     # 3 ช่องสี → 1 ช่อง
blur = cv2.GaussianBlur(gray, (5, 5), 0)          # ลดจุดรบกวน
edges = cv2.Canny(blur, 50, 150)                  # หาขอบ
cv2.imwrite("gray.jpg", gray)
cv2.imwrite("edges.jpg", edges)
print("พิกเซลขอบ:", int((edges > 0).sum()))
```

## ทำความเข้าใจ

- **Grayscale** — ลดข้อมูลลง 3 เท่า ประมวลผลเร็วขึ้น เพียงพอสำหรับงานหาขอบ/การเคลื่อนไหว
- **GaussianBlur (5, 5)** — ขนาดหน้าต่างต้องเป็นเลขคี่ ยิ่งใหญ่ยิ่งเบลอ
- **Canny(50, 150)** — เกณฑ์ต่ำ/สูง: ค่าเกรเดียนต์สูงกว่า 150 เป็นขอบแน่นอน ต่ำกว่า 50 ไม่ใช่ขอบ

## ลองเล่น

เปลี่ยนเกณฑ์ Canny เป็น (100, 200) แล้วดูว่าจำนวนพิกเซลขอบเพิ่มหรือลด',
   '[{"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "กล้อง USB Supereyes Y002", "slug": "supereyes-y002"}]', '{"type": "choice", "question": "ถ้าเพิ่มเกณฑ์ของ Canny จาก (50, 150) เป็น (100, 200) โดยทั่วไปจำนวนขอบที่พบจะเป็นอย่างไร", "options": ["เพิ่มขึ้น", "ลดลง", "เท่าเดิม", "โปรแกรม error"], "answer": 1}', 20, 11, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 3), 3, 'motion-detect', 'ตรวจจับการเคลื่อนไหว', 'เปรียบเทียบเฟรมต่อเนื่องเพื่อหาว่ามีอะไรขยับ',
'วิธีตรวจจับการเคลื่อนไหวที่ง่ายและเร็วที่สุดคือ **ลบภาพ 2 เฟรมติดกัน** — บริเวณที่ไม่ขยับจะได้ค่าใกล้ 0 บริเวณที่ขยับจะมีค่ามาก

## โค้ด

```python
import cv2, time

cap = cv2.VideoCapture(0)
cap.set(cv2.CAP_PROP_FRAME_WIDTH, 640)
cap.set(cv2.CAP_PROP_FRAME_HEIGHT, 480)

def prep(f):
    return cv2.GaussianBlur(cv2.cvtColor(f, cv2.COLOR_BGR2GRAY), (21, 21), 0)

ok, f = cap.read()
prev = prep(f)
while True:
    ok, f = cap.read()
    if not ok:
        break
    cur = prep(f)
    diff = cv2.absdiff(prev, cur)
    _, mask = cv2.threshold(diff, 25, 255, cv2.THRESH_BINARY)
    changed = cv2.countNonZero(mask) / mask.size * 100
    if changed > 1.0:
        print(f"{time.strftime(''%H:%M:%S'')} เคลื่อนไหว {changed:.1f}% ของภาพ")
    prev = cur
```

## ทำความเข้าใจ

- `absdiff` — ผลต่างสัมบูรณ์ของแต่ละพิกเซล
- `threshold(diff, 25, …)` — พิกเซลที่ต่างกันเกิน 25 ถือว่าเปลี่ยน (ตัดสัญญาณรบกวนเล็กน้อยของกล้อง)
- `changed > 1.0` — เปลี่ยนเกิน 1% ของภาพจึงนับว่าเคลื่อนไหว ปรับตามสภาพแสงและระยะ',
   '[{"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "กล้อง USB Supereyes Y002", "slug": "supereyes-y002"}]', '{"type": "choice", "question": "ถ้าระบบแจ้งเคลื่อนไหวบ่อยเกินไปเพราะแสงกะพริบเล็กน้อย ควรปรับอย่างไร", "options": ["ลดค่า threshold จาก 25 เป็น 5", "เพิ่มค่า threshold หรือเพิ่มเกณฑ์เปอร์เซ็นต์ที่เปลี่ยน", "ลบ GaussianBlur ออก", "ลดขนาดภาพเป็น 32×32"], "answer": 1}', 20, 11, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 3), 4, 'web-stream', 'สตรีมภาพขึ้นเว็บเบราว์เซอร์', 'ใช้ Flask ส่งภาพจากกล้องแบบ MJPEG ดูได้จากมือถือในวง Wi-Fi เดียวกัน',
'เปลี่ยน Pi 5 เป็นกล้องวงจรปิดขนาดเล็ก — ดูภาพสดจากเบราว์เซอร์ใดก็ได้ในเครือข่ายเดียวกัน

## โค้ด (`~/stream.py`)

```python
import cv2
from flask import Flask, Response

app = Flask(__name__)
cap = cv2.VideoCapture(0)
cap.set(cv2.CAP_PROP_FRAME_WIDTH, 640)
cap.set(cv2.CAP_PROP_FRAME_HEIGHT, 480)

def frames():
    while True:
        ok, frame = cap.read()
        if not ok:
            continue
        ok, jpg = cv2.imencode(".jpg", frame, [cv2.IMWRITE_JPEG_QUALITY, 70])
        yield b"--frame\r\nContent-Type: image/jpeg\r\n\r\n" + jpg.tobytes() + b"\r\n"

@app.route("/")
def index():
    return ''<h1>Pi 5 Camera</h1><img src="/video" width="640">''

@app.route("/video")
def video():
    return Response(frames(), mimetype="multipart/x-mixed-replace; boundary=frame")

app.run(host="0.0.0.0", port=8000, threaded=True)
```

```bash
python ~/stream.py
```

เปิดเบราว์เซอร์ที่ `http://pi5.local:8000`

## ทำความเข้าใจ

- **MJPEG** = ส่งภาพ JPEG ต่อกันไปเรื่อย ๆ ในการตอบกลับครั้งเดียว — เบราว์เซอร์แสดงเป็นวิดีโอได้เลยโดยไม่ต้องมีปลั๊กอิน
- `host="0.0.0.0"` = รับการเชื่อมต่อจากเครื่องอื่นในเครือข่าย (ค่าเริ่มต้นรับเฉพาะเครื่องตัวเอง)

> อย่าเปิดพอร์ตนี้ออกอินเทอร์เน็ตโดยตรง — ไม่มีการล็อกอิน ใครเข้าถึงได้ก็ดูภาพได้',
   '[{"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "กล้อง USB Supereyes Y002", "slug": "supereyes-y002"}]', '{"type": "choice", "question": "ทำไมต้องใช้ host=\"0.0.0.0\" ใน app.run()", "options": ["ให้ทำงานเร็วขึ้น", "ให้เครื่องอื่นในเครือข่ายเชื่อมต่อได้", "ให้ใช้ HTTPS", "ให้บันทึกวิดีโอลงไฟล์"], "answer": 1}', 20, 12, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 3), 5, 'level-3-boss', 'ภารกิจบอส: กล้องจับความเคลื่อนไหวพร้อมไฟเตือน', 'เมื่อมีการเคลื่อนไหว ไฟแดงติดและบันทึกภาพพร้อมเวลา',
'รวมกล้อง การตรวจจับการเคลื่อนไหว และ GPIO

- ปกติไฟ **เขียว**
- พบการเคลื่อนไหว → ไฟ **แดง** 3 วินาที และบันทึกภาพไว้ใน `~/captures/` ชื่อไฟล์เป็นวันเวลา
- บันทึกภาพได้ไม่เกิน 1 ภาพต่อ 5 วินาที (กันไฟล์ล้น)

## โค้ดตั้งต้น

```python
import cv2, time
from datetime import datetime
from pathlib import Path
from gpiozero import LED

red, green = LED(17), LED(22)
OUT = Path.home() / "captures"
OUT.mkdir(exist_ok=True)
cap = cv2.VideoCapture(0)
cap.set(cv2.CAP_PROP_FRAME_WIDTH, 640)
cap.set(cv2.CAP_PROP_FRAME_HEIGHT, 480)

def prep(f):
    return cv2.GaussianBlur(cv2.cvtColor(f, cv2.COLOR_BGR2GRAY), (21, 21), 0)

ok, f = cap.read()
prev = prep(f)
last_save = 0
alert_until = 0
while True:
    ok, f = cap.read()
    if not ok:
        continue
    cur = prep(f)
    _, mask = cv2.threshold(cv2.absdiff(prev, cur), 25, 255, cv2.THRESH_BINARY)
    prev = cur
    now = time.time()
    if cv2.countNonZero(mask) / mask.size > 0.01:
        alert_until = now + 3
        if now - last_save > 5:
            name = OUT / f"{datetime.now():%Y%m%d-%H%M%S}.jpg"
            cv2.imwrite(str(name), f)
            last_save = now
            print("บันทึก", name)
    alerting = now < alert_until
    red.value, green.value = alerting, not alerting
```

## ภารกิจเสริม (ไม่บังคับ)

- ทำเป็น service ตามด่าน 2
- ลบภาพที่เก่ากว่า 7 วันอัตโนมัติ

ผ่านภารกิจนี้แล้วคุณจบด่าน 3 — ด่านสุดท้ายจะใช้ AI ตรวจจับวัตถุ',
   '[{"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "กล้อง USB Supereyes Y002", "slug": "supereyes-y002"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}]', '{"type": "choice", "question": "ในโค้ดตั้งต้น ถ้ามีการเคลื่อนไหวต่อเนื่อง 20 วินาที จะบันทึกภาพได้ประมาณกี่ภาพ", "options": ["1 ภาพ", "ประมาณ 4 ภาพ", "20 ภาพ", "ทุกเฟรม"], "answer": 1}', 30, 23, 30, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 4), 1, 'nvme-boot', 'บูตจาก NVMe SSD', 'ต่อ NVMe ผ่าน PCIe เพื่อความเร็วอ่านเขียนที่สูงกว่า microSD หลายเท่า',
'งาน AI โหลดโมเดลและบันทึกภาพจำนวนมาก — microSD ช้าและสึกเร็ว Pi 5 มีช่อง **PCIe** ให้ต่อ NVMe SSD ผ่านบอร์ด **M.2 HAT** (ต้องมี HAT สำหรับ Pi 5 แยกต่างหาก)

## ติดตั้ง

1. ปิดเครื่อง ต่อสายแพ PCIe จาก HAT เข้าช่อง **PCIe** บน Pi 5 (ด้านขอบบอร์ด)
2. ใส่ NVMe SSD ลงช่อง M.2 บน HAT แล้วยึดสกรู
3. เปิดเครื่อง ตรวจว่าเห็น SSD:

```bash
lsblk
```

ควรเห็น `nvme0n1`

## เปิด PCIe Gen 3 (เร็วขึ้นประมาณ 2 เท่า)

```bash
sudo nano /boot/firmware/config.txt
```

เพิ่มบรรทัดท้ายไฟล์:

```ini
dtparam=pciex1_gen=3
```

> Gen 3 ไม่ได้รับรองอย่างเป็นทางการ — ถ้าระบบไม่เสถียรให้ลบบรรทัดนี้ออก

## ย้ายระบบไป NVMe

1. เปิด **Raspberry Pi Imager** บน Pi 5 (หรือใช้เมนู Accessories → SD Card Copier) เขียน Raspberry Pi OS ลง NVMe
2. ตั้งลำดับการบูตให้ลอง NVMe ก่อน:

```bash
sudo rpi-eeprom-config --edit
```

ตั้งค่า `BOOT_ORDER=0xf416` (6 = NVMe, 1 = microSD, 4 = USB)

3. ถอด microSD แล้วรีบูต

## วัดความเร็ว

```bash
sudo apt install -y hdparm
sudo hdparm -t /dev/nvme0n1
```',
   '[{"name": "Raspberry Pi 5 (8GB)", "slug": "raspberry-pi-rpi5-8gb-single"}, {"name": "Lexar NM620 NVMe 512GB", "slug": "stg-nvm-lex-nm620-512gb"}, {"name": "Raspberry Pi 5 Active Cooler", "slug": "col-act-rpi-pi5-v1"}]', '{"type": "choice", "question": "บรรทัดใดใน /boot/firmware/config.txt เปิดใช้ PCIe Gen 3", "options": ["enable_uart=1", "dtparam=pciex1_gen=3", "arm_freq=3000", "dtoverlay=nvme"], "answer": 1}', 20, 27, 30, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 4), 2, 'yolo-detect', 'ตรวจจับวัตถุด้วย YOLO', 'รันโมเดล YOLO ขนาดเล็กบน CPU ของ Pi 5 และวัดความเร็ว (FPS)',
'YOLO เป็นโมเดลตรวจจับวัตถุที่บอกได้ทั้ง **ชนิด** และ **ตำแหน่ง** ของวัตถุในภาพ — รุ่นขนาดเล็ก (nano) รันบน CPU ของ Pi 5 ได้

## ติดตั้ง (ใน venv — ใช้เวลาหลายนาที ดาวน์โหลดหลายร้อย MB)

```bash
source ~/venv/bin/activate
pip install ultralytics
```

## ทดสอบกับกล้อง

```python
import cv2, time
from ultralytics import YOLO

model = YOLO("yolo11n.pt")         # ดาวน์โหลดอัตโนมัติครั้งแรก
cap = cv2.VideoCapture(0)
cap.set(cv2.CAP_PROP_FRAME_WIDTH, 640)
cap.set(cv2.CAP_PROP_FRAME_HEIGHT, 480)

n, t0 = 0, time.time()
while n < 50:
    ok, frame = cap.read()
    if not ok:
        continue
    r = model(frame, imgsz=320, verbose=False)[0]
    names = [model.names[int(c)] for c in r.boxes.cls]
    print(names)
    n += 1
print(f"FPS เฉลี่ย: {n / (time.time() - t0):.1f}")
```

## เร็วขึ้นด้วย NCNN

ส่งออกโมเดลเป็นรูปแบบ NCNN ที่ปรับแต่งสำหรับ CPU ARM:

```python
from ultralytics import YOLO
YOLO("yolo11n.pt").export(format="ncnn", imgsz=320)
```

แล้วเปลี่ยนเป็น `model = YOLO("yolo11n_ncnn_model")` — ความเร็วมักเพิ่มขึ้นชัดเจน

## ทำความเข้าใจ

- `imgsz=320` — ย่อภาพก่อนเข้าโมเดล เร็วขึ้นแต่วัตถุเล็กอาจหาไม่เจอ
- `r.boxes.cls` — ชนิดวัตถุ (เลข) · `r.boxes.conf` — ความมั่นใจ · `r.boxes.xyxy` — กรอบตำแหน่ง',
   '[{"name": "Raspberry Pi 5 (8GB)", "slug": "raspberry-pi-rpi5-8gb-single"}, {"name": "กล้อง USB Supereyes Y002", "slug": "supereyes-y002"}, {"name": "Raspberry Pi 5 Active Cooler", "slug": "col-act-rpi-pi5-v1"}]', '{"type": "range", "question": "FPS เฉลี่ยที่วัดได้บน Pi 5 ของคุณ", "placeholder": "เช่น 4.2", "unit": "FPS", "min": 0.2, "max": 120}', 20, 27, 40, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 4), 3, 'send-data', 'ส่งผลตรวจจับออกเครือข่าย', 'ส่งข้อมูล JSON ไปยังระบบอื่นผ่าน HTTP พร้อมรับมือเครือข่ายขัดข้อง',
'อุปกรณ์ Edge ที่ดีต้องส่ง **ข้อมูลสรุป** (ไม่ใช่วิดีโอ) ขึ้นระบบกลาง — ประหยัดเน็ตและรักษาความเป็นส่วนตัว

## ทดลองกับปลายทางทดสอบ

ใช้ https://httpbin.org/post ซึ่งตอบกลับข้อมูลที่เราส่งไป

```python
import requests, time, json
from datetime import datetime
from pathlib import Path

URL = "https://httpbin.org/post"
QUEUE = Path.home() / "queue.jsonl"      # เก็บไว้ก่อนเมื่อส่งไม่สำเร็จ

def send(payload):
    try:
        r = requests.post(URL, json=payload, timeout=10)
        r.raise_for_status()
        return True
    except requests.RequestException as e:
        print("ส่งไม่สำเร็จ:", e)
        return False

def report(counts):
    payload = {"device": "pi5", "time": datetime.now().isoformat(timespec="seconds"), "counts": counts}
    if not send(payload):
        with QUEUE.open("a") as f:
            f.write(json.dumps(payload) + "\n")

report({"person": 2, "car": 1})
```

## ส่งข้อมูลที่ค้าง

```python
def flush():
    if not QUEUE.exists():
        return
    pending = [json.loads(l) for l in QUEUE.read_text().splitlines() if l.strip()]
    left = [p for p in pending if not send(p)]
    QUEUE.write_text("".join(json.dumps(p) + "\n" for p in left))
```

เรียก `flush()` ก่อน `report()` ทุกรอบ — ข้อมูลไม่หายแม้เน็ตหลุด

> งานจริงควรมีรหัสยืนยันตัวตน (API key) ส่งใน header และใช้ HTTPS เสมอ',
   '[{"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}]', '{"type": "choice", "question": "ถ้าส่งข้อมูลไม่สำเร็จ โค้ดตัวอย่างทำอย่างไร", "options": ["ทิ้งข้อมูล", "บันทึกลงไฟล์ queue.jsonl แล้วส่งใหม่ภายหลัง", "หยุดโปรแกรม", "รีบูตเครื่อง"], "answer": 1}', 20, 27, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (4, (SELECT id FROM lms_levels WHERE course_id = 4 AND order_index = 4), 4, 'smart-counter-boss', 'ภารกิจบอส: เครื่องนับวัตถุอัจฉริยะ', 'นับคน/รถด้วย YOLO แสดงสถานะด้วยไฟ บันทึก CSV ส่งข้อมูลทุก 5 นาที และทำงานเองเมื่อเปิดเครื่อง',
'ภารกิจสุดท้าย — รวมทุกอย่างเป็นอุปกรณ์ Edge AI ที่ใช้งานได้จริง

- ตรวจจับวัตถุด้วย YOLO (เลือกชนิดที่นับ เช่น `person`)
- ไฟ **เขียว** = ไม่มีวัตถุ · **เหลือง** = 1–3 · **แดง** = มากกว่า 3 (หนาแน่น)
- บันทึกจำนวนลง `~/counts.csv` ทุกนาที และส่งสรุปทุก 5 นาที (ใช้ `report()`/`flush()` จากภารกิจที่แล้ว)
- รันเป็น systemd service เริ่มเองเมื่อเปิดเครื่อง

## โค้ดตั้งต้น

```python
import cv2, csv, time
from datetime import datetime
from pathlib import Path
from gpiozero import LED
from ultralytics import YOLO
from sender import report, flush       # บันทึกโค้ดภารกิจที่แล้วเป็น ~/sender.py

TARGET = "person"
red, yellow, green = LED(17), LED(27), LED(22)
model = YOLO("yolo11n_ncnn_model")
cap = cv2.VideoCapture(0)
cap.set(cv2.CAP_PROP_FRAME_WIDTH, 640)
cap.set(cv2.CAP_PROP_FRAME_HEIGHT, 480)
LOG = Path.home() / "counts.csv"

def show(r, y, g):
    red.value, yellow.value, green.value = r, y, g

peak, last_log, last_send = 0, time.time(), time.time()
while True:
    ok, frame = cap.read()
    if not ok:
        continue
    r = model(frame, imgsz=320, verbose=False)[0]
    n = sum(1 for c, conf in zip(r.boxes.cls, r.boxes.conf) if model.names[int(c)] == TARGET and conf > 0.5)
    show(n > 3, 1 <= n <= 3, n == 0)
    peak = max(peak, n)
    now = time.time()
    if now - last_log >= 60:
        with LOG.open("a", newline="") as f:
            csv.writer(f).writerow([datetime.now().isoformat(timespec="seconds"), peak])
        last_log, peak = now, 0
    if now - last_send >= 300:
        flush()
        report({TARGET: n})
        last_send = now
```

## ขั้นตอน

1. ส่งออกโมเดล NCNN ตามภารกิจตรวจจับวัตถุ
2. ทดสอบ `python ~/counter.py` ให้คนเดินผ่านกล้อง
3. สร้าง `counter.service` (ตั้ง `WorkingDirectory` เป็นโฟลเดอร์ที่มี `sender.py` และโมเดล)
4. ปล่อยทิ้งไว้ 1 วัน แล้วดู `counts.csv` — ช่วงเวลาใดมีคนมากที่สุด

ผ่านภารกิจนี้แล้วคุณจบหลักสูตร Raspberry Pi 5 🎉 รับโบนัสจบหลักสูตร',
   '[{"name": "Raspberry Pi 5 (8GB)", "slug": "raspberry-pi-rpi5-8gb-single"}, {"name": "กล้อง USB Supereyes Y002", "slug": "supereyes-y002"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Lexar NM620 NVMe 512GB", "slug": "stg-nvm-lex-nm620-512gb"}]', '{"type": "choice", "question": "ถ้า YOLO พบคน 2 คน (ความมั่นใจเกิน 0.5) ไฟดวงใดจะติด", "options": ["เขียว", "เหลือง", "แดง", "ดับทุกดวง"], "answer": 1}', 40, 55, 45, 'published');
