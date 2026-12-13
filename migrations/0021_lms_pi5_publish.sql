-- LMS — ปรับปรุงเนื้อหาแล็บ Raspberry Pi 5 (course id 4) แล้วเปิดใช้งาน (published) ตามที่เจ้าของสั่ง 13 ธ.ค. 2569
-- แก้จากเนื้อหาบนเว็บ ณ วันที่สร้าง (meet-pi5, flash-os, ssh-update, cooling-temp, level-1-boss, python-venv, gpio-gpiozero, systemd-service, web-stream, nvme-boot, send-data)
-- สร้างจาก scratchpad gen_0021.py · apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0021_lms_pi5_publish.sql

UPDATE lms_missions SET body_md = 'Raspberry Pi 5 คือคอมพิวเตอร์บอร์ดเดียว (Single Board Computer) ที่รันระบบปฏิบัติการ Linux ได้เต็มรูปแบบ — เปิดเว็บ เขียนโปรแกรม ต่อกล้อง และรันโมเดล AI ขนาดเล็กได้ในบอร์ดขนาดเท่าบัตรเครดิต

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

ถ้าเคยเล่นแล็บ Pico 2 มาแล้ว — Pico รันโปรแกรมเดียวทันทีที่เปิด ส่วน Pi 5 มีระบบปฏิบัติการ รันหลายโปรแกรมพร้อมกัน มีไฟล์ระบบ ต่อจอ คีย์บอร์ด และอินเทอร์เน็ตได้ แต่ใช้ไฟมากกว่าและต้องปิดเครื่องอย่างถูกวิธี

## อุปกรณ์ที่ใช้ในแล็บนี้

| ด่าน | อุปกรณ์ |
|---|---|
| ทุกด่าน | Raspberry Pi 5 · อะแดปเตอร์ USB-C 27W (5V 5A) · microSD 32 GB ขึ้นไป |
| 1 | Active Cooler (แนะนำมาก — งานกล้องและ AI ทำให้บอร์ดร้อน) |
| 2 | โมดูลไฟจราจร · สวิตช์ (KS0021) · BMP280 · สายจัมเปอร์ตัวเมีย-ตัวเมีย |
| 3 | กล้อง USB (มาตรฐาน UVC) |
| 4 | กล้อง USB · NVMe SSD + บอร์ด M.2 HAT สำหรับ Pi 5 (ไม่บังคับ แต่เร็วกว่ามาก) |

## เลือกรุ่นหน่วยความจำ

- **4GB** — เรียนรู้ เขียนโปรแกรม งาน IoT และ OpenCV พื้นฐาน
- **8GB ขึ้นไป** — งาน AI ที่โหลดโมเดลหลายตัว หรือใช้เป็นเครื่องเดสก์ท็อป

> ต้องใช้อะแดปเตอร์ USB-C ที่จ่าย **5V 5A** — อะแดปเตอร์มือถือทั่วไป (5V 3A) ใช้ได้ แต่บอร์ดจะจำกัดกระแสพอร์ต USB และอาจลดความเร็วเมื่อทำงานหนัก', updated_at = datetime('now') WHERE course_id = 4 AND slug = 'meet-pi5';
UPDATE lms_missions SET body_md = 'เราจะติดตั้ง **Raspberry Pi OS (64-bit)** ซึ่งเป็นระบบปฏิบัติการหลักของ Raspberry Pi และตั้งค่าชื่อเครื่อง ผู้ใช้ Wi-Fi และ SSH ไว้ก่อน จะได้ใช้งานผ่านเครือข่ายได้ทันทีโดยไม่ต้องต่อจอ

## สิ่งที่ต้องมี

- microSD 32 GB ขึ้นไป (Class A1/A2) และเครื่องอ่านการ์ด
- คอมพิวเตอร์ Windows / macOS / Linux

## ขั้นตอน

