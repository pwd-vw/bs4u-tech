-- LMS — แล็บ Radxa DRAGON Q6A (course id 5) ด่าน 1-4 · 19 ภารกิจ · เหรียญ 17/34/68/136 + โบนัส 45 = 300 · XP 420
-- อ้างอิงเอกสาร docs.radxa.com/en/dragon/q6a (ติดตั้ง GPIO NPU) และตัวอย่าง qualcomm/qai-appbuilder · โค้ด Python ผ่าน ast.parse ทุกบล็อก
-- GPIO /dev/gpiochip4 line 97/100/98 (ไฟ) 99 (สวิตช์) · NPU: fastrpc v68, QNN HTP, QAI AppBuilder, AI Hub qualcomm-qcs6490-proxy
-- สร้างจาก scratchpad gen_0023.py · apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0023_lms_radxa_q6a_course.sql

UPDATE lms_courses SET status = 'published', completion_coins = 45, completion_xp = 200,
  title = 'Radxa DRAGON Q6A — Edge AI ด้วย NPU 12 TOPS', board = 'Radxa DRAGON Q6A',
  summary = 'ติดตั้ง Radxa OS คุม GPIO และกล้อง รันโมเดล AI บน NPU ของ Qualcomm QCS6490 ด้วย QAIRT และ QAI AppBuilder จนถึงกล้อง Edge AI ที่ส่งผลขึ้น MQTT',
  updated_at = datetime('now') WHERE id = 5;

INSERT INTO lms_levels (course_id, order_index, title, summary, is_free) VALUES
  (5, 1, 'ด่าน 1 — เปิดเครื่อง Edge AI', 'รู้จัก QCS6490 ติดตั้ง Radxa OS เข้าใช้งานผ่าน SSH ดูแลความร้อน และตรวจว่า NPU พร้อมทำงาน', 1),
  (5, 2, 'ด่าน 2 — Linux, GPIO และกล้อง', 'สร้าง Python venv คุม GPIO ด้วย python-periphery อ่านกล้อง USB ด้วย OpenCV และให้โปรแกรมทำงานเป็น service', 0),
  (5, 3, 'ด่าน 3 — ปลุกพลัง NPU 12 TOPS', 'รันโมเดลบน NPU ด้วย QAIRT ติดตั้ง QAI AppBuilder เขียน Python เรียก NPU เองกับภาพจากกล้อง และใช้ TFLite delegate', 0),
  (5, 4, 'ด่าน 4 — Edge AI: โปรเจกต์จริง', 'ขยายพื้นที่ด้วย NVMe แปลงโมเดลด้วย Qualcomm AI Hub ส่งผลขึ้น MQTT และสร้างกล้อง AI ที่ทำงานเองทั้งวัน', 0);

INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 1), 1, 'meet-q6a', 'รู้จัก Radxa DRAGON Q6A', 'ชิป Qualcomm QCS6490 NPU 12 TOPS และสิ่งที่ต่างจาก Raspberry Pi 5',
'Radxa DRAGON Q6A คือคอมพิวเตอร์บอร์ดเดียวขนาดเท่า Raspberry Pi (85 × 56 มม.) ที่ใช้ชิป **Qualcomm QCS6490** — ชิปตระกูลเดียวกับที่ใช้ในอุปกรณ์อุตสาหกรรมและกล้องอัจฉริยะ จุดเด่นคือ **NPU** (หน่วยประมวลผล AI) ที่เร็วกว่าการรันโมเดลบน CPU หลายเท่า

## สเปกที่ควรรู้

| รายการ | ค่า |
|---|---|
| CPU | Kryo 8 คอร์ แบบ 1+3+4 — 1 คอร์ 2.7 GHz · 3 คอร์ 2.4 GHz · 4 คอร์ประหยัดไฟ 1.9 GHz |
| GPU | Adreno 643 (Vulkan 1.3, OpenCL) |
| **NPU** | Hexagon DSP + Hexagon Tensor Accelerator รวม **สูงสุด 12 TOPS** |
| หน่วยความจำ | LPDDR5 (รุ่นที่ร้านมีคือ 8 GB) |
| ที่เก็บข้อมูล | microSD · โมดูล eMMC/UFS · **M.2 NVMe ขนาด 2230** |
| เครือข่าย | Gigabit Ethernet · Wi-Fi 6 · Bluetooth 5.4 (ต้องต่อเสาอากาศ) |
| กล้อง | MIPI CSI 3 ช่อง (4 เลน 1 ช่อง + แบบ Raspberry Pi 15 ขา 2 ช่อง) และกล้อง USB |
| วิดีโอ | ถอดรหัสสูงสุด 4K60 · เข้ารหัส 4K30 |
| ขยาย | GPIO 40 ขา (UART, SPI, I2C, PWM) |
| ไฟเลี้ยง | **USB-C 12 V (PD)** — แนะนำอะแดปเตอร์ PD 30 W |

## ต่างจาก Raspberry Pi 5 อย่างไร

- **ไฟเลี้ยง 12 V** ไม่ใช่ 5 V — อะแดปเตอร์ 27 W ของ Pi 5 (5.1 V ตายตัว) **ใช้กับบอร์ดนี้ไม่ได้** ต้องเป็นอะแดปเตอร์ USB-C PD ที่จ่าย 12 V ได้
- **NPU ในตัว** — Pi 5 ต้องรัน AI บน CPU (หรือซื้อ AI HAT เพิ่ม) ส่วน Q6A มีตัวเร่ง AI มากับชิป
- ช่อง NVMe เป็น **M.2 2230** (สั้น) — SSD ขนาด 2280 ทั่วไปใส่ไม่ได้
- ระบบ GPIO และไลบรารีต่างกัน — ด่าน 2 จะใช้ `python-periphery`

## อุปกรณ์ที่ใช้ในแล็บนี้

| ด่าน | อุปกรณ์ |
|---|---|
| ทุกด่าน | DRAGON Q6A · อะแดปเตอร์ USB-C PD 12 V (30 W) · microSD 32 GB ขึ้นไป · สาย LAN หรือเสาอากาศ Wi-Fi |
| 2 | โมดูลไฟจราจร · สวิตช์ (KS0021) · สายจัมเปอร์ตัวเมีย-ตัวเมีย · กล้อง USB |
| 3–4 | กล้อง USB · (ไม่บังคับ) NVMe SSD ขนาด 2230 |

> อ่านคำว่า **TOPS** = Tera Operations Per Second — ล้านล้านการคำนวณต่อวินาที เป็นตัวเลขสูงสุดตามทฤษฎีของงาน AI แบบจำนวนเต็ม 8 บิต ความเร็วจริงขึ้นกับโมเดลและการแปลงโมเดล',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}, {"name": "กล้อง USB Supereyes Y002", "slug": "supereyes-y002"}]', '{"type": "choice", "question": "DRAGON Q6A ต้องใช้ไฟเลี้ยงแบบใด", "options": ["USB-C 5V 3A แบบชาร์จมือถือทั่วไป", "USB-C 12V แบบ PD (แนะนำ 30W)", "ถ่าน AA 4 ก้อน", "อะแดปเตอร์ 27W 5.1V ของ Raspberry Pi 5"], "answer": 1}', 10, 3, 5, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 1), 2, 'flash-radxa-os', 'ติดตั้ง Radxa OS', 'ดาวน์โหลดอิมเมจ Ubuntu ของ Radxa เขียนลง microSD ด้วย balenaEtcher และบูตครั้งแรก',
'**Radxa OS** คือ Ubuntu ที่ Radxa ปรับแต่งให้รองรับฮาร์ดแวร์ของบอร์ด รวมถึงไดรเวอร์ NPU ที่ติดตั้งมาให้แล้วตั้งแต่รุ่น **R2** ขึ้นไป

## 1. เลือกและดาวน์โหลดอิมเมจ

เปิดหน้า **Resource Downloads** ของ Dragon Q6A ที่ https://docs.radxa.com/en/dragon/q6a/download แล้วเลือกไฟล์ที่ลงท้ายด้วย `output_512.img.xz` (สำหรับ microSD / USB / eMMC / NVMe)

| อิมเมจ | ต้องใช้คู่กับ BIOS |
|---|---|
| Ubuntu 24.04 (R2) `radxa-dragon-q6a_noble_gnome_r2.output_512.img.xz` | 260120 |
| Ubuntu 26.04 (R8) `radxa-dragon-midstream_resolute_gnome_r8.output_512.img.xz` | 260916 |

> BIOS อยู่ในหน่วยความจำ SPI บนบอร์ด (ไม่ได้อยู่ในการ์ด) — Radxa แจ้งว่า **BIOS 260916 ใช้กับ Ubuntu 24.04 ไม่ได้** ถ้าบูตอิมเมจแรกไม่ขึ้น ให้ลองอีกอิมเมจ หรืออัปเดต BIOS ตามหน้าดาวน์โหลด (เมื่อเข้าระบบได้แล้ว ดูเวอร์ชัน BIOS ด้วย `sudo dmidecode -s bios-version`)

## 2. เขียนลง microSD

1. ติดตั้ง **balenaEtcher** จาก https://etcher.balena.io
2. **Flash from file** → เลือกไฟล์ `.img.xz` (Etcher แตกไฟล์ให้เอง หรือแตกเป็น `.img` ก่อนก็ได้)
3. **Select target** → เลือก microSD (ข้อมูลเดิมในการ์ดจะถูกลบทั้งหมด)
4. **Flash!** แล้วรอจนตรวจสอบ (Validating) เสร็จ

## 3. บูตครั้งแรก

