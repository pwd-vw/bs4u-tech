-- แก้ Tutorial Raspberry Pi 5 (id 1, 2) ให้ตรงกับหลักสูตร /courses/raspberry-pi-5 และ Raspberry Pi OS Bookworm
-- (เดิม: libqtgui4/libqt4-test ที่ไม่มีแล้ว, libcamera-still → rpicam-still, pip ลงระบบโดยตรง, ปลายทาง /api/edge-upload ที่ไม่มีอยู่จริง)
-- สำรองเนื้อหาเดิมไว้ใน scratchpad tutorials-1-2-backup.json · apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0013_tutorials_pi5_refresh.sql
UPDATE tutorials SET body_md = '# เตรียม Raspberry Pi 5 สำหรับ Computer Vision และ Edge AI

สรุปขั้นตอนตั้งค่า Raspberry Pi 5 ให้พร้อมงาน Computer Vision บน **Raspberry Pi OS (64-bit) รุ่น Bookworm** — ต้องการทำทีละขั้นพร้อมจุดตรวจ สะสม XP และเหรียญ ให้เรียนใน **[หลักสูตร Raspberry Pi 5](https://www.bs4u-tech.com/courses/raspberry-pi-5/)** (ด่าน 1 เรียนฟรี)

## 1. อุปกรณ์ที่ต้องมี

- Raspberry Pi 5 (4GB สำหรับเรียน OpenCV · 8GB ขึ้นไปสำหรับงาน AI)
- อะแดปเตอร์ USB-C **5V 5A (27W)** — อะแดปเตอร์มือถือทั่วไปจ่ายไม่พอเมื่อทำงานหนัก
- microSD 32 GB ขึ้นไป (A1/A2) หรือ NVMe SSD ผ่าน M.2 HAT
- **Active Cooler** — งานภาพทำให้ CPU ร้อนจนลดความเร็วได้ถ้าไม่มีพัดลม
- กล้อง USB (UVC) หรือ Raspberry Pi Camera Module

## 2. ติดตั้ง Raspberry Pi OS

1. ดาวน์โหลด **Raspberry Pi Imager** จาก raspberrypi.com/software
2. เลือก Device: **Raspberry Pi 5** · OS: **Raspberry Pi OS (64-bit)**
3. **Edit settings**: ตั้ง Hostname (เช่น `pi5`), ผู้ใช้/รหัสผ่าน, Wi-Fi (ประเทศ TH) และเปิด **SSH**
4. เขียนลงการ์ด ใส่บอร์ด เสียบไฟ รอบูตครั้งแรก 1–2 นาที

รายละเอียด: ภารกิจ [ติดตั้ง Raspberry Pi OS](https://www.bs4u-tech.com/courses/raspberry-pi-5/flash-os/)

## 3. เข้าใช้งานและอัปเดตระบบ

```bash
ssh ผู้ใช้@pi5.local
sudo apt update && sudo apt full-upgrade -y
sudo reboot
```

ตรวจไฟเลี้ยงและความร้อน — ต้องได้ `throttled=0x0`:

```bash
vcgencmd measure_temp
vcgencmd get_throttled
```

รายละเอียด: ภารกิจ [SSH และอัปเดตระบบ](https://www.bs4u-tech.com/courses/raspberry-pi-5/ssh-update/) · [ตรวจไฟเลี้ยงและความร้อน](https://www.bs4u-tech.com/courses/raspberry-pi-5/level-1-boss/)

## 4. Python และ OpenCV

Bookworm **ไม่ให้** `pip install` ลงระบบโดยตรง (error `externally-managed-environment`) — ติดตั้ง OpenCV จาก apt แล้วสร้าง virtual environment ที่มองเห็นแพ็กเกจระบบ:

```bash
sudo apt install -y python3-venv python3-opencv
python3 -m venv --system-site-packages ~/venv
source ~/venv/bin/activate
python -c "import cv2; print(''OpenCV'', cv2.__version__)"
```

ไลบรารีอื่นติดตั้งใน venv ด้วย `pip install …` ได้ตามปกติ

รายละเอียด: ภารกิจ [Python virtual environment](https://www.bs4u-tech.com/courses/raspberry-pi-5/python-venv/)

## 5. ทดสอบกล้อง

**กล้อง USB**

```bash
sudo apt install -y v4l-utils
v4l2-ctl --list-devices
```

```python
import cv2
cap = cv2.VideoCapture(0)
ok, frame = cap.read()
cap.release()
print(ok, frame.shape if ok else None)
cv2.imwrite("snap.jpg", frame)
```

**Raspberry Pi Camera Module** — ไม่ต้องเปิดเมนู Camera ใน raspi-config แล้ว (Bookworm ตรวจพบเอง) คำสั่งเปลี่ยนชื่อจาก `libcamera-*` เป็น `rpicam-*`:

```bash
rpicam-still -o test.jpg
```

ใน Python ใช้ไลบรารี `picamera2` (ติดตั้งมากับระบบ)

รายละเอียด: ภารกิจ [อ่านภาพจากกล้อง USB](https://www.bs4u-tech.com/courses/raspberry-pi-5/usb-camera/)

## 6. โครงโฟลเดอร์โปรเจกต์

```text
~/projects/
  computer-vision/   # git clone https://github.com/pwd-vw/computer-vision.git
  edge-services/     # สคริปต์ที่รันเป็น service
~/venv/              # Python virtual environment
```

## ขั้นต่อไป

- [รันตัวอย่าง Computer Vision จาก GitHub บน Raspberry Pi 5](/tutorials/raspberry-pi5-opencv-stream/)
- เรียนต่อแบบมีจุดตรวจ: [หลักสูตร Raspberry Pi 5](https://www.bs4u-tech.com/courses/raspberry-pi-5/) — GPIO, เซนเซอร์ I2C, OpenCV, สตรีมภาพ และตรวจจับวัตถุด้วย YOLO
', description = 'ตั้งค่า Raspberry Pi 5 บน Raspberry Pi OS Bookworm: ติดตั้ง OS, SSH, ตรวจไฟเลี้ยง/ความร้อน, Python venv + OpenCV และทดสอบกล้อง', updated_at = datetime('now') WHERE id = 1;
UPDATE tutorials SET body_md = '# รันตัวอย่าง Computer Vision จาก GitHub บน Raspberry Pi 5

ต่อจาก [เตรียม Raspberry Pi 5](/tutorials/raspberry-pi5-setup/) — นำตัวอย่างจาก repo `pwd-vw/computer-vision` มารันบน Pi 5 เป็นสคริปต์ ให้ทำงานเองเป็น service และส่งผลลัพธ์ออกเครือข่าย

ฝึกทีละขั้นพร้อมจุดตรวจได้ใน [หลักสูตร Raspberry Pi 5 ด่าน 3–4](https://www.bs4u-tech.com/courses/raspberry-pi-5/)

## 1. Clone repo

```bash
mkdir -p ~/projects && cd ~/projects
git clone https://github.com/pwd-vw/computer-vision.git
cd computer-vision
source ~/venv/bin/activate
pip install numpy pillow matplotlib requests
```

OpenCV ใช้ตัวที่ติดตั้งจาก apt (`python3-opencv`) ผ่าน venv แบบ `--system-site-packages` — ไม่ต้อง `pip install opencv-python`

## 2. สคริปต์ตัวอย่าง: ภาพขาวดำ + เบลอ + หาขอบ

สร้าง `pi_examples/basic_filters.py`:

```python
import cv2
from pathlib import Path

src = Path("input.jpg")
img = cv2.imread(str(src))
if img is None:
    raise SystemExit("ไม่พบ input.jpg — ถ่ายด้วยกล้องหรือคัดลอกรูปมาวางก่อน")

gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
blur = cv2.GaussianBlur(gray, (5, 5), 0)
edges = cv2.Canny(blur, 50, 150)
cv2.imwrite("output_edges.jpg", edges)
print("บันทึก output_edges.jpg")
```

```bash
mkdir -p pi_examples
python pi_examples/basic_filters.py
```

อธิบายแต่ละขั้น: ภารกิจ [ประมวลผลภาพด้วย OpenCV](https://www.bs4u-tech.com/courses/raspberry-pi-5/opencv-processing/)

## 3. ดูภาพสดจากเบราว์เซอร์

สตรีมกล้องแบบ MJPEG ด้วย Flask (`pip install flask`) แล้วเปิด `http://pi5.local:8000` — โค้ดเต็มในภารกิจ [สตรีมภาพขึ้นเว็บเบราว์เซอร์](https://www.bs4u-tech.com/courses/raspberry-pi-5/web-stream/)

> อย่าเปิดพอร์ตสตรีมออกอินเทอร์เน็ตโดยตรง เพราะไม่มีการล็อกอิน

## 4. ส่งผลลัพธ์ออกเครือข่าย

ส่งเฉพาะ **ข้อมูลสรุป** (JSON) แทนภาพ/วิดีโอ — ทดลองกับปลายทางทดสอบ httpbin.org:

```python
import requests
from datetime import datetime

payload = {"device": "pi5", "time": datetime.now().isoformat(timespec="seconds"), "edges_found": True}
r = requests.post("https://httpbin.org/post", json=payload, timeout=10)
print(r.status_code)
```

งานจริงให้เปลี่ยน URL เป็นระบบของคุณ ส่ง API key ใน header และเก็บคิวไว้ส่งใหม่เมื่อเน็ตหลุด — ดูภารกิจ [ส่งผลตรวจจับออกเครือข่าย](https://www.bs4u-tech.com/courses/raspberry-pi-5/send-data/)

## 5. รันเป็น service อัตโนมัติ

`/etc/systemd/system/pi-cv.service` (แก้ `ผู้ใช้` เป็นชื่อผู้ใช้ของคุณ):

```ini
[Unit]
Description=Pi 5 Computer Vision service
After=network-online.target

[Service]
User=ผู้ใช้
WorkingDirectory=/home/ผู้ใช้/projects/computer-vision
ExecStart=/home/ผู้ใช้/venv/bin/python pi_examples/basic_filters.py
Restart=on-failure
Environment=PYTHONUNBUFFERED=1

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now pi-cv.service
journalctl -u pi-cv.service -f
```

สคริปต์ที่จบในครั้งเดียว (เช่นตัวอย่างนี้) ให้ใช้ร่วมกับ systemd timer หรือเขียนเป็นลูปที่ทำงานต่อเนื่อง — ดูภารกิจ [ให้โปรแกรมทำงานเองด้วย systemd](https://www.bs4u-tech.com/courses/raspberry-pi-5/systemd-service/)

## ต่อยอด

- ตรวจจับการเคลื่อนไหวและบันทึกภาพ: [ภารกิจบอสด่าน 3](https://www.bs4u-tech.com/courses/raspberry-pi-5/level-3-boss/)
- ตรวจจับวัตถุด้วย YOLO บน CPU ของ Pi 5: [ภารกิจตรวจจับวัตถุ](https://www.bs4u-tech.com/courses/raspberry-pi-5/yolo-detect/)
', description = 'รันตัวอย่าง OpenCV จาก repo computer-vision บน Pi 5 สตรีมภาพ ส่งผลลัพธ์ออกเครือข่าย และรันเป็น systemd service', updated_at = datetime('now') WHERE id = 2;