1. ดาวน์โหลด **Raspberry Pi Imager** จาก https://www.raspberrypi.com/software/
2. เลือก **Device:** Raspberry Pi 5 · **OS:** Raspberry Pi OS (64-bit) · **Storage:** microSD ของคุณ
3. ไปที่ขั้น **ตั้งค่า OS ล่วงหน้า** — Imager รุ่น 1.x กด **Next** แล้วเลือก **Edit settings** · รุ่น 2.x จะพาไปหน้า **Customisation** ทีละหัวข้อเอง
   - Hostname: เช่น `pi5` (จะเข้าเครื่องด้วยชื่อ `pi5.local`)
   - Username / Password: ตั้งเอง จำไว้ให้ดี
   - Wi-Fi: ชื่อและรหัสผ่าน · Wireless LAN country: **TH**
   - **SSH**: เปิด **Enable SSH** แบบใช้รหัสผ่าน (รุ่น 1.x อยู่ในแท็บ Services)
4. กด **Save** แล้ว **Yes** เพื่อเขียนลงการ์ด (ข้อมูลเดิมในการ์ดจะถูกลบ)
5. ใส่การ์ดในบอร์ด เสียบไฟ รอประมาณ 1–2 นาทีสำหรับการบูตครั้งแรก

## ตรวจสอบ

ถ้าต่อจอและคีย์บอร์ด เปิด Terminal แล้วพิมพ์ (หรือรอทำผ่าน SSH ในภารกิจถัดไป):

```bash
uname -m
```

คำสั่งนี้บอกสถาปัตยกรรมของระบบ — นำคำตอบไปกรอกในจุดตรวจ

## บูตไม่ขึ้น?

- รอให้ครบ 2 นาทีก่อน — การบูตครั้งแรกขยายพื้นที่การ์ดและรีบูตเองหนึ่งรอบ
- ตรวจว่าเลือก Device เป็น **Raspberry Pi 5** ใน Imager
- ลองเขียนการ์ดใหม่ หรือเปลี่ยนการ์ด — การ์ดราคาถูกไม่ทราบยี่ห้อเป็นสาเหตุอันดับหนึ่ง

> ระบบ 64-bit จำเป็นสำหรับไลบรารี AI ส่วนใหญ่ (เช่น PyTorch) อย่าเลือก OS แบบ 32-bit', updated_at = datetime('now') WHERE course_id = 4 AND slug = 'flash-os';
UPDATE lms_missions SET body_md = 'SSH คือการเปิด Terminal ของ Pi 5 จากคอมพิวเตอร์อีกเครื่องผ่านเครือข่าย — ใช้งานได้โดยไม่ต้องมีจอ (headless)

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

## เข้าเครื่องด้วยกุญแจ SSH (ไม่ต้องพิมพ์รหัสผ่านทุกครั้ง)

ทำบน **คอมพิวเตอร์ของคุณ** (ไม่ใช่บน Pi):

```bash
ssh-keygen -t ed25519          # กด Enter ผ่านทุกคำถามได้
ssh-copy-id ผู้ใช้@pi5.local     # macOS / Linux
```

Windows ไม่มี `ssh-copy-id` — ใช้คำสั่งนี้ใน PowerShell แทน

```powershell
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh ผู้ใช้@pi5.local "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys"
```

ครั้งถัดไป `ssh ผู้ใช้@pi5.local` จะเข้าได้ทันที — ปลอดภัยกว่ารหัสผ่านเพราะเดาไม่ได้

## ปิดเครื่องอย่างถูกวิธี

```bash
sudo poweroff
```

หรือกดปุ่มเปิด/ปิดบนบอร์ด 1 ครั้ง — อย่าดึงปลั๊กขณะเครื่องทำงาน เพราะไฟล์ในการ์ดอาจเสียหาย', updated_at = datetime('now') WHERE course_id = 4 AND slug = 'ssh-update';
UPDATE lms_missions SET body_md = 'Pi 5 ทำงานเร็วขึ้นมากจากรุ่นก่อน จึงร้อนขึ้นด้วย — เมื่อ CPU ร้อนเกินราว 80 °C ระบบจะเริ่มลดความเร็วเองเพื่อป้องกันความเสียหาย และลดหนักขึ้นเมื่อถึง 85 °C (thermal throttling) งาน AI และกล้องจะช้าลงทันที