1. ใส่การ์ด ต่อจอ HDMI คีย์บอร์ด เมาส์ และสาย LAN (หรือต่อเสาอากาศ Wi-Fi)
2. เสียบอะแดปเตอร์ **USB-C PD 12 V** — ไฟเขียว = มีไฟเข้า · ไฟน้ำเงินกะพริบ = ระบบกำลังทำงาน
3. เข้าระบบด้วยชื่อผู้ใช้ **`radxa`** รหัสผ่าน **`radxa`**

## ลำดับการบูต

บอร์ดค้นหาระบบตามลำดับ **USB → microSD → NVMe → eMMC → UFS** — ถ้ามีระบบหลายที่ บอร์ดจะเลือกที่มาก่อนเสมอ (สำคัญในด่าน 4 ตอนย้ายระบบไป NVMe)

## ตรวจสอบ

เปิด Terminal แล้วพิมพ์

```bash
uname -m
cat /etc/os-release | head -3
```

`uname -m` ควรได้ `aarch64` (Arm 64 บิต)',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}]', '{"type": "value", "question": "ชื่อผู้ใช้เริ่มต้นของ Radxa OS คืออะไร", "placeholder": "ชื่อผู้ใช้", "accept": ["radxa"]}', 20, 3, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 1), 3, 'ssh-rsetup', 'SSH, เปลี่ยนรหัสผ่าน และ rsetup', 'เข้าเครื่องจากคอมพิวเตอร์อีกเครื่อง ปิดช่องโหว่รหัสผ่านเริ่มต้น และอัปเดตระบบด้วย rsetup',
'## 1. เปลี่ยนรหัสผ่านทันที

รหัสผ่านเริ่มต้น `radxa` ทุกคนรู้ — ถ้าต่อเครือข่ายโดยไม่เปลี่ยน ใครก็เข้าเครื่องคุณได้

```bash
passwd
```

## 2. เข้าเครื่องผ่าน SSH

บนบอร์ด ดู IP ด้วย `hostname -I` แล้วบนคอมพิวเตอร์ของคุณ (PowerShell / Terminal)

```bash
ssh radxa@192.168.x.x
```

พิมพ์ `yes` เมื่อถูกถามครั้งแรก — ตั้งแต่นี้ไม่ต้องต่อจอกับบอร์ดแล้ว (ถ้า SSH ไม่ตอบ ให้ติดตั้งบนบอร์ดด้วย `sudo apt install -y openssh-server`)

## 3. rsetup — เครื่องมือตั้งค่าของ Radxa

```bash
sudo rsetup
```

ใช้ลูกศรเลื่อน **Enter** เลือก **Esc** ย้อนกลับ

| เมนู | ใช้ทำอะไร |
|---|---|
| System → **System Update** | อัปเดตระบบ (วิธีที่ Radxa แนะนำ) |
| User Settings | เปลี่ยนรหัสผ่าน ชื่อเครื่อง (hostname) |
| Localization | เขตเวลา (เลือก Asia/Bangkok) และประเทศของ Wi-Fi |
| Hardware | ทดสอบกล้อง ไฟ LED และสถานะขา GPIO 40 ขา |
| Overlays | เปิด/ปิดฮาร์ดแวร์เสริม |

## 4. อัปเดตระบบ

เลือก **System → System Update** ใน rsetup แล้วรอจนเสร็จ จากนั้นรีบูต

```bash
sudo reboot
```

> Radxa เตือนว่าการใช้ `sudo apt update && sudo apt upgrade` อย่างเดียว **อาจอัปเดตไม่ครบ** เพราะแพ็กเกจของบอร์ด (เคอร์เนล ไดรเวอร์ NPU) ต้องอัปเดตตามลำดับที่ rsetup จัดการให้ — ส่วนการติดตั้งโปรแกรมทั่วไปใช้ `sudo apt install` ได้ตามปกติ',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}]', '{"type": "choice", "question": "Radxa แนะนำให้อัปเดตระบบของ DRAGON Q6A ด้วยวิธีใด", "options": ["sudo apt upgrade อย่างเดียว", "sudo rsetup → System → System Update", "เขียนอิมเมจใหม่ทุกสัปดาห์", "ไม่ต้องอัปเดตเลย"], "answer": 1}', 20, 3, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 1), 4, 'cpu-thermal', 'CPU 8 คอร์ และความร้อน', 'ดูโครงสร้างคอร์ 1+3+4 วัดอุณหภูมิทุกโซน และทดสอบขณะทำงานหนัก',
'## CPU แบบ 3 กลุ่ม

QCS6490 แบ่งคอร์เป็น 3 กลุ่ม (big.LITTLE) — คอร์แรงใช้กับงานหนัก คอร์ประหยัดไฟใช้กับงานเบื้องหลัง ระบบสลับงานให้อัตโนมัติ

```bash
nproc
lscpu | grep -E "Model name|MHz"
for c in /sys/devices/system/cpu/cpu[0-9]*; do
  echo "$(basename $c): สูงสุด $(( $(cat $c/cpufreq/cpuinfo_max_freq) / 1000 )) MHz"
done
```

จะเห็นคอร์ 4 ตัวที่ราว 1.9 GHz · 3 ตัวที่ราว 2.4 GHz · และ 1 ตัวที่ราว 2.7 GHz

## วัดอุณหภูมิ

ชิปมีเซนเซอร์อุณหภูมิหลายจุด (CPU แต่ละกลุ่ม GPU NPU ฯลฯ)

```bash
for z in /sys/class/thermal/thermal_zone*; do
  printf "%-28s %5.1f °C\n" "$(cat $z/type)" "$(( $(cat $z/temp) ))e-3"
done
```

## ลองให้ CPU ทำงานหนัก

```bash
sudo apt install -y stress-ng
stress-ng --cpu 8 --timeout 60s &
watch -n 2 "cat /sys/class/thermal/thermal_zone*/temp | sort -n | tail -1"
```

ค่าที่แสดงเป็น **มิลลิองศา** (เช่น `61000` = 61 °C) กด `Ctrl+C` เพื่อออกจาก `watch`

## การระบายความร้อน

- บอร์ดลดความเร็วเองเมื่อร้อนเกิน — งาน AI ต่อเนื่องจะช้าลงถ้าไม่มีการระบายความร้อน
- ติดฮีตซิงก์หรือพัดลม และวางบอร์ดในที่อากาศถ่ายเท · ถ้าต่อพัดลมภายนอก ตั้งการควบคุมได้ที่ `sudo rsetup` → Hardware → **Thermal governor**',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}]', '{"type": "value", "question": "คำสั่ง nproc บน DRAGON Q6A แสดงจำนวนคอร์เท่าใด (ตอบเป็นตัวเลข)", "placeholder": "ตัวเลข", "accept": ["8"]}', 20, 3, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 1), 5, 'level-1-boss', 'ภารกิจบอส: ตรวจสุขภาพเครื่องและ NPU', 'สคริปต์รายงานรุ่น BIOS อุณหภูมิ หน่วยความจำ และทดสอบว่า NPU (Hexagon) พร้อมรับงาน',
'ก่อนเริ่มงาน AI ต้องแน่ใจว่าเครื่องพร้อม — ภารกิจนี้รวมการตรวจทั้งหมดไว้ในสคริปต์เดียว และพิสูจน์ว่า CPU คุยกับ NPU ได้

## ทดสอบช่องทางสื่อสารกับ NPU (FastRPC)

CPU ส่งงานให้ Hexagon ผ่านกลไกชื่อ **FastRPC** — อิมเมจ R2 ขึ้นไปติดตั้งมาให้แล้ว ตรวจด้วย

```bash
ls /dev/fastrpc-*
sudo apt install -y fastrpc-test
fastrpc_test -a v68
```

- ต้องเห็น `/dev/fastrpc-cdsp` (cdsp = Compute DSP ซึ่งเป็นส่วนที่ทำงาน AI)
- `v68` คือรุ่นสถาปัตยกรรม Hexagon ของ QCS6490
- ผลลัพธ์ท้ายสุดควรเป็น `Total tests run: 3 Passed: 3 Failed: 0` และ `RESULT: All applicable tests PASSED`

ถ้าไม่มีอุปกรณ์ `/dev/fastrpc-*` หรือแพ็กเกจหาไม่เจอ ให้ติดตั้ง `sudo apt install fastrpc libcdsprpc1` (ต้องเป็นอิมเมจ Radxa OS ทางการ)

## สคริปต์ตรวจสุขภาพ

```bash
nano ~/health.sh
```

```bash
#!/bin/bash
echo "รุ่น:    $(tr -d ''\0'' < /proc/device-tree/model 2>/dev/null)"
echo "BIOS:   $(sudo dmidecode -s bios-version 2>/dev/null)"
echo "ระบบ:   $(. /etc/os-release; echo $PRETTY_NAME)  เคอร์เนล $(uname -r)"
hot=$(cat /sys/class/thermal/thermal_zone*/temp | sort -n | tail -1)
echo "ร้อนสุด: $((hot / 1000)) °C"
echo "หน่วยความจำ:"; free -h | head -2
echo "พื้นที่:  $(df -h / | awk ''NR==2 {print $3 " / " $2 " (" $5 ")"}'')"
if ls /dev/fastrpc-cdsp >/dev/null 2>&1; then echo "NPU:    พร้อม (/dev/fastrpc-cdsp)"; else echo "NPU:    ไม่พบอุปกรณ์!"; fi
```

```bash
chmod +x ~/health.sh
~/health.sh
```