## ติดตั้ง Active Cooler

1. ปิดเครื่องและถอดปลั๊ก
2. ลอกฟิล์มแผ่นนำความร้อน วางให้ตรงชิป แล้วกดขาสปริงลงรูบนบอร์ด
3. เสียบสายพัดลมที่ช่อง **FAN** (ขั้วเล็ก 4 ขาใกล้พอร์ต USB)

พัดลมควบคุมความเร็วอัตโนมัติตามอุณหภูมิ ไม่ต้องตั้งค่าเพิ่ม — เริ่มหมุนเบา ๆ ราว 50 °C แล้วเร่งเป็นขั้น ๆ จนเต็มที่ราว 75 °C จึงเป็นเรื่องปกติที่ตอนเครื่องว่างพัดลมจะไม่หมุน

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
| Active Cooler | 55–65 °C |', updated_at = datetime('now') WHERE course_id = 4 AND slug = 'cooling-temp';
UPDATE lms_missions SET body_md = 'ก่อนเริ่มงานจริง ต้องแน่ใจว่าบอร์ดไม่เคย **ไฟตก** (undervoltage) หรือ **ร้อนจนลดความเร็ว** — สองปัญหานี้ทำให้โปรแกรมค้างหรือช้าแบบหาสาเหตุยาก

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

## วัดแรงดันไฟเข้า

Pi 5 มีชิปจัดการพลังงาน (PMIC) ที่อ่านแรงดันไฟจากช่อง USB-C ได้

```bash
vcgencmd pmic_read_adc EXT5V_V
```

ควรได้ราว **5.0–5.2 V** ทั้งตอนเครื่องว่างและระหว่าง `stress-ng` — ถ้าตกต่ำกว่า 4.8 V ตอนทำงานหนัก แปลว่าอะแดปเตอร์หรือสาย USB-C จ่ายไฟไม่พอ

## สคริปต์ตรวจสุขภาพ

```bash
nano ~/health.sh
```

```bash
#!/bin/bash
echo "รุ่น: $(tr -d ''\0'' < /proc/device-tree/model)"
echo "อุณหภูมิ: $(vcgencmd measure_temp)"
echo "สถานะ: $(vcgencmd get_throttled)"
echo "ไฟเข้า: $(vcgencmd pmic_read_adc EXT5V_V)"
echo "หน่วยความจำ:"; free -h | head -2
```

```bash
chmod +x ~/health.sh
~/health.sh
```

ถ้าได้ค่าที่ไม่ใช่ `0x0` ให้ตรวจอะแดปเตอร์ไฟ (ต้อง 5V 5A) สาย USB-C และการระบายความร้อน

ผ่านภารกิจนี้แล้วคุณจบด่าน 1 — ด่าน 2 จะเขียน Python ควบคุมฮาร์ดแวร์ผ่าน GPIO', updated_at = datetime('now') WHERE course_id = 4 AND slug = 'level-1-boss';
UPDATE lms_missions SET body_md = 'Raspberry Pi OS ตั้งแต่รุ่น Bookworm (รวมถึงรุ่น Trixie ล่าสุด) **ไม่ให้** `pip install` ลงระบบโดยตรง จะขึ้น error `externally-managed-environment` เพื่อป้องกันไลบรารีชนกับแพ็กเกจของระบบ วิธีที่ถูกคือสร้าง **virtual environment** แยกต่อโปรเจกต์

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

> ออกจาก venv ด้วยคำสั่ง `deactivate`', updated_at = datetime('now') WHERE course_id = 4 AND slug = 'python-venv';
UPDATE lms_missions SET body_md = 'GPIO 40 ขาของ Pi 5 ใช้ระดับสัญญาณ **3.3 V** เหมือน Pico — บน Pi 5 ใช้ไลบรารี **gpiozero** (มากับระบบแล้ว) ส่วน `RPi.GPIO` รุ่นดั้งเดิม **ใช้กับ Pi 5 ไม่ได้** เพราะ GPIO ย้ายไปอยู่ในชิป RP1 (โค้ดเก่าที่จำเป็นต้องใช้ชื่อนี้ ติดตั้งตัวแทนชื่อ `rpi-lgpio` ได้)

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