ผ่านภารกิจนี้แล้วคุณจบด่าน 1 — ด่าน 2 จะคุม GPIO และอ่านภาพจากกล้อง',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}]', '{"type": "value", "question": "fastrpc_test -a v68 รายงานว่า Passed กี่ข้อ (ตอบเป็นตัวเลข)", "placeholder": "ตัวเลข", "accept": ["3"]}', 30, 5, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 2), 1, 'python-venv', 'Python virtual environment และ OpenCV', 'ตั้งสภาพแวดล้อม Python ที่ใช้ได้ทั้งแพ็กเกจระบบและไลบรารี AI',
'Ubuntu 24.04 ขึ้นไป **ไม่ให้** `pip install` ลงระบบโดยตรง (ขึ้น error `externally-managed-environment`) — ต้องสร้าง **virtual environment** แยก

## ติดตั้งและสร้าง venv

```bash
sudo apt install -y python3-venv python3-opencv python3-periphery v4l-utils gpiod
python3 -m venv --system-site-packages ~/venv
source ~/venv/bin/activate
python -V
```

- `--system-site-packages` ให้ venv มองเห็น OpenCV และ python-periphery ที่ติดตั้งผ่าน `apt`
- `python -V` ควรได้ Python 3.12 ขึ้นไป (ใช้ตอนเลือกไฟล์ wheel ของ NPU ในด่าน 3)

## เปิดใช้อัตโนมัติทุกครั้งที่เข้าเครื่อง

```bash
echo ''source ~/venv/bin/activate'' >> ~/.bashrc
```

## ทดสอบ

```bash
python -c "import cv2, numpy, periphery; print(''OpenCV'', cv2.__version__, ''| NumPy'', numpy.__version__)"
```

## ติดตั้งไลบรารีเพิ่มใน venv

```bash
pip install paho-mqtt flask
```

> ออกจาก venv ด้วย `deactivate` · ถ้าเปิด Terminal ใหม่แล้วไม่มี `(venv)` นำหน้า ให้พิมพ์ `source ~/venv/bin/activate`',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}]', '{"type": "choice", "question": "ทำไมสร้าง venv ด้วยตัวเลือก --system-site-packages", "options": ["ให้ Python เร็วขึ้น", "ให้ venv ใช้แพ็กเกจที่ติดตั้งผ่าน apt ได้ เช่น OpenCV", "เพื่อลบ Python ของระบบ", "เพื่อใช้ Python 2"], "answer": 1}', 20, 5, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 2), 2, 'gpio-periphery', 'GPIO ด้วย python-periphery', 'ต่อไฟจราจรและสวิตช์กับขา 40 ขา แล้วสั่งงานผ่าน /dev/gpiochip4',
'GPIO ของ Q6A อยู่บนชิป Qualcomm — ใช้ผ่าน **character device** `/dev/gpiochip4` โดยหมายเลขสาย (line) **เท่ากับเลข GPIO_xx** ในผังขา เช่น ขา 7 คือ GPIO_96 → line 96 · Radxa แนะนำไลบรารี **python-periphery**

## ต่อสาย (ระดับสัญญาณ 3.3 V)

| อุปกรณ์ | ขาโมดูล | ขาบอร์ด (ตำแหน่ง) | GPIO / line |
|---|---|---|---|
| ไฟจราจร | R | ขา 12 | GPIO_97 → 97 |
| | Y | ขา 35 | GPIO_100 → 100 |
| | G | ขา 38 | GPIO_98 → 98 |
| | GND | ขา 39 | GND |
| สวิตช์ชน (KS0021) | S | ขา 40 | GPIO_99 → 99 |
| | V / + | ขา 17 | 3.3V |
| | G / − | ขา 34 | GND |

> ปิดเครื่องก่อนต่อสายทุกครั้ง · ห้ามต่อขาใดเข้า 5V (ขา 2 และ 4)

## ตรวจว่าขาว่าง

```bash
(sudo gpioinfo -c gpiochip4 2>/dev/null || sudo gpioinfo gpiochip4) | grep -E "line +(97|98|99|100):"
```

(คำสั่งแรกสำหรับ libgpiod รุ่น 2 ซึ่งมากับ Ubuntu 24.04 ขึ้นไป คำสั่งหลังสำหรับรุ่นเก่า) — ขาที่ว่างจะไม่มีชื่อผู้ใช้งานกำกับ (รุ่นเก่าแสดง `unused`) ถ้าขึ้นชื่อไดรเวอร์อื่นในเครื่องหมายคำพูดหรือคำว่า `used` แปลว่าถูกใช้อยู่ ให้ย้ายไปขาอื่นจากผังขาบนหน้าเอกสาร Radxa เช่น ขา 13/15 (GPIO_0/1) หรือ 16/18 (GPIO_26/27) แล้วแก้เลข line ในโค้ด

## โค้ด (`~/traffic.py`)

```python
import time
from periphery import GPIO

CHIP = "/dev/gpiochip4"
red, yellow, green = (GPIO(CHIP, n, "out") for n in (97, 100, 98))
button = GPIO(CHIP, 99, "in")
lights = [green, yellow, red]
step = 0
last = button.read()

def show(i):
    for k, led in enumerate(lights):
        led.write(k == i)

show(step)
try:
    while True:
        now = button.read()
        if last and not now:              # เปลี่ยนจาก HIGH เป็น LOW = เพิ่งกด
            step = (step + 1) % 3
            show(step)
            print("ไฟดวงที่", step)
            time.sleep(0.05)              # กันสัญญาณเด้ง
        last = now
        time.sleep(0.01)
finally:
    for g in (red, yellow, green, button):
        g.close()                         # คืนขาให้ระบบเมื่อจบโปรแกรม
```

```bash
sudo ~/venv/bin/python ~/traffic.py
```

กดสวิตช์แล้วไฟเลื่อน เขียว → เหลือง → แดง · หยุดด้วย `Ctrl+C`

## ทำไมต้อง sudo

ไฟล์ `/dev/gpiochip4` เข้าถึงได้เฉพาะผู้ดูแลระบบโดยค่าเริ่มต้น — งานจริงจะรันเป็น service ของระบบ (ภารกิจ systemd) จึงไม่ต้องพิมพ์ sudo เอง

> สวิตช์ KS0021 บางล็อตให้สัญญาณกลับด้าน (กด = HIGH) ถ้าไฟเลื่อนตอนปล่อยแทนตอนกด ให้สลับเงื่อนไขเป็น `if not last and now:`',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Keyestudio Collision Sensor Module (KS0021)", "slug": "keyestudio-ks0021"}]', '{"type": "value", "question": "ขาตำแหน่งที่ 7 ของ header คือ GPIO_96 ต้องใช้หมายเลข line ใดใน GPIO(\"/dev/gpiochip4\", ?, ...)", "placeholder": "ตัวเลข", "accept": ["96"]}', 20, 6, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 2), 3, 'usb-camera', 'อ่านภาพจากกล้อง USB ด้วย OpenCV', 'หาอุปกรณ์กล้องท่ามกลาง /dev/video หลายตัว จับภาพ และวัด FPS',
'Q6A มีอุปกรณ์วิดีโอภายในหลายตัว (ตัวถอดรหัสวิดีโอ ช่อง MIPI CSI) จึงมี `/dev/video*` หลายไฟล์ — ต้องหาให้เจอว่าตัวไหนคือกล้อง USB

## หากล้อง

```bash
v4l2-ctl --list-devices
```

มองหาชื่อกล้องของคุณ (เช่น `USB Camera` หรือชื่อยี่ห้อ) แล้วจดไฟล์แรกใต้ชื่อนั้น เช่น `/dev/video2`

## จับภาพและวัดความเร็ว (`~/cam_test.py`)

```python
import sys
import time
import cv2

DEV = sys.argv[1] if len(sys.argv) > 1 else "/dev/video0"   # ใส่ไฟล์กล้องของคุณ
cap = cv2.VideoCapture(DEV, cv2.CAP_V4L2)
cap.set(cv2.CAP_PROP_FOURCC, cv2.VideoWriter_fourcc(*"MJPG"))  # กล้อง USB ส่วนใหญ่ส่ง MJPG ได้เร็วกว่า
cap.set(cv2.CAP_PROP_FRAME_WIDTH, 640)
cap.set(cv2.CAP_PROP_FRAME_HEIGHT, 480)
if not cap.isOpened():
    raise SystemExit(f"เปิด {DEV} ไม่ได้ — ตรวจด้วย v4l2-ctl --list-devices")

n, t0 = 0, time.time()
while n < 60:
    ok, frame = cap.read()
    if ok:
        n += 1
print("ขนาดภาพ:", frame.shape, f"| {n / (time.time() - t0):.1f} FPS")
cv2.imwrite("snap.jpg", frame)
cap.release()
```

```bash
python ~/cam_test.py /dev/video2
```

ดูภาพบนคอมพิวเตอร์ของคุณด้วย `scp radxa@192.168.x.x:~/snap.jpg .`

## ทำความเข้าใจ

- `cap.read()` คืนค่า `(ok, frame)` — `frame` เป็น NumPy array ขนาด (สูง, กว้าง, 3) เรียงสีแบบ **BGR**
- `CAP_V4L2` บอก OpenCV ให้ใช้ไดรเวอร์กล้องของ Linux โดยตรง
- กล้อง MIPI CSI (เช่น Radxa Camera 8M 219) ใช้ไดรเวอร์คนละแบบกับกล้อง USB — แล็บนี้ใช้กล้อง USB เพราะเสียบแล้วใช้ได้ทันที',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}, {"name": "กล้อง USB Supereyes Y002", "slug": "supereyes-y002"}]', '{"type": "choice", "question": "ทำไมต้องใช้ v4l2-ctl --list-devices ก่อนเปิดกล้องบน Q6A", "options": ["เพื่อติดตั้งไดรเวอร์กล้อง", "เพราะมี /dev/video หลายตัว ต้องหาว่าตัวไหนคือกล้อง USB", "เพื่อเปลี่ยนความละเอียด", "เพื่อเปิด NPU"], "answer": 1}', 20, 6, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 2), 4, 'systemd-service', 'ให้โปรแกรมทำงานเองด้วย systemd', 'รันสคริปต์ Python เป็น service เริ่มเองเมื่อเปิดเครื่อง เริ่มใหม่เมื่อล่ม และดู log',
'โปรแกรมที่รันจาก SSH จะหยุดเมื่อปิดหน้าต่าง — อุปกรณ์ Edge AI จริงต้องเป็น **service** ของ systemd

## สร้างไฟล์ service

```bash
sudo nano /etc/systemd/system/traffic.service
```

```ini
[Unit]
Description=Traffic light demo
After=network-online.target

[Service]
ExecStart=/home/radxa/venv/bin/python /home/radxa/traffic.py
WorkingDirectory=/home/radxa
Restart=on-failure
RestartSec=5
Environment=PYTHONUNBUFFERED=1

[Install]
WantedBy=multi-user.target
```

ไม่ได้ระบุ `User=` service จึงรันด้วยสิทธิ์ root — เข้าถึง `/dev/gpiochip4` ได้ (ถ้าเปลี่ยนชื่อผู้ใช้ไปแล้ว แก้ `/home/radxa` ให้ตรง)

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

ข้อความจาก `print()` จะแสดงที่นี่ (`PYTHONUNBUFFERED=1` ทำให้แสดงทันทีไม่ค้างในบัฟเฟอร์) · กด `Ctrl+C` เพื่อออก

## หยุด / ปิดการเริ่มอัตโนมัติ

```bash
sudo systemctl stop traffic.service
sudo systemctl disable traffic.service
```

> ทดสอบด้วยการรีบูต (`sudo reboot`) — หลังบูตเสร็จ กดสวิตช์แล้วไฟต้องเลื่อนได้เลยโดยไม่ต้องเข้า SSH',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}]', '{"type": "choice", "question": "คำสั่งใดดู log ของ traffic.service แบบสด", "options": ["systemctl log traffic", "journalctl -u traffic.service -f", "cat /var/log/traffic", "tail traffic.py"], "answer": 1}', 20, 6, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 2), 5, 'level-2-boss', 'ภารกิจบอส: กล้องตรวจจับความเคลื่อนไหว', 'OpenCV ตรวจการเคลื่อนไหว ไฟเตือนผ่าน GPIO บันทึกภาพพร้อมเวลา และทำงานเป็น service',
'รวมกล้อง GPIO และ systemd เป็นกล้องเฝ้าระวังที่ทำงานเองตลอดเวลา

- ปกติไฟ **เขียว** · พบการเคลื่อนไหว → ไฟ **แดง** 3 วินาที + บันทึกภาพลง `~/captures/` (ไม่เกิน 1 ภาพต่อ 5 วินาที)
- กดสวิตช์ → ไฟ **เหลือง** = โหมดหยุดเฝ้าชั่วคราว (กดอีกครั้งเพื่อกลับมาเฝ้า)
- ลบภาพที่เก่ากว่า 7 วันอัตโนมัติ

## โค้ด (`~/guard.py`)

```python
import time
from datetime import datetime
from pathlib import Path
import cv2
from periphery import GPIO

DEV = "/dev/video0"                      # แก้เป็นกล้องของคุณ
CHIP = "/dev/gpiochip4"
red, yellow, green = (GPIO(CHIP, n, "out") for n in (97, 100, 98))
button = GPIO(CHIP, 99, "in")
OUT = Path("/home/radxa/captures")
OUT.mkdir(exist_ok=True)

cap = cv2.VideoCapture(DEV, cv2.CAP_V4L2)
cap.set(cv2.CAP_PROP_FRAME_WIDTH, 640)
cap.set(cv2.CAP_PROP_FRAME_HEIGHT, 480)

def prep(f):
    return cv2.GaussianBlur(cv2.cvtColor(f, cv2.COLOR_BGR2GRAY), (21, 21), 0)

def cleanup(days=7):
    limit = time.time() - days * 86400
    for p in OUT.glob("*.jpg"):
        if p.stat().st_mtime < limit:
            p.unlink()

ok, f = cap.read()
prev = prep(f)
paused, last_btn = False, button.read()
alert_until = last_save = last_clean = 0.0
while True:
    ok, f = cap.read()
    if not ok:
        time.sleep(0.1)
        continue
    now = time.time()
    btn = button.read()
    if last_btn and not btn:
        paused = not paused
        print("หยุดเฝ้า" if paused else "กลับมาเฝ้า")
    last_btn = btn

    cur = prep(f)
    _, mask = cv2.threshold(cv2.absdiff(prev, cur), 25, 255, cv2.THRESH_BINARY)
    prev = cur
    if not paused and cv2.countNonZero(mask) / mask.size > 0.01:
        alert_until = now + 3
        if now - last_save > 5:
            name = OUT / f"{datetime.now():%Y%m%d-%H%M%S}.jpg"
            cv2.imwrite(str(name), f)
            last_save = now
            print("บันทึก", name)
    if now - last_clean > 3600:
        cleanup()
        last_clean = now

    alerting = now < alert_until
    red.write(alerting)
    yellow.write(paused and not alerting)
    green.write(not paused and not alerting)
```

## ขั้นตอน

1. ทดสอบ `sudo ~/venv/bin/python ~/guard.py` — เดินผ่านหน้ากล้องแล้วไฟแดงติด
2. ถ้าทำงานถูกต้อง หยุด `traffic.service` เดิม (`sudo systemctl disable --now traffic.service`) เพราะใช้ขาเดียวกัน
3. สร้าง `guard.service` แบบเดียวกับภารกิจที่แล้ว เปลี่ยน `ExecStart` เป็น `guard.py`
4. รีบูต แล้วตรวจว่ากล้องเฝ้าเองโดยไม่ต้องเข้า SSH

ผ่านภารกิจนี้แล้วคุณจบด่าน 2 — ด่าน 3 จะส่งภาพให้ NPU วิเคราะห์ว่า "เห็นอะไร" ไม่ใช่แค่ "มีอะไรขยับ"',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}, {"name": "กล้อง USB Supereyes Y002", "slug": "supereyes-y002"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Keyestudio Collision Sensor Module (KS0021)", "slug": "keyestudio-ks0021"}]', '{"type": "choice", "question": "ถ้ามีการเคลื่อนไหวต่อเนื่อง 20 วินาที (ไม่ได้กดหยุดเฝ้า) จะบันทึกภาพได้ประมาณกี่ภาพ", "options": ["1 ภาพ", "ประมาณ 4 ภาพ", "20 ภาพ", "ทุกเฟรม"], "answer": 1}', 30, 11, 35, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 3), 1, 'npu-first-run', 'รันโมเดลแรกบน NPU', 'รู้จัก QAIRT / QNN และรัน ResNet50 ที่ผ่าน quantize แล้วบน Hexagon ด้วย qnn-net-run',
'## รู้จักชุดซอฟต์แวร์ AI ของ Qualcomm

| ชื่อ | หน้าที่ |
|---|---|
| **QAIRT** (Qualcomm AI Runtime) | ชุดเครื่องมือรวม — แปลงโมเดล และรันบน CPU / GPU / NPU |
| **QNN** (AI Engine Direct) | ไลบรารีรันโมเดลระดับล่าง — **HTP backend** (`libQnnHtp.so`) คือการรันบน NPU |
| **Context binary** (`.bin`) | โมเดลที่คอมไพล์ล่วงหน้าเฉพาะชิป โหลดแล้วรันได้ทันที |
| **Quantization** | แปลงตัวเลขในโมเดลจากทศนิยม 32 บิตเป็นจำนวนเต็ม 8 บิต — เล็กลง 4 เท่า และ NPU คำนวณเร็วมาก แลกกับความแม่นยำที่ลดลงเล็กน้อย |

การแปลงโมเดลทำบนคอมพิวเตอร์ x86 (หรือบน Qualcomm AI Hub ในด่าน 4) ส่วน **บอร์ดทำหน้าที่รัน** — ภารกิจนี้ใช้โมเดลที่ Radxa แปลงไว้ให้แล้ว

## ดาวน์โหลดโมเดลตัวอย่าง

```bash
source ~/venv/bin/activate
pip install modelscope
modelscope download --model radxa/resnet50_qairt --local_dir ./resnet50_qairt
```

## รันบน NPU

```bash
export PRODUCT_SOC=6490
cd resnet50_qairt/${PRODUCT_SOC}
chmod +x qnn-net-run
./qnn-net-run --backend ./libQnnHtp.so \
  --retrieve_context ./resnet50_aimet_quantized_${PRODUCT_SOC}.bin \
  --input_list ./test_list.txt --output_dir output_bin
```

- `--backend ./libQnnHtp.so` — เลือก NPU (HTP = Hexagon Tensor Processor)
- `--retrieve_context` — โหลดโมเดลที่คอมไพล์แล้ว (ResNet50 ผ่าน quantize ด้วย AIMET)
- `--input_list` — รายการภาพทดสอบ 4 ภาพ (เตรียมเป็นข้อมูลดิบไว้แล้ว)

## ดูผลการจำแนก

```bash
cd ../scripts
python3 show_resnet50_classifications.py --input_list ../${PRODUCT_SOC}/test_list.txt \
  -o ../${PRODUCT_SOC}/output_bin/ --labels_file ../data/imagenet_classes.txt
```