## เพิ่มปุ่มกด: สลับไฟด้วยสวิตช์

| สวิตช์ชน (KS0021) | Pi 5 |
|---|---|
| S | GPIO23 (ขา 16) |
| V / + | 3.3V (ขา 17) |
| G / − | GND (ขา 14) |

```python
from gpiozero import LED, Button
from signal import pause

lights = [LED(22), LED(27), LED(17)]   # เขียว เหลือง แดง
btn = Button(23)                       # กด = ขาถูกดึงลง GND (เปิด pull-up ในชิปให้อัตโนมัติ)
step = 0

def next_light():
    global step
    step = (step + 1) % 3
    for i, led in enumerate(lights):
        led.value = i == step
    print("ไฟดวงที่", step)

btn.when_pressed = next_light          # เรียกฟังก์ชันเองเมื่อกด ไม่ต้องวนลูปเช็ก
lights[0].on()
pause()                                # รอเหตุการณ์ไปเรื่อย ๆ
```

`when_pressed` คือการเขียนแบบ **ตอบสนองเหตุการณ์ (event)** — ต่างจากแล็บ Pico ที่วนลูปอ่านค่าขาเอง gpiozero กันสัญญาณเด้งให้ด้วย (ปรับได้ด้วย `Button(23, bounce_time=0.05)`)

## ดูผังขา

```bash
pinout
```', check_json = '{"type": "choice", "question": "ไลบรารีใดแนะนำให้ใช้ควบคุม GPIO บน Raspberry Pi 5 และติดตั้งมากับ Raspberry Pi OS แล้ว", "options": ["RPi.GPIO รุ่นดั้งเดิม", "gpiozero", "machine.Pin", "Arduino.h"], "answer": 1}', updated_at = datetime('now') WHERE course_id = 4 AND slug = 'gpio-gpiozero';
UPDATE lms_missions SET body_md = 'โปรแกรมที่รันจาก SSH จะหยุดเมื่อปิดหน้าต่าง — งานจริงต้องรันเป็น **service** ของ systemd ให้เริ่มเองเมื่อบูต และเริ่มใหม่เองเมื่อล่ม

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
WorkingDirectory=/home/ผู้ใช้ของคุณ
Restart=on-failure
RestartSec=5
Environment=PYTHONUNBUFFERED=1

[Install]
WantedBy=multi-user.target
```

เปลี่ยน `ผู้ใช้ของคุณ` เป็นชื่อผู้ใช้จริง (ดูด้วยคำสั่ง `whoami`) · `RestartSec=5` รอ 5 วินาทีก่อนเริ่มใหม่ กันวนล่มถี่ ๆ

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
```', updated_at = datetime('now') WHERE course_id = 4 AND slug = 'systemd-service';
UPDATE lms_missions SET body_md = 'เปลี่ยน Pi 5 เป็นกล้องวงจรปิดขนาดเล็ก — ดูภาพสดจากเบราว์เซอร์ใดก็ได้ในเครือข่ายเดียวกัน

## โค้ด (`~/stream.py`)