จะได้ 4 บรรทัด — ชื่อไฟล์ภาพ คะแนน หมายเลขคลาส และชื่อสิ่งที่โมเดลทาย (จาก 1,000 ชนิดของ ImageNet)

> ถ้าคำสั่ง `modelscope download` ไม่รู้จัก `--local_dir` ให้ลอง `--local` แทน (ชื่อตัวเลือกต่างกันตามเวอร์ชัน)',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}]', '{"type": "value", "question": "ภาพแรกในผลลัพธ์ (ILSVRC2012_val_00003441) โมเดลทายว่าเป็นอะไร (ตอบเป็นภาษาอังกฤษตามที่แสดง)", "placeholder": "ชื่อคลาส", "accept": ["acoustic guitar", "acousticguitar"]}', 20, 11, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 3), 2, 'qai-appbuilder', 'ติดตั้ง QAI AppBuilder', 'ไลบรารี Python ของ Qualcomm สำหรับรันโมเดลบน NPU และตัวอย่างจำแนกภาพ Inception v3',
'**QAI AppBuilder** ห่อ QNN ให้ใช้จาก Python ได้ในไม่กี่บรรทัด และแพ็ก `libQnnHtp.so` พร้อมไลบรารีฝั่ง Hexagon มาในไฟล์ wheel — ไม่ต้องติดตั้ง QAIRT SDK เต็มบนบอร์ด

## 1. ติดตั้ง

ใช้ venv จากด่าน 2 (Python 3.12 บน Ubuntu 24.04)

```bash
source ~/venv/bin/activate
pip install https://github.com/qualcomm/qai-appbuilder/releases/download/v2.48.40/qai_appbuilder-2.48.40-cp312-cp312-manylinux_2_39_aarch64.whl
python -c "import qai_appbuilder; print(qai_appbuilder.__file__)"
```

- `cp312` = Python 3.12 — ถ้า `python -V` ของคุณเป็นเวอร์ชันอื่น (เช่น Ubuntu 26.04) เลือกไฟล์ที่ตรงกันจาก https://github.com/qualcomm/qai-appbuilder/releases
- บอกตำแหน่งไลบรารี Hexagon ให้ระบบ (ใส่ใน `~/.bashrc` ด้วย จะได้ไม่ต้องพิมพ์ใหม่)

```bash
export ADSP_LIBRARY_PATH=$(python3 -c "import os, qai_appbuilder; print(os.path.join(os.path.dirname(qai_appbuilder.__file__), ''libs''))")
echo "export ADSP_LIBRARY_PATH=$ADSP_LIBRARY_PATH" >> ~/.bashrc
```

## 2. รันตัวอย่าง Inception v3

```bash
pip install requests tqdm qai-hub py3-wget Pillow torch torchvision
git clone https://github.com/qualcomm/qai-appbuilder.git
cd qai-appbuilder/samples
python3 run_inference.py --list
python3 run_inference.py --model inception_v3 --args "--chipset 6490"
```

- `--chipset 6490` — บอกให้ดาวน์โหลดโมเดลเวอร์ชันที่คอมไพล์สำหรับ QCS6490 จาก Qualcomm AI Hub
- โมเดลถูกเก็บไว้ที่ `samples/models/computer_vision/image_classification/inception_v3/models/inception_v3.bin` พร้อมไฟล์ชื่อคลาส `imagenet_classes.txt` — **จำตำแหน่งนี้ไว้** ภารกิจถัดไปใช้ต่อ
- ผลลัพธ์คือ **Top 5 predictions** ของภาพตัวอย่าง พร้อมความน่าจะเป็น

## ลองตัวอย่างอื่น

`run_inference.py --list` แสดงโมเดลทั้งหมด ที่รองรับ QCS6490 เช่น `googlenet`, `yolov8_det` (ตรวจจับวัตถุ) และ `real_esrgan_x4plus` (ขยายภาพให้คมชัด 4 เท่า)

> ไลบรารี `torch` ใหญ่หลายร้อย MB ใช้เวลาติดตั้งนาน — ตัวอย่างใช้ torch เตรียมภาพเท่านั้น ภารกิจถัดไปเราจะเขียนโค้ดที่ใช้แค่ OpenCV และ NumPy',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}]', '{"type": "choice", "question": "อาร์กิวเมนต์ --chipset 6490 ในตัวอย่าง QAI AppBuilder ใช้ทำอะไร", "options": ["ตั้งความเร็ว CPU เป็น 6490 MHz", "เลือกโมเดลเวอร์ชันที่คอมไพล์สำหรับชิป QCS6490", "จำกัดภาพไม่เกิน 6490 ภาพ", "เปิด Wi-Fi ช่อง 6490"], "answer": 1}', 20, 11, 30, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 3), 3, 'npu-camera-python', 'เขียน Python เรียก NPU เองกับภาพจากกล้อง', 'นำโมเดล Inception v3 มาจำแนกภาพสดจากกล้อง USB และวัดเวลาที่ NPU ใช้ต่อภาพ',
'ถึงเวลาเขียนโค้ด AI ของตัวเอง — ใช้รูปแบบเดียวกับตัวอย่าง QAI AppBuilder แต่เตรียมภาพด้วย OpenCV และรับภาพจากกล้องแทนไฟล์

## 1. คัดลอกโมเดลมาไว้ที่เดียว

```bash
mkdir -p ~/models
cp ~/qai-appbuilder/samples/models/computer_vision/image_classification/inception_v3/models/inception_v3.bin ~/models/
cp ~/qai-appbuilder/samples/models/computer_vision/image_classification/inception_v3/models/imagenet_classes.txt ~/models/
```

(ถ้าโคลน `qai-appbuilder` ไว้ที่อื่น ให้แก้เส้นทางตาม)

## 2. โมดูลจำแนกภาพ

```python
# ไฟล์ ~/npu_classifier.py — จำแนกภาพด้วย Inception v3 บน NPU (รูปแบบเดียวกับตัวอย่าง QAI AppBuilder)
import numpy as np
import cv2
from qai_appbuilder import QNNContext, Runtime, LogLevel, ProfilingLevel, PerfProfile, QNNConfig

class Classifier(QNNContext):
    def Inference(self, input_data):
        return super().Inference([input_data])[0]

class NpuClassifier:
    def __init__(self, model_path, labels_path, size=224):
        QNNConfig.Config(Runtime.HTP, LogLevel.WARN, ProfilingLevel.BASIC)   # HTP = NPU ของ Qualcomm
        self.model = Classifier("classifier", model_path)
        self.labels = [s.strip() for s in open(labels_path, encoding="utf-8")]
        self.size = size

    def preprocess(self, frame_bgr):
        h, w = frame_bgr.shape[:2]
        scale = self.size / min(h, w)                                       # ย่อด้านสั้นเหลือ 224
        img = cv2.resize(frame_bgr, (round(w * scale), round(h * scale)), interpolation=cv2.INTER_AREA)
        h, w = img.shape[:2]
        top, left = (h - self.size) // 2, (w - self.size) // 2              # ตัดกลางภาพ 224×224
        img = img[top:top + self.size, left:left + self.size]
        img = cv2.cvtColor(img, cv2.COLOR_BGR2RGB).astype(np.float32) / 255.0
        return img[np.newaxis, ...]                                         # (1, 224, 224, 3) แบบ NHWC

    def classify(self, frame_bgr, top=3):
        x = self.preprocess(frame_bgr)
        PerfProfile.SetPerfProfileGlobal(PerfProfile.BURST)                 # เร่ง NPU เต็มกำลังระหว่างคำนวณ
        logits = np.array(self.model.Inference(x)).reshape(-1)
        PerfProfile.RelPerfProfileGlobal()
        prob = np.exp(logits - logits.max())
        prob /= prob.sum()                                                  # softmax → ความน่าจะเป็น
        idx = prob.argsort()[::-1][:top]
        return [(self.labels[i], float(prob[i])) for i in idx]
```

## 3. ทดสอบกับกล้อง (`~/npu_cam.py`)

```python
import time
import cv2
from npu_classifier import NpuClassifier

clf = NpuClassifier("/home/radxa/models/inception_v3.bin", "/home/radxa/models/imagenet_classes.txt")
cap = cv2.VideoCapture("/dev/video0", cv2.CAP_V4L2)   # แก้เป็นกล้องของคุณ
times = []
for _ in range(30):
    ok, frame = cap.read()
    if not ok:
        continue
    t0 = time.perf_counter()
    result = clf.classify(frame)
    times.append((time.perf_counter() - t0) * 1000)
    name, p = result[0]
    print(f"{name:<24} {p:5.1%}   ({times[-1]:.1f} ms)")
cap.release()
print(f"เฉลี่ย {sum(times) / len(times):.1f} ms ต่อภาพ (รวมเตรียมภาพ)")
```

```bash
cd ~ && python npu_cam.py
```

หันกล้องไปที่แก้วกาแฟ คีย์บอร์ด หรือขวดน้ำ — ชื่อที่ได้เป็นภาษาอังกฤษตาม 1,000 ชนิดของ ImageNet (เช่น `coffee mug`, `computer keyboard`, `water bottle`)

## เข้าใจโค้ด

- **NHWC** = (จำนวนภาพ, สูง, กว้าง, ช่องสี) — รูปแบบข้อมูลที่โมเดลจาก AI Hub ต้องการ ตัวอย่างของ Qualcomm ก็แปลง (`transpose`) เป็นรูปแบบนี้เช่นกัน
- ค่าสีหารด้วย 255 ให้อยู่ช่วง 0–1 · ตัดกลางภาพ 224×224 เหมือนตัวอย่างต้นฉบับ
- `PerfProfile.BURST` ขอให้ NPU ทำงานความถี่สูงสุดระหว่างคำนวณ แล้วคืนค่าปกติหลังเสร็จ

> ถ้าผลลัพธ์ดูสุ่ม (ทายผิดตลอดทั้งที่วัตถุชัด) ให้เปิดไฟล์ `inception_v3.py` ในโฟลเดอร์ตัวอย่างเทียบขั้นตอนเตรียมภาพ — เวอร์ชันโมเดลใหม่อาจเปลี่ยนรูปแบบข้อมูลเข้า',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}, {"name": "กล้อง USB Supereyes Y002", "slug": "supereyes-y002"}]', '{"type": "range", "question": "เวลาเฉลี่ยต่อภาพ (ms) ที่โปรแกรมของคุณรายงาน", "placeholder": "เช่น 12.5", "unit": "ms", "min": 0.5, "max": 1000}', 20, 11, 30, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 3), 4, 'tflite-delegate', 'TFLite delegate: ส่งงานโมเดล TFLite ให้ NPU', 'รันโมเดล TensorFlow Lite แบบ quantize ผ่าน QNN delegate และเข้าใจว่า delegate คืออะไร',
'โมเดล AI จำนวนมากเผยแพร่เป็นไฟล์ **TensorFlow Lite** (`.tflite`) — แทนที่จะแปลงเป็น context binary ใหม่ เราใช้ **delegate** ให้ TFLite ส่งส่วนที่ NPU ทำได้ไปรันบน Hexagon ส่วนที่เหลือรันบน CPU ตามเดิม

## ดาวน์โหลดตัวอย่าง (Inception v3 แบบ quantize)

```bash
source ~/venv/bin/activate
modelscope download --model radxa/Inception_v3_qairt_tflite_delegate --local_dir ./Inception_v3_qairt_tflite_delegate
cd Inception_v3_qairt_tflite_delegate
```

## รันผ่าน delegate บน NPU

```bash
chmod +x qtld-net-run
export LD_LIBRARY_PATH=$(pwd)/libs:$LD_LIBRARY_PATH
export ADSP_LIBRARY_PATH=$(pwd)/libs
./qtld-net-run --model inception_v3_quant.tflite --input input_list.txt --output outputs --backend htp
```

- `--backend htp` — ส่งงานให้ NPU
- `LD_LIBRARY_PATH` บอกตำแหน่งไลบรารีฝั่ง CPU · `ADSP_LIBRARY_PATH` บอกตำแหน่งไลบรารีที่ต้องโหลดเข้า Hexagon

## ดูผล

```bash
cd scripts
python3 show_inceptionv3_classifications.py --input_list ../input_list.txt -o ../outputs --labels_file ../data/imagenet_slim_labels.txt
```

ได้ชื่อคลาสพร้อมความมั่นใจ 0–1 ของภาพทดสอบชุดเดียวกับภารกิจรันโมเดลแรก — เทียบกับผลของ ResNet50 ว่าทายเหมือนกันไหม

## เลือกวิธีไหนดี

| วิธี | เหมาะกับ |
|---|---|
| Context binary (`.bin`) ผ่าน QNN / AppBuilder | เร็วที่สุด โหลดไว เมื่อมีโมเดลที่คอมไพล์สำหรับ QCS6490 แล้ว |
| TFLite + QNN delegate | มีโมเดล `.tflite` อยู่แล้ว อยากรันเร็วขึ้นโดยไม่ต้องแปลง |
| CPU ล้วน (เช่น OpenCV DNN, ONNX Runtime) | ทดลองเร็ว ๆ หรือโมเดลที่ NPU ไม่รองรับ |

> โมเดลที่ quantize เป็นจำนวนเต็ม 8 บิตจะได้ประโยชน์จาก NPU มากที่สุด — โมเดลทศนิยม 32 บิตอาจถูกส่งกลับไปรันบน CPU บางส่วนหรือทั้งหมด',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}]', '{"type": "choice", "question": "TFLite delegate ทำหน้าที่อะไร", "options": ["แปลงภาพเป็น JPEG", "ส่งส่วนของโมเดลที่ฮาร์ดแวร์เร่งความเร็วรองรับไปรันบน NPU ส่วนที่เหลือรันบน CPU", "ดาวน์โหลดโมเดลจากอินเทอร์เน็ต", "ลดความละเอียดกล้อง"], "answer": 1}', 20, 12, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 3), 5, 'level-3-boss', 'ภารกิจบอส: กล้องจำแนกวัตถุด้วย NPU', 'จำแนกภาพสดทุกวินาที ไฟเขียวเมื่อเจอวัตถุเป้าหมาย บันทึกผลลง CSV และหน้าเว็บดูสถานะ',
'สร้างกล้องที่ "เข้าใจ" ว่าเห็นอะไร — เช่น เตือนเมื่อแก้วกาแฟถูกวางบนโต๊ะ หรือเมื่อมีขวดน้ำในจุดตรวจ

- จำแนกภาพจากกล้องทุก 1 วินาทีบน NPU (ใช้ `npu_classifier.py` จากภารกิจก่อน)
- ไฟ **เขียว** = เจอวัตถุเป้าหมาย (ความมั่นใจเกิน 40%) · **เหลือง** = เจออย่างอื่นที่มั่นใจ · **แดง** = ไม่แน่ใจ
- บันทึกเวลา ชื่อ และความมั่นใจลง `~/detections.csv`
- เปิด `http://<IP ของบอร์ด>:8000` ดูผลล่าสุดพร้อมภาพ

## โค้ด (`~/npu_guard.py`)

```python
import csv
import threading
import time
from datetime import datetime
from pathlib import Path
import cv2
from flask import Flask, Response, jsonify
from periphery import GPIO
from npu_classifier import NpuClassifier

TARGETS = {"coffee mug", "cup", "water bottle"}   # ชื่อคลาส ImageNet ที่ต้องการ
DEV = "/dev/video0"
red, yellow, green = (GPIO("/dev/gpiochip4", n, "out") for n in (97, 100, 98))
clf = NpuClassifier("/home/radxa/models/inception_v3.bin", "/home/radxa/models/imagenet_classes.txt")
LOG = Path("/home/radxa/detections.csv")
state = {"label": "-", "prob": 0.0, "time": "-"}
latest_jpg = b""
lock = threading.Lock()

def lights(r, y, g):
    red.write(r); yellow.write(y); green.write(g)

def vision_loop():
    global latest_jpg
    cap = cv2.VideoCapture(DEV, cv2.CAP_V4L2)
    while True:
        ok, frame = cap.read()
        if not ok:
            time.sleep(0.2)
            continue
        label, prob = clf.classify(frame, top=1)[0]
        if label in TARGETS and prob > 0.4:
            lights(0, 0, 1)
        elif prob > 0.4:
            lights(0, 1, 0)
        else:
            lights(1, 0, 0)
        now = datetime.now().isoformat(timespec="seconds")
        with lock:
            state.update(label=label, prob=round(prob, 3), time=now)
            latest_jpg = cv2.imencode(".jpg", frame)[1].tobytes()
        with LOG.open("a", newline="") as f:
            csv.writer(f).writerow([now, label, f"{prob:.3f}"])
        time.sleep(1)

app = Flask(__name__)

@app.route("/")
def index():
    return (''<meta name="viewport" content="width=device-width"><h2>NPU Camera</h2>''
            ''<img id="i" src="/frame" style="max-width:100%"><p id="s"></p>''
            ''<script>setInterval(async()=>{const d=await (await fetch("/state")).json();''
            ''s.textContent=d.label+" "+(d.prob*100).toFixed(0)+"% @ "+d.time;''
            ''i.src="/frame?"+Date.now()},1000)</script>'')

@app.route("/state")
def get_state():
    with lock:
        return jsonify(state)

@app.route("/frame")
def frame():
    with lock:
        return Response(latest_jpg, mimetype="image/jpeg")

threading.Thread(target=vision_loop, daemon=True).start()
app.run(host="0.0.0.0", port=8000)
```

## ขั้นตอน

1. หยุด service เดิมที่ใช้ขา GPIO เดียวกัน (`sudo systemctl disable --now guard.service`)
2. รัน `cd ~ && sudo -E ~/venv/bin/python npu_guard.py` (`-E` ส่งค่า `ADSP_LIBRARY_PATH` ไปด้วย)
3. วางแก้วกาแฟหน้ากล้อง — ไฟเขียวติด และหน้าเว็บแสดงชื่อพร้อมเปอร์เซ็นต์
4. ทำเป็น service — เพิ่มบรรทัด `Environment=ADSP_LIBRARY_PATH=...` (ค่าเดียวกับใน `~/.bashrc`) ในไฟล์ service

> Inception v3 รู้จัก 1,000 ชนิดของ ImageNet ซึ่งไม่มีทุกอย่างในชีวิตจริง — ด่าน 4 จะใช้โมเดล **ตรวจจับวัตถุ** ที่บอกได้ทั้งชนิดและตำแหน่งของหลายวัตถุในภาพเดียว',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}, {"name": "กล้อง USB Supereyes Y002", "slug": "supereyes-y002"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}]', '{"type": "choice", "question": "ถ้าโมเดลทายว่า ''water bottle'' ด้วยความมั่นใจ 25% ไฟดวงใดจะติด", "options": ["เขียว", "เหลือง", "แดง", "ดับทุกดวง"], "answer": 2}', 30, 23, 40, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 4), 1, 'nvme-storage', 'เพิ่มความเร็วด้วย NVMe 2230', 'ใส่ SSD ช่อง M.2 2230 ย้ายระบบไป NVMe และวัดความเร็วเทียบ microSD',
'โมเดล AI ชุดข้อมูล และภาพจากกล้องกินพื้นที่และต้องอ่านเขียนเร็ว — microSD ช้าและสึกเร็ว Q6A มีช่อง **M.2 M Key ขนาด 2230** ให้ใส่ NVMe SSD ได้โดยไม่ต้องมีบอร์ดเสริม