```python
import threading
import time
import cv2
from flask import Flask, Response

app = Flask(__name__)
latest = None                          # JPEG ล่าสุด แชร์ให้ทุกคนที่เปิดดู
lock = threading.Lock()

def camera_loop():                     # อ่านกล้องจากเธรดเดียวตลอดเวลา
    global latest
    cap = cv2.VideoCapture(0)
    cap.set(cv2.CAP_PROP_FRAME_WIDTH, 640)
    cap.set(cv2.CAP_PROP_FRAME_HEIGHT, 480)
    while True:
        ok, frame = cap.read()
        if not ok:
            time.sleep(0.1)
            continue
        ok, jpg = cv2.imencode(".jpg", frame, [cv2.IMWRITE_JPEG_QUALITY, 70])
        if ok:
            with lock:
                latest = jpg.tobytes()

def frames():
    while True:
        with lock:
            jpg = latest
        if jpg:
            yield b"--frame\r\nContent-Type: image/jpeg\r\n\r\n" + jpg + b"\r\n"
        time.sleep(0.05)               # ส่งไม่เกินราว 20 เฟรมต่อวินาทีต่อผู้ชม

@app.route("/")
def index():
    return ''<meta name="viewport" content="width=device-width"><h1>Pi 5 Camera</h1><img src="/video" style="max-width:100%">''

@app.route("/video")
def video():
    return Response(frames(), mimetype="multipart/x-mixed-replace; boundary=frame")

threading.Thread(target=camera_loop, daemon=True).start()
app.run(host="0.0.0.0", port=8000, threaded=True)
```

```bash
python ~/stream.py
```

เปิดเบราว์เซอร์ที่ `http://pi5.local:8000`

## ทำความเข้าใจ

- **MJPEG** = ส่งภาพ JPEG ต่อกันไปเรื่อย ๆ ในการตอบกลับครั้งเดียว — เบราว์เซอร์แสดงเป็นวิดีโอได้เลยโดยไม่ต้องมีปลั๊กอิน
- `host="0.0.0.0"` = รับการเชื่อมต่อจากเครื่องอื่นในเครือข่าย (ค่าเริ่มต้นรับเฉพาะเครื่องตัวเอง)
- **เธรดกล้องแยก** — กล้องถูกอ่านจากที่เดียว แล้วแบ่งภาพล่าสุดให้ทุกผู้ชม ถ้าให้แต่ละผู้ชมเรียก `cap.read()` เอง เปิดพร้อมกันสองเครื่องภาพจะแย่งกันและกระตุก

> อย่าเปิดพอร์ตนี้ออกอินเทอร์เน็ตโดยตรง — ไม่มีการล็อกอิน ใครเข้าถึงได้ก็ดูภาพได้', updated_at = datetime('now') WHERE course_id = 4 AND slug = 'web-stream';
UPDATE lms_missions SET body_md = 'งาน AI โหลดโมเดลและบันทึกภาพจำนวนมาก — microSD ช้าและสึกเร็ว Pi 5 มีช่อง **PCIe** ให้ต่อ NVMe SSD ผ่านบอร์ด **M.2 HAT** (ต้องมี HAT สำหรับ Pi 5 แยกต่างหาก)

## ติดตั้ง

1. ปิดเครื่อง ต่อสายแพ PCIe จาก HAT เข้าช่อง **PCIe** บน Pi 5 (ด้านขอบบอร์ด)
2. ใส่ NVMe SSD ลงช่อง M.2 บน HAT แล้วยึดสกรู
3. เปิดเครื่อง ตรวจว่าเห็น SSD:

```bash
lsblk
```

ควรเห็น `nvme0n1` — ถ้าไม่เห็น: บอร์ด **M.2 HAT+ ของ Raspberry Pi** เปิด PCIe ให้อัตโนมัติ แต่ HAT ยี่ห้ออื่นต้องเพิ่ม `dtparam=pciex1` ใน config.txt (หัวข้อถัดไป) แล้วรีบูตก่อน

## เปิด PCIe Gen 3 (เร็วขึ้นประมาณ 2 เท่า)

```bash
sudo nano /boot/firmware/config.txt
```

เพิ่มบรรทัดท้ายไฟล์:

```ini
dtparam=pciex1          # เปิดช่อง PCIe (จำเป็นสำหรับ HAT ที่ไม่ใช่ HAT+)
dtparam=pciex1_gen=3
```

> Gen 3 ไม่ได้รับรองอย่างเป็นทางการ — ถ้าระบบไม่เสถียรให้ลบบรรทัดนี้ออก

## ย้ายระบบไป NVMe