> SSD ต้องเป็นขนาด **2230** (ยาว 30 มม.) — SSD ทั่วไปขนาด 2280 ยาวเกินช่อง

## วัดความเร็ว microSD ไว้เปรียบเทียบ

```bash
sudo apt install -y hdparm
lsblk
sudo hdparm -t /dev/mmcblk1      # แก้เป็นชื่อการ์ดตาม lsblk (มักขึ้นต้นด้วย mmcblk)
```

## ติดตั้ง SSD

1. ปิดเครื่อง ถอดปลั๊ก ใส่ SSD เอียงลงช่อง M.2 แล้วยึดสกรู
2. เปิดเครื่อง ตรวจว่าเห็น SSD

```bash
lsblk | grep nvme
sudo hdparm -t /dev/nvme0n1
```

## ย้ายระบบไป NVMe

วิธีที่ง่ายที่สุดคือเขียนอิมเมจ Radxa OS (ไฟล์ `output_512.img.xz` ตัวเดียวกับที่ใช้กับ microSD) ลง SSD โดยตรง

- ใช้ **balenaEtcher บนคอมพิวเตอร์** ผ่านกล่อง USB-NVMe หรือ
- เขียนจากบนบอร์ดเอง (ขณะบูตจาก microSD):

```bash
xzcat radxa-dragon-q6a_noble_gnome_r2.output_512.img.xz | sudo dd of=/dev/nvme0n1 bs=4M status=progress conv=fsync
```

จากนั้นปิดเครื่อง **ถอด microSD ออก** แล้วเปิดใหม่ — ลำดับการบูตคือ USB → **microSD** → **NVMe** ถ้ายังเสียบการ์ดอยู่ บอร์ดจะบูตจากการ์ดก่อน

> `dd` เขียนทับดิสก์ปลายทางทั้งหมดโดยไม่ถามซ้ำ — ตรวจชื่อ `/dev/nvme0n1` ให้แน่ใจก่อนกด Enter · หลังย้ายระบบ ต้องติดตั้งแพ็กเกจและ venv ใหม่บน SSD (หรือคัดลอกโฟลเดอร์ home มาด้วย `rsync`)',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}]', '{"type": "choice", "question": "ถ้าเสียบทั้ง microSD และ NVMe ที่มีระบบอยู่ทั้งคู่ บอร์ดจะบูตจากที่ใด", "options": ["NVMe", "microSD", "eMMC", "สุ่ม"], "answer": 1}', 20, 27, 30, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 4), 2, 'ai-hub-detection', 'ตรวจจับวัตถุด้วยโมเดลจาก Qualcomm AI Hub', 'รู้จัก AI Hub แปลงโมเดลสำหรับ QCS6490 และรันตัวอย่าง YOLOv8 ตรวจจับวัตถุบน NPU',
'**Qualcomm AI Hub** (https://aihub.qualcomm.com) มีโมเดลกว่า 150 ตัวที่ปรับแต่งสำหรับชิป Qualcomm แล้ว และ **แปลง/quantize/วัดความเร็ว** บนอุปกรณ์จริงในคลาวด์ให้ — ไม่ต้องติดตั้ง QAIRT SDK บนเครื่อง x86 เอง

## 1. ลองตัวอย่างตรวจจับวัตถุบนบอร์ด

ตัวอย่าง `yolov8_det` ของ QAI AppBuilder ดาวน์โหลดโมเดลที่คอมไพล์สำหรับ QCS6490 ให้อัตโนมัติ

```bash
source ~/venv/bin/activate
cd ~/qai-appbuilder/samples
python3 run_inference.py --model yolov8_det --args "--chipset 6490"
```

ผลลัพธ์คือภาพพร้อม **กรอบ** รอบวัตถุแต่ละชิ้น ชื่อชนิด (80 ชนิดของชุดข้อมูล COCO เช่น person, car, bottle) และความมั่นใจ — ต่างจากการจำแนกภาพ (classification) ที่ตอบได้แค่ชื่อเดียวต่อภาพ

## 2. แปลงโมเดลเองด้วย AI Hub (ทำบนคอมพิวเตอร์หรือบอร์ดก็ได้)

1. สมัครที่ https://aihub.qualcomm.com แล้วคัดลอก **API token** จากหน้าตั้งค่า
2. ติดตั้งและตั้งค่า

```bash
pip install qai_hub_models
qai-hub configure --api_token API_TOKEN
```

3. สั่งแปลงโมเดล — ตัวอย่างจากเอกสาร Radxa (Real-ESRGAN ขยายภาพ 4 เท่า)

```bash
export PRODUCT_CHIP=qualcomm-qcs6490-proxy
python3 -m qai_hub_models.models.real_esrgan_x4plus.export --chipset ${PRODUCT_CHIP} \
  --target-runtime qnn_context_binary --height 128 --width 128 --quantize w8a8 --num-calibration-samples 10
```

- `qualcomm-qcs6490-proxy` — อุปกรณ์ในคลาวด์ที่ใช้ชิปตระกูลเดียวกับ Q6A
- `qnn_context_binary` — ได้ไฟล์ `.bin` แบบเดียวกับที่ใช้ในด่าน 3
- `--quantize w8a8` — น้ำหนักและค่ากลาง 8 บิต (เร็วบน NPU)
- เมื่อเสร็จ AI Hub รายงานเวลาประมวลผลต่อภาพ และจำนวน operation ที่รันบน NPU / GPU / CPU — ยิ่งรันบน NPU ครบเท่าไรยิ่งเร็ว

โมเดลอื่นใช้รูปแบบคำสั่งเดียวกัน (`qai_hub_models.models.<ชื่อโมเดล>.export`) — ดูตัวเลือกของแต่ละโมเดลด้วย `--help` และรายชื่อโมเดลทั้งหมดในหน้าเว็บ AI Hub

## เลือกโมเดลอย่างไร

| งาน | ตัวอย่างโมเดลใน AI Hub |
|---|---|
| จำแนกภาพ | mobilenet_v2, inception_v3, resnet50 |
| ตรวจจับวัตถุ | yolov8_det และโมเดลตรวจจับอื่น ๆ |
| ขยายภาพ | real_esrgan_x4plus, quicksrnetmedium |

> ตรวจ **สัญญาอนุญาต (license)** ของโมเดลก่อนนำไปใช้เชิงพาณิชย์ — บางโมเดล (เช่น YOLOv8) ใช้สัญญา AGPL ที่มีเงื่อนไขการเปิดเผยซอร์สโค้ด',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}, {"name": "กล้อง USB Supereyes Y002", "slug": "supereyes-y002"}]', '{"type": "choice", "question": "ต่างกันอย่างไรระหว่างโมเดลจำแนกภาพ (classification) กับโมเดลตรวจจับวัตถุ (detection)", "options": ["ไม่ต่างกัน", "detection บอกได้หลายวัตถุพร้อมตำแหน่งกรอบ ส่วน classification ตอบชื่อเดียวต่อภาพ", "classification ใช้ได้เฉพาะภาพขาวดำ", "detection ไม่ต้องใช้ NPU"], "answer": 1}', 20, 27, 35, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 4), 3, 'mqtt-report', 'ส่งผล AI ขึ้น MQTT', 'Edge AI ที่ดีส่ง ''ผลสรุป'' ไม่ใช่วิดีโอ — publish ผลจำแนกพร้อมสถานะออนไลน์ด้วย Last Will',
'อุปกรณ์ Edge AI ประมวลผลภาพบนเครื่อง แล้วส่งเฉพาะ **ผลสรุป** (เช่น "เจอแก้วกาแฟ 87%") ขึ้นระบบกลาง — ประหยัดเน็ต ตอบสนองเร็ว และรักษาความเป็นส่วนตัวเพราะภาพไม่ออกจากเครื่อง

## โค้ด (`~/mqtt_ai.py`)

```python
import json
import time
import uuid
import cv2
import paho.mqtt.client as mqtt
from npu_classifier import NpuClassifier

BASE = "bs4u/q6a-%012x" % uuid.getnode()        # รหัสเครื่อง กัน topic ชนกับคนอื่น
print("topic:", BASE + "/#")

client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2, client_id=BASE.split("/")[1])
client.will_set(BASE + "/status", "offline", retain=True)   # broker ประกาศแทนเมื่อเครื่องหลุด
client.connect("broker.hivemq.com", 1883, keepalive=60)
client.loop_start()                                         # จัดการเครือข่ายและต่อใหม่ในเธรดเบื้องหลัง
client.publish(BASE + "/status", "online", retain=True)

clf = NpuClassifier("/home/radxa/models/inception_v3.bin", "/home/radxa/models/imagenet_classes.txt")
cap = cv2.VideoCapture("/dev/video0", cv2.CAP_V4L2)
last_label = None
while True:
    ok, frame = cap.read()
    if not ok:
        time.sleep(0.5)
        continue
    label, prob = clf.classify(frame, top=1)[0]
    if prob > 0.4 and label != last_label:                  # ส่งเฉพาะเมื่อสิ่งที่เห็นเปลี่ยนไป
        payload = {"label": label, "prob": round(prob, 3), "ts": int(time.time())}
        client.publish(BASE + "/vision", json.dumps(payload), retain=True)
        print("ส่ง", payload)
        last_label = label
    time.sleep(1)
```

```bash
cd ~ && python mqtt_ai.py
```

## ทดสอบ

1. เปิด https://www.hivemq.com/demos/websocket-client/ → Connect → Subscribe `bs4u/q6a-<รหัส>/#`
2. วางวัตถุต่าง ๆ หน้ากล้อง — ข้อความ `.../vision` เข้ามาเมื่อสิ่งที่เห็นเปลี่ยน
3. หยุดโปรแกรมด้วย `Ctrl+C` แบบไม่บอกลา — ราว 90 วินาทีต่อมา `.../status` เป็น `offline`
4. ทำแดชบอร์ดบนมือถือด้วยแอป **IoT MQTT Panel** แบบเดียวกับแล็บ Pico 2 W / ESP32-S3

## ทำไมส่งเฉพาะเมื่อเปลี่ยน

ถ้าส่งทุกวินาที วันหนึ่งจะได้ 86,400 ข้อความที่ส่วนใหญ่ซ้ำกัน — การส่งเมื่อ **ค่าเปลี่ยน** (report by exception) เป็นหลักการพื้นฐานของระบบ IoT ที่มีอุปกรณ์จำนวนมาก

> `broker.hivemq.com` เป็น broker สาธารณะสำหรับเรียน — ใครรู้ชื่อ topic ก็อ่านได้ ห้ามส่งภาพหรือข้อมูลส่วนบุคคล งานจริงใช้ broker ส่วนตัวที่มีรหัสผ่านและ TLS',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}, {"name": "กล้อง USB Supereyes Y002", "slug": "supereyes-y002"}]', '{"type": "choice", "question": "โค้ดนี้ส่งข้อความ /vision เมื่อใด", "options": ["ทุก 1 วินาที", "เมื่อสิ่งที่เห็นเปลี่ยนไปและมั่นใจเกิน 40%", "เมื่อกดสวิตช์", "เฉพาะตอนเปิดโปรแกรม"], "answer": 1}', 20, 27, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (5, (SELECT id FROM lms_levels WHERE course_id = 5 AND order_index = 4), 4, 'edge-ai-camera-boss', 'ภารกิจบอส: กล้อง Edge AI ที่ทำงานเองทั้งวัน', 'รวม NPU, GPIO, MQTT, บันทึกภาพหลักฐาน และ systemd เป็นอุปกรณ์ Edge AI ที่ใช้งานได้จริง',
'ภารกิจสุดท้าย — สร้างกล้องเฝ้าจุดตรวจอัจฉริยะที่ติดตั้งแล้วลืมได้

- **ประหยัด NPU**: ตรวจการเคลื่อนไหวด้วย CPU ก่อน (เบามาก) แล้วค่อยส่งภาพให้ NPU จำแนก **เฉพาะเมื่อมีอะไรขยับ** หรือทุก 10 วินาที
- เจอวัตถุเป้าหมาย → ไฟ **เขียว** + บันทึกภาพหลักฐานลง `~/evidence/` + ส่ง MQTT `.../alert`
- ไฟ **เหลือง** = กำลังวิเคราะห์ · **แดง** = MQTT หลุด (ยังทำงานและบันทึกภาพต่อได้)
- กดสวิตช์ → ส่งสรุปจำนวนครั้งที่เจอวันนี้เข้า `.../summary`
- รันเป็น systemd service เริ่มเองเมื่อเปิดเครื่อง

## โค้ด (`~/edge_ai.py` ใช้ `npu_classifier.py` จากด่าน 3)

```python
import json
import time
import uuid
from datetime import datetime
from pathlib import Path
import cv2
import paho.mqtt.client as mqtt
from periphery import GPIO
from npu_classifier import NpuClassifier

TARGETS = {"coffee mug", "cup", "water bottle"}
DEV = "/dev/video0"
CHIP = "/dev/gpiochip4"
red, yellow, green = (GPIO(CHIP, n, "out") for n in (97, 100, 98))
button = GPIO(CHIP, 99, "in")
EVIDENCE = Path("/home/radxa/evidence")
EVIDENCE.mkdir(exist_ok=True)
BASE = "bs4u/q6a-%012x" % uuid.getnode()

client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2, client_id=BASE.split("/")[1])
client.will_set(BASE + "/status", "offline", retain=True)
client.on_connect = lambda c, u, f, rc, p: c.publish(BASE + "/status", "online", retain=True)
client.connect_async("broker.hivemq.com", 1883, keepalive=60)   # ไม่ค้างถ้าเน็ตยังไม่มา
client.loop_start()

clf = NpuClassifier("/home/radxa/models/inception_v3.bin", "/home/radxa/models/imagenet_classes.txt")
cap = cv2.VideoCapture(DEV, cv2.CAP_V4L2)
cap.set(cv2.CAP_PROP_FRAME_WIDTH, 640)
cap.set(cv2.CAP_PROP_FRAME_HEIGHT, 480)

def prep(f):
    return cv2.GaussianBlur(cv2.cvtColor(cv2.resize(f, (160, 120)), cv2.COLOR_BGR2GRAY), (9, 9), 0)

ok, f = cap.read()
prev = prep(f)
last_ai = last_alert = 0.0
found_today, today = 0, datetime.now().date()
last_btn = button.read()
print("เริ่มทำงาน topic:", BASE + "/#")

while True:
    ok, frame = cap.read()
    if not ok:
        time.sleep(0.2)
        continue
    now = time.time()
    if datetime.now().date() != today:                 # ขึ้นวันใหม่ — เริ่มนับใหม่
        found_today, today = 0, datetime.now().date()

    cur = prep(frame)
    moving = cv2.countNonZero(cv2.threshold(cv2.absdiff(prev, cur), 25, 255, cv2.THRESH_BINARY)[1]) > cur.size * 0.02
    prev = cur

    hit = False
    if moving or now - last_ai > 10:                  # ใช้ NPU เมื่อจำเป็นเท่านั้น
        last_ai = now
        yellow.write(True)
        label, prob = clf.classify(frame, top=1)[0]
        yellow.write(False)
        hit = label in TARGETS and prob > 0.4
        if hit and now - last_alert > 30:              # แจ้งเตือนไม่ถี่กว่าทุก 30 วินาที
            last_alert = now
            found_today += 1
            path = EVIDENCE / f"{datetime.now():%Y%m%d-%H%M%S}_{label.replace('' '', ''_'')}.jpg"
            cv2.imwrite(str(path), frame)
            client.publish(BASE + "/alert", json.dumps({"label": label, "prob": round(prob, 3), "file": path.name}))
            print("เจอ", label, f"{prob:.0%}", "→", path.name)
        green.write(hit)

    btn = button.read()
    if last_btn and not btn:
        client.publish(BASE + "/summary", json.dumps({"date": str(today), "found": found_today}))
    last_btn = btn
    red.write(not client.is_connected())
```

## ทำเป็น service

```bash
sudo nano /etc/systemd/system/edge-ai.service
```

```ini
[Unit]
Description=Edge AI camera
After=network-online.target

[Service]
ExecStart=/home/radxa/venv/bin/python /home/radxa/edge_ai.py
WorkingDirectory=/home/radxa
Environment=PYTHONUNBUFFERED=1
Environment=ADSP_LIBRARY_PATH=ใส่ค่าเดียวกับใน ~/.bashrc
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl disable --now traffic.service guard.service 2>/dev/null
sudo systemctl daemon-reload
sudo systemctl enable --now edge-ai.service
journalctl -u edge-ai.service -f
```

## ทดสอบให้ผ่าน

1. วางแก้วกาแฟหน้ากล้อง — ไฟเหลืองวาบแล้วเขียวติด ภาพหลักฐานอยู่ใน `~/evidence/` และ MQTT `.../alert` ได้ข้อความ
2. ปล่อยไว้ไม่มีอะไรขยับ — NPU ทำงานแค่ทุก 10 วินาที (ดูจาก log)
3. กดสวิตช์ — `.../summary` แสดงจำนวนครั้งที่เจอวันนี้
4. รีบูตเครื่อง — ระบบกลับมาทำงานเองภายในไม่กี่วินาทีหลังบูต

## ต่อยอด

แทน `NpuClassifier` ด้วยโมเดลตรวจจับวัตถุจากด่าน 4 เพื่อนับคนหรือรถ · หรือฝึกโมเดลของคุณเองแล้วแปลงผ่าน AI Hub ให้รู้จักวัตถุเฉพาะงาน (เช่น ชิ้นงานดี/เสียในสายการผลิต)

ผ่านภารกิจนี้แล้วคุณพิชิตแล็บ Radxa DRAGON Q6A 🎉 รับโบนัสพิชิตแล็บ — ถ่ายคลิปกล้อง Edge AI ของคุณ แล้วโพสต์ในหน้าผลงานได้เลย',
   '[{"name": "Radxa Dragon Q6A (8GB LPDDR5)", "slug": "sbc-rx-rdx-q6a-8g"}, {"name": "กล้อง USB Supereyes Y002", "slug": "supereyes-y002"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Keyestudio Collision Sensor Module (KS0021)", "slug": "keyestudio-ks0021"}]', '{"type": "choice", "question": "ทำไมโค้ดบอสตรวจการเคลื่อนไหวด้วย CPU ก่อน แทนการส่งทุกเฟรมให้ NPU", "options": ["เพราะ NPU ใช้ได้วันละครั้ง", "เพื่อใช้ NPU เฉพาะเมื่อจำเป็น ประหยัดพลังงานและลดความร้อน", "เพราะ CPU แม่นกว่า NPU", "เพราะกล้องส่งภาพให้ NPU ไม่ได้"], "answer": 1}', 40, 55, 45, 'published');