1. เปิด **Raspberry Pi Imager** บน Pi 5 (หรือใช้เมนู Accessories → SD Card Copier) เขียน Raspberry Pi OS ลง NVMe
2. อัปเดตบูตโหลดเดอร์ให้เป็นรุ่นล่าสุด (`sudo rpi-eeprom-update -a` แล้วรีบูต) จากนั้นตั้งลำดับการบูตให้ลอง NVMe ก่อน:

```bash
sudo rpi-eeprom-config --edit
```

ตั้งค่า `BOOT_ORDER=0xf416` (อ่านจากขวาไปซ้าย: 6 = NVMe → 1 = microSD → 4 = USB → f = เริ่มใหม่) · ถ้าใช้ HAT ยี่ห้ออื่นแล้วบูตจาก NVMe ไม่ได้ ให้เพิ่มบรรทัด `PCIE_PROBE=1` ในหน้าแก้ไขเดียวกัน

3. ถอด microSD แล้วรีบูต

## วัดความเร็ว

```bash
sudo apt install -y hdparm
sudo hdparm -t /dev/nvme0n1
```', updated_at = datetime('now') WHERE course_id = 4 AND slug = 'nvme-boot';
UPDATE lms_missions SET body_md = 'อุปกรณ์ Edge ที่ดีต้องส่ง **ข้อมูลสรุป** (ไม่ใช่วิดีโอ) ขึ้นระบบกลาง — ประหยัดเน็ตและรักษาความเป็นส่วนตัว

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

> งานจริงควรมีรหัสยืนยันตัวตน (API key) ส่งใน header และใช้ HTTPS เสมอ

## อีกทางเลือก: ส่งผ่าน MQTT

ถ้าอยากดูผลบนแดชบอร์ดมือถือ (เช่นแอป IoT MQTT Panel) แบบเดียวกับแล็บ Pico 2 W และ ESP32-S3 ให้ส่งผ่าน **MQTT** — อุปกรณ์เชื่อมต่อออกไปหา broker กลาง จึงดูได้จากทุกที่โดยไม่ต้องเปิดพอร์ตเราเตอร์

```bash
pip install paho-mqtt
```

```python
import json
import uuid
import paho.mqtt.client as mqtt

BASE = "bs4u/pi5-%012x" % uuid.getnode()   # รหัสเครื่อง กัน topic ชนกับคนอื่น
print("topic:", BASE + "/#")

client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2, client_id=BASE.split("/")[1])
client.will_set(BASE + "/status", "offline", retain=True)   # broker ประกาศแทนเมื่อเครื่องหลุด
client.connect("broker.hivemq.com", 1883, keepalive=60)
client.loop_start()                                         # จัดการเครือข่ายและต่อใหม่ในเธรดเบื้องหลัง
client.publish(BASE + "/status", "online", retain=True)

def report_mqtt(counts):
    client.publish(BASE + "/counts", json.dumps(counts), retain=True)

report_mqtt({"person": 2, "car": 1})
```

เปิด https://www.hivemq.com/demos/websocket-client/ แล้ว subscribe `bs4u/pi5-<รหัส>/#` เพื่อดูข้อความ — broker สาธารณะนี้ใช้เรียนเท่านั้น ใครรู้ชื่อ topic ก็อ่านได้ ห้ามส่งข้อมูลส่วนตัวหรือภาพจากกล้อง', updated_at = datetime('now') WHERE course_id = 4 AND slug = 'send-data';

-- ปิดช่วงทดลอง: ย้ายความคืบหน้าโหมด experiment ไปเก็บเป็นประวัติ (เหมือนปุ่มเผยแพร่ใน /admin/courses/)
INSERT INTO lms_progress_archive (user_sub, mission_id, mode, status, attempts, first_attempt_at, passed_at)
  SELECT user_sub, mission_id, mode, status, attempts, first_attempt_at, passed_at FROM lms_progress
   WHERE mode = 'experiment' AND mission_id IN (SELECT id FROM lms_missions WHERE course_id = 4);
DELETE FROM lms_progress WHERE mode = 'experiment' AND mission_id IN (SELECT id FROM lms_missions WHERE course_id = 4);
UPDATE lms_courses SET status = 'published', updated_at = datetime('now') WHERE id = 4;
