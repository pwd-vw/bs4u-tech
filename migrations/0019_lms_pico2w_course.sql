-- LMS — แล็บ Raspberry Pi Pico 2 W — IoT ผ่าน Wi-Fi (course id 2) ด่าน 1-4 · 19 ภารกิจ · เหรียญ 17/34/68/136 + โบนัส 45 = 300 · XP 420
-- เปิดใช้งาน (published) ตามที่เจ้าของสั่ง 13 ธ.ค. 2569 · ด่าน 1 ฟรี ด่าน 2-4 ปลดล็อกเมื่อซื้อ Pico 2 W
-- อุปกรณ์และขาเดียวกับแล็บ Pico 2 (ไฟจราจร GP13-15, DHT22 GP22, BMP280 GP4/5, ดิน GP26) · broker สาธารณะ broker.hivemq.com
-- สร้างจาก scratchpad gen_0019.py · apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0019_lms_pico2w_course.sql

UPDATE lms_courses SET status = 'published', completion_coins = 45, completion_xp = 200, title = 'Raspberry Pi Pico 2 W — IoT ผ่าน Wi-Fi',
  summary = 'ต่อ Wi-Fi สร้างเว็บบนบอร์ด ส่งค่าเซนเซอร์ขึ้น MQTT ควบคุมอุปกรณ์จากมือถือ จนถึงสวนอัจฉริยะที่ทำงานเองทั้งวัน', updated_at = datetime('now') WHERE id = 2;

INSERT INTO lms_levels (course_id, order_index, title, summary, is_free) VALUES
  (2, 1, 'ด่าน 1 — ต่อ Wi-Fi ให้ติด', 'รู้จักบอร์ด ติดตั้ง MicroPython เชื่อมต่อ Wi-Fi ตั้งเวลาจากอินเทอร์เน็ต และเขียนโค้ดเชื่อมต่อใหม่อัตโนมัติ', 1),
  (2, 2, 'ด่าน 2 — เว็บบนบอร์ด', 'ดึงข้อมูลจากอินเทอร์เน็ต สร้างเว็บเซิร์ฟเวอร์บน Pico 2 W และควบคุมไฟจากมือถือในวง Wi-Fi เดียวกัน', 0),
  (2, 3, 'ด่าน 3 — MQTT: คุยกับคลาวด์', 'ส่งค่าเซนเซอร์ขึ้น MQTT broker รับคำสั่งกลับ และทำแดชบอร์ดบนมือถือที่ใช้ได้จากทุกที่', 0),
  (2, 4, 'ด่าน 4 — โปรเจกต์จริง: สวนอัจฉริยะผ่าน Wi-Fi', 'ประหยัดพลังงาน กันค้างด้วย Watchdog ตั้งค่า Wi-Fi ผ่านหน้าเว็บ และรวมเป็นอุปกรณ์ IoT ที่ทำงานเองทั้งวัน', 0);

INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 1), 1, 'meet-pico-2w', 'รู้จัก Raspberry Pi Pico 2 W', 'Pico 2 กับ Pico 2 W ต่างกันตรงไหน และขาใดที่ห้ามใช้',
'Raspberry Pi Pico 2 W คือ Pico 2 ที่เพิ่ม **ชิปไร้สาย** เข้ามา — ทำทุกอย่างที่ Pico 2 ทำได้ และต่อ Wi-Fi / Bluetooth ได้ด้วย จึงเหมาะกับงาน IoT (Internet of Things) เช่น ส่งค่าเซนเซอร์ขึ้นเว็บ หรือสั่งเปิด-ปิดอุปกรณ์จากมือถือ

## สเปกที่ควรรู้

| รายการ | ค่า |
|---|---|
| ชิปประมวลผล | RP2350 — Arm Cortex-M33 2 คอร์ หรือ RISC-V Hazard3 2 คอร์ 150 MHz |
| หน่วยความจำ | SRAM 520 KB, Flash 4 MB |
| ชิปไร้สาย | Infineon CYW43439 |
| Wi-Fi | 802.11n (Wi-Fi 4) **ย่าน 2.4 GHz เท่านั้น** |
| Bluetooth | 5.2 (รองรับ Bluetooth LE) |
| ขา GPIO | 26 ขาเหมือน Pico 2 ระดับสัญญาณ 3.3 V |

## สิ่งที่ต่างจาก Pico 2

- **LED บนบอร์ดต่ออยู่กับชิปไร้สาย** ไม่ได้ต่อกับ GP25 แบบ Pico รุ่นแรก ใน MicroPython จึงเรียกด้วยชื่อ `"LED"` แทนหมายเลขขา
- **GP23, GP24, GP25 และ GP29** ใช้คุยกับชิปไร้สายภายในบอร์ด ห้ามนำไปต่ออุปกรณ์ภายนอก
- ใช้ไฟมากขึ้นเล็กน้อยเมื่อเปิด Wi-Fi (ดูวิธีประหยัดไฟในด่าน 4)

## เตรียม Wi-Fi ให้พร้อม

Pico 2 W ต่อได้เฉพาะ Wi-Fi **2.4 GHz** ถ้าเราเตอร์ที่บ้านรวม 2.4 และ 5 GHz ไว้ในชื่อเดียวกันมักใช้ได้ตามปกติ แต่ถ้าแยกชื่อ (เช่น `Home-5G`) ให้เลือกชื่อที่เป็น 2.4 GHz · หรือเปิด Hotspot มือถือแล้วตั้งเป็นโหมด 2.4 GHz (บางรุ่นเรียกว่า "เพิ่มความเข้ากันได้")

> แล็บนี้ใช้อุปกรณ์ชุดเดียวกับแล็บ Pico 2 (ไฟจราจร DHT22 BMP280 เซนเซอร์ดิน) และต่อขาเดิม ถ้าเคยพิชิตแล็บ Pico 2 แล้วจะต่อยอดได้ทันที',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}, {"name": "Raspberry Pi Pico 2 W (พร้อม Header)", "slug": "rpi-pico-2-wh"}]', '{"type": "choice", "question": "Pico 2 W ต่อ Wi-Fi ย่านความถี่ใดได้", "options": ["2.4 GHz เท่านั้น", "5 GHz เท่านั้น", "ทั้ง 2.4 และ 5 GHz", "6 GHz (Wi-Fi 6E)"], "answer": 0}', 10, 3, 5, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 1), 2, 'install-micropython-w', 'ติดตั้ง MicroPython สำหรับ Pico 2 W', 'ลงเฟิร์มแวร์รุ่นที่มี Wi-Fi และสั่งไฟ LED บนบอร์ด',
'เฟิร์มแวร์ของ Pico 2 W **คนละไฟล์** กับ Pico 2 — ไฟล์ของ Pico 2 ไม่มีไดรเวอร์ Wi-Fi ถ้าลงผิดไฟล์จะ `import network` ไม่ได้

## ขั้นตอน

1. ดาวน์โหลดไฟล์ `.uf2` รุ่นล่าสุด (Releases) จาก https://micropython.org/download/RPI_PICO2_W/
2. **กดปุ่ม BOOTSEL ค้างไว้** แล้วเสียบสาย USB เข้าคอมพิวเตอร์ จากนั้นปล่อยปุ่ม
3. คอมพิวเตอร์จะเห็นไดรฟ์ชื่อ `RP2350` — ลากไฟล์ `.uf2` ไปวาง บอร์ดจะรีสตาร์ตเอง
4. เปิด Thonny (https://thonny.org) เลือก **Run → Configure interpreter → MicroPython (Raspberry Pi Pico)** และพอร์ตของบอร์ด
5. ในช่อง Shell พิมพ์ทดสอบ

```python
import sys
print(sys.implementation._machine)
```

ควรเห็นข้อความที่มีคำว่า `Pico 2 W` และ `RP2350`

## ไฟกะพริบบน Pico 2 W

```python
from machine import Pin
import time

led = Pin("LED", Pin.OUT)   # LED ต่อกับชิปไร้สาย จึงใช้ชื่อแทนเลขขา
while True:
    led.toggle()
    time.sleep(0.5)
```

กด **Run** (F5) — ไฟสีเขียวบนบอร์ดจะกะพริบทุกครึ่งวินาที กด **Stop** เพื่อหยุด

> ถ้าเคยเขียน `Pin(25)` จากบทความของ Pico รุ่นแรก บน Pico 2 W จะไม่มีอะไรเกิดขึ้น เพราะ LED ไม่ได้อยู่ที่ GP25 แล้ว',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}]', '{"type": "value", "question": "ใน MicroPython ของ Pico 2 W ต้องใส่อะไรใน Pin(...) เพื่อสั่ง LED บนบอร์ด (พิมพ์เฉพาะชื่อ)", "placeholder": "เช่น GP0", "accept": ["LED", "\"LED\"", "''LED''"]}', 20, 3, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 1), 3, 'wifi-connect', 'เชื่อมต่อ Wi-Fi ครั้งแรก', 'ใช้โมดูล network ต่อ Wi-Fi อ่านสถานะ และเก็บรหัสผ่านแยกไฟล์',
'## 1. เก็บชื่อและรหัส Wi-Fi แยกไว้

สร้างไฟล์ใหม่ใน Thonny แล้ว **บันทึกลงบอร์ด** (Raspberry Pi Pico) ชื่อ `config.py`

```python
WIFI_SSID = "ชื่อ Wi-Fi ของคุณ"
WIFI_PASS = "รหัสผ่าน Wi-Fi"
```

แยกไฟล์ไว้แบบนี้เวลาส่งโค้ดให้เพื่อนหรือโพสต์ผลงาน จะได้ไม่เผลอส่งรหัสผ่านไปด้วย

## 2. สร้างตัวช่วยเชื่อมต่อ `wifi.py`

บันทึกลงบอร์ดชื่อ `wifi.py` — ภารกิจต่อจากนี้จะเรียกใช้ไฟล์นี้ทั้งหมด

```python
import network
import rp2
import time
import config

rp2.country("TH")                    # ตั้งประเทศให้ใช้ช่องสัญญาณตามกฎของไทย
wlan = network.WLAN(network.STA_IF)  # STA = โหมดลูกข่าย (ต่อเข้าเราเตอร์)

def connect(timeout=20):
    wlan.active(True)
    if wlan.isconnected():
        return wlan.ifconfig()[0]
    wlan.connect(config.WIFI_SSID, config.WIFI_PASS)
    for _ in range(timeout):
        s = wlan.status()
        if s == 3:                   # 3 = ได้ IP แล้ว
            return wlan.ifconfig()[0]
        if s < 0:                    # ค่าติดลบ = ล้มเหลว
            break
        time.sleep(1)
    raise OSError("ต่อ Wi-Fi ไม่สำเร็จ status=%d" % wlan.status())
```

## 3. ทดสอบ

```python
import wifi
print("IP ของบอร์ด:", wifi.connect())
```

## ความหมายของ wlan.status()

| ค่า | ความหมาย |
|---|---|
| 0 | ยังไม่ได้เริ่มเชื่อมต่อ |
| 1 | กำลังเชื่อมต่อ |
| 2 | ต่อแล้ว แต่ยังไม่ได้ IP |
| **3** | **ได้ IP แล้ว — พร้อมใช้งาน** |
| −1 | เชื่อมต่อล้มเหลว |
| −2 | ไม่พบชื่อ Wi-Fi นี้ (ตรวจชื่อ หรือเป็น 5 GHz) |
| −3 | รหัสผ่านไม่ถูกต้อง |

> IP ที่ได้ (เช่น `192.168.1.57`) จะใช้ในด่าน 2 เพื่อเปิดหน้าเว็บของบอร์ดจากมือถือ',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}]', '{"type": "choice", "question": "ถ้า wlan.status() คืนค่า -3 ควรแก้ที่จุดใด", "options": ["ย้ายบอร์ดเข้าใกล้เราเตอร์", "ตรวจรหัสผ่าน Wi-Fi ใน config.py", "เปลี่ยนสาย USB", "ติดตั้งเฟิร์มแวร์ใหม่"], "answer": 1}', 20, 3, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 1), 4, 'ntp-time', 'ตั้งนาฬิกาจากอินเทอร์เน็ต (NTP)', 'ดึงเวลาที่ถูกต้องมาใส่บอร์ด และแปลงเป็นเวลาประเทศไทย',
'Pico 2 W ไม่มีแบตเตอรี่สำรองนาฬิกา — ทุกครั้งที่เสียบไฟ เวลาจะเริ่มนับจากค่าเริ่มต้นใหม่ ถ้าจะบันทึกข้อมูลพร้อมเวลาจริง ต้องดึงเวลาจาก **NTP server** ผ่านอินเทอร์เน็ต

## โค้ด

```python
import ntptime
import time
import wifi

wifi.connect()
ntptime.host = "pool.ntp.org"
ntptime.settime()                    # ตั้งนาฬิกาในชิปเป็นเวลา UTC

TZ = 7 * 3600                        # ประเทศไทย = UTC+7

def now_th():
    return time.localtime(time.time() + TZ)

y, mo, d, h, mi, s, *_ = now_th()
print("เวลาไทย %04d-%02d-%02d %02d:%02d:%02d" % (y, mo, d, h, mi, s))
```

## สิ่งที่ควรรู้

- `ntptime.settime()` ตั้งเวลาเป็น **UTC** เสมอ เราจึงบวก 7 ชั่วโมงเองตอนแสดงผล
- ถ้าเน็ตช้า `settime()` อาจขึ้น `OSError: [Errno 110] ETIMEDOUT` — ให้ลองใหม่ หรือครอบด้วย `try/except`
- นาฬิกาในชิปคลาดเคลื่อนได้หลายวินาทีต่อวัน อุปกรณ์ที่เปิดทิ้งไว้นานควรเรียก `settime()` ซ้ำวันละครั้ง

> เมื่อเวลาถูกต้องแล้ว ข้อมูลที่ส่งขึ้นเว็บในด่าน 3–4 จะมีเวลากำกับที่เชื่อถือได้',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}]', '{"type": "value", "question": "หลัง ntptime.settime() ถ้า time.localtime() บอกชั่วโมง = 3 เวลาในประเทศไทยคือกี่นาฬิกา (ตอบเป็นตัวเลข)", "placeholder": "ตัวเลข 0–23", "accept": ["10"]}', 20, 3, 10, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 1), 5, 'level-1-boss', 'ภารกิจบอส: ไฟสถานะ Wi-Fi และเชื่อมต่อใหม่อัตโนมัติ', 'บอร์ดรู้ตัวเมื่อ Wi-Fi หลุด แล้วต่อใหม่เองโดยไม่ต้องกดรีเซ็ต',
'อุปกรณ์ IoT ของจริงต้องอยู่รอดเมื่อเราเตอร์รีสตาร์ตหรือสัญญาณหลุด — ภารกิจนี้ให้ LED บนบอร์ดบอกสถานะ และต่อ Wi-Fi ใหม่เอง

- ไฟ **กะพริบเร็ว** — กำลังเชื่อมต่อ
- ไฟ **ติดค้าง** — ต่อสำเร็จ
- พิมพ์ความแรงสัญญาณ (RSSI) ทุก 10 วินาที

## โค้ด

```python
from machine import Pin
import time
import wifi

led = Pin("LED", Pin.OUT)

def ensure_wifi():
    while not wifi.wlan.isconnected():
        print("กำลังเชื่อมต่อ Wi-Fi ...")
        try:
            wifi.wlan.disconnect()
            wifi.connect(timeout=15)
        except OSError as e:
            print(e)
            for _ in range(20):      # กะพริบเร็ว 5 วินาทีแล้วลองใหม่
                led.toggle()
                time.sleep(0.25)
    led.on()

while True:
    ensure_wifi()
    print("ต่ออยู่ IP", wifi.wlan.ifconfig()[0], "RSSI", wifi.wlan.status("rssi"), "dBm")
    time.sleep(10)
```

## ทดสอบ

1. รันโค้ด รอให้ไฟติดค้าง
2. ปิด Wi-Fi ที่เราเตอร์ (หรือปิด Hotspot มือถือ) — ไฟจะเริ่มกะพริบเร็ว
3. เปิดกลับมา — ภายในไม่กี่วินาทีไฟจะติดค้างอีกครั้งเอง

## อ่านค่า RSSI

| RSSI | คุณภาพสัญญาณ |
|---|---|
| −30 ถึง −60 dBm | ดีมาก |
| −60 ถึง −70 dBm | ใช้งานได้ดี |
| −70 ถึง −80 dBm | อ่อน อาจหลุดบ่อย |
| ต่ำกว่า −80 dBm | แย่ ควรย้ายบอร์ดเข้าใกล้เราเตอร์ |

ค่ายิ่งใกล้ 0 ยิ่งแรง — ลองย้ายบอร์ดไปจุดต่าง ๆ ในบ้านแล้วดูค่าที่เปลี่ยนไป',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}]', '{"type": "range", "question": "รันโค้ดแล้วอ่านค่า RSSI ของบอร์ดคุณ ได้กี่ dBm (ใส่เครื่องหมายลบด้วย)", "placeholder": "เช่น -55", "unit": "dBm", "min": -100, "max": -10}', 30, 5, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 2), 1, 'http-get', 'ดึงข้อมูลจากอินเทอร์เน็ต', 'ใช้ requests เรียก API สภาพอากาศ แล้วอ่านค่าจาก JSON',
'Pico 2 W เป็น **ไคลเอนต์** ได้เหมือนเบราว์เซอร์ — ขอข้อมูลจากเว็บ API แล้วนำมาใช้ ภารกิจนี้ดึงอุณหภูมิกรุงเทพฯ จาก Open-Meteo (บริการฟรี ไม่ต้องสมัคร)

## โค้ด

```python
import requests
import wifi

wifi.connect()
URL = ("https://api.open-meteo.com/v1/forecast"
       "?latitude=13.75&longitude=100.50"
       "&current=temperature_2m,relative_humidity_2m")

r = requests.get(URL, timeout=10)
try:
    print("HTTP", r.status_code)
    data = r.json()
finally:
    r.close()                        # คืนหน่วยความจำและการเชื่อมต่อทุกครั้ง

cur = data["current"]
print("กรุงเทพฯ ตอนนี้", cur["temperature_2m"], "°C ความชื้น", cur["relative_humidity_2m"], "%")
```

## เข้าใจคำตอบจากเซิร์ฟเวอร์

- `status_code` **200** = สำเร็จ · 404 = ไม่พบหน้า · 5xx = เซิร์ฟเวอร์ขัดข้อง
- `r.json()` แปลงข้อความ JSON เป็น dict ของ Python
- ลองเปลี่ยน `latitude` / `longitude` เป็นพิกัดจังหวัดของคุณ (เปิด Google Maps คลิกขวาที่ตำแหน่งเพื่อดูพิกัด)

## ข้อควรระวัง

- ไมโครคอนโทรลเลอร์มีหน่วยความจำน้อย **ต้อง `r.close()` ทุกครั้ง** ไม่อย่างนั้นเรียกซ้ำหลายรอบแล้วจะขึ้น `OSError` หรือ `MemoryError`
- การเชื่อมต่อ HTTPS ใช้หน่วยความจำมากกว่า HTTP — ถ้าเจอ `MemoryError` ให้เรียก `import gc; gc.collect()` ก่อนส่งคำขอ',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}]', '{"type": "choice", "question": "หลังอ่านข้อมูลจาก requests.get() เสร็จแล้ว ต้องเรียกคำสั่งใดเพื่อคืนการเชื่อมต่อและหน่วยความจำ", "options": ["r.json()", "r.close()", "wifi.connect()", "gc.disable()"], "answer": 1}', 20, 5, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 2), 2, 'web-server', 'เว็บเซิร์ฟเวอร์ตัวแรกบนบอร์ด', 'เปิดหน้าเว็บจากมือถือเพื่อดูอุณหภูมิชิปของ Pico 2 W',
'คราวนี้กลับด้าน — ให้ Pico 2 W เป็น **เซิร์ฟเวอร์** แล้วใช้มือถือที่ต่อ Wi-Fi วงเดียวกันเปิดดูหน้าเว็บของบอร์ด

## โค้ด

```python
import socket
from machine import ADC
import wifi

sensor = ADC(4)                      # เซนเซอร์อุณหภูมิในชิป

def chip_temp():
    v = sensor.read_u16() * 3.3 / 65535
    return 27 - (v - 0.706) / 0.001721

ip = wifi.connect()
s = socket.socket()
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("0.0.0.0", 80))
s.listen(2)
print("เปิดเบราว์เซอร์ที่ http://%s/" % ip)

PAGE = """<!doctype html><meta charset="utf-8">
<meta name="viewport" content="width=device-width">
<h1>Pico 2 W</h1><p>อุณหภูมิชิป: <b>%.1f °C</b></p>"""

while True:
    cl, addr = s.accept()
    try:
        req = cl.recv(1024)
        print(addr[0], req.split(b"\r\n")[0])
        cl.send(b"HTTP/1.0 200 OK\r\nContent-Type: text/html; charset=utf-8\r\n\r\n")
        cl.send((PAGE % chip_temp()).encode())
    except OSError as e:
        print("error", e)
    finally:
        cl.close()
```

## ทดสอบ

1. รันโค้ด แล้วดู IP ที่พิมพ์ออกมาในช่อง Shell
2. ใช้มือถือ **ที่ต่อ Wi-Fi เดียวกับบอร์ด** เปิด `http://<IP ของบอร์ด>/`
3. กดรีเฟรช — เอานิ้วแตะชิปตรงกลางบอร์ด ค่าอุณหภูมิจะค่อย ๆ สูงขึ้น

## เกิดอะไรขึ้น

- `bind(("0.0.0.0", 80))` — รอรับการเชื่อมต่อที่ **พอร์ต 80** ซึ่งเป็นพอร์ตมาตรฐานของ HTTP (จึงไม่ต้องพิมพ์ `:80` ในเบราว์เซอร์)
- `accept()` — หยุดรอจนมีคนเข้ามา แล้วคืนการเชื่อมต่อ `cl`
- ส่ง **header** (สถานะ + ชนิดข้อมูล) ตามด้วยบรรทัดว่าง แล้วจึงส่ง HTML

> หน้าเว็บนี้เปิดได้เฉพาะในวง Wi-Fi เดียวกัน คนนอกบ้านเข้าไม่ได้ — การส่งข้อมูลออกนอกบ้านอย่างปลอดภัยจะทำในด่าน 3 ด้วย MQTT',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}]', '{"type": "value", "question": "เว็บเซิร์ฟเวอร์ในภารกิจนี้รอรับการเชื่อมต่อที่พอร์ตหมายเลขใด", "placeholder": "ตัวเลข", "accept": ["80"]}', 20, 6, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 2), 3, 'web-control', 'ควบคุมไฟจราจรจากมือถือ', 'สร้างปุ่มบนหน้าเว็บ กดแล้วสั่งไฟแดง-เหลือง-เขียวบนบอร์ด',
'## ต่อสาย (เหมือนแล็บ Pico 2)

| โมดูลไฟจราจร | Pico 2 W |
|---|---|
| R (แดง) | GP13 |
| Y (เหลือง) | GP14 |
| G (เขียว) | GP15 |
| GND | GND |

## โค้ด

เบราว์เซอร์จะส่งบรรทัดแรกของคำขอมาเป็น `GET /red HTTP/1.1` — เราอ่าน **path** (`/red`) แล้วสั่งไฟตามนั้น

```python
import socket
from machine import Pin
import wifi

LIGHTS = {"red": Pin(13, Pin.OUT), "yellow": Pin(14, Pin.OUT), "green": Pin(15, Pin.OUT)}

def page():
    btn = "".join(''<a class="b %s" href="/%s">%s</a>'' % (k, k, "เปิด " + k) for k in LIGHTS)
    on = [k for k, p in LIGHTS.items() if p.value()]
    return """<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<style>.b{display:block;margin:.6em 0;padding:1em;border-radius:12px;color:#fff;text-align:center;
font:700 1.2em sans-serif;text-decoration:none}.red{background:#dc2626}.yellow{background:#ca8a04}
.green{background:#16a34a}.off{background:#475569}</style>
<h2>ไฟจราจร Pico 2 W</h2><p>ตอนนี้ติด: %s</p>%s<a class="b off" href="/off">ปิดทั้งหมด</a>""" % (", ".join(on) or "-", btn)

ip = wifi.connect()
s = socket.socket()
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("0.0.0.0", 80))
s.listen(2)
print("http://%s/" % ip)

while True:
    cl, _ = s.accept()
    try:
        line = cl.recv(1024).split(b"\r\n")[0]          # b"GET /red HTTP/1.1"
        parts = line.split()
        path = parts[1].decode() if len(parts) > 1 else "/"
        name = path.strip("/")
        if name in LIGHTS or name == "off":
            for k, p in LIGHTS.items():
                p.value(1 if k == name else 0)
            cl.send(b"HTTP/1.0 303 See Other\r\nLocation: /\r\n\r\n")   # กลับหน้าแรก
        else:
            cl.send(b"HTTP/1.0 200 OK\r\nContent-Type: text/html; charset=utf-8\r\n\r\n")
            cl.send(page().encode())
    except OSError as e:
        print("error", e)
    finally:
        cl.close()
```

## ทดสอบ

เปิด `http://<IP>/` บนมือถือ กดปุ่มแต่ละสี ไฟบนโมดูลต้องเปลี่ยนตาม · ลองกด "เพิ่มลงหน้าจอโฮม" ในเบราว์เซอร์ จะได้ไอคอนเหมือนแอปรีโมตของตัวเอง

> ตอบกลับด้วย **303 + Location: /** หลังสั่งไฟ เพื่อให้เบราว์เซอร์กลับไปหน้าแรก — ถ้ากดรีเฟรชจะไม่สั่งไฟซ้ำ',
   '[{"name": "Raspberry Pi Pico 2 W (พร้อม Header)", "slug": "rpi-pico-2-wh"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}]', '{"type": "choice", "question": "ถ้าเบราว์เซอร์ส่งบรรทัดแรกมาเป็น GET /yellow HTTP/1.1 ไฟดวงใดจะติด", "options": ["แดง", "เหลือง", "เขียว", "ดับทุกดวง"], "answer": 1}', 20, 6, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 2), 4, 'asyncio-server', 'ทำหลายงานพร้อมกันด้วย asyncio', 'ให้เว็บเซิร์ฟเวอร์ตอบคำขอ ขณะที่ LED ยังกะพริบอยู่',
'เว็บเซิร์ฟเวอร์ภารกิจก่อนติดปัญหาหนึ่ง: `s.accept()` **หยุดรอ** จนกว่าจะมีคนเข้ามา ระหว่างนั้นบอร์ดทำอย่างอื่นไม่ได้เลย (เช่น อ่านเซนเซอร์ทุก 2 วินาที)

`asyncio` แก้ปัญหานี้ด้วยการสลับงานไปมาเมื่องานหนึ่งต้องรอ จึงดูเหมือนทำหลายอย่างพร้อมกัน

## โค้ด

```python
import asyncio
from machine import Pin
import wifi

led = Pin("LED", Pin.OUT)
hits = 0

async def handle(reader, writer):
    global hits
    line = await reader.readline()                 # b"GET / HTTP/1.1\r\n"
    while await reader.readline() not in (b"\r\n", b""):
        pass                                       # อ่าน header ที่เหลือทิ้ง
    hits += 1
    body = "<meta charset=''utf-8''><h1>เข้าชม %d ครั้ง</h1>" % hits
    writer.write(b"HTTP/1.0 200 OK\r\nContent-Type: text/html; charset=utf-8\r\n\r\n")
    writer.write(body.encode())
    await writer.drain()
    writer.close()
    await writer.wait_closed()

async def blink():
    while True:
        led.toggle()
        await asyncio.sleep(0.5)                   # ระหว่างรอ asyncio ไปทำงานอื่น

async def main():
    print("http://%s/" % wifi.connect())
    await asyncio.start_server(handle, "0.0.0.0", 80)
    await blink()                                  # วนกะพริบไปตลอด

asyncio.run(main())
```

## สังเกต

- LED กะพริบสม่ำเสมอ **แม้มีคนเปิดหน้าเว็บอยู่**
- ฟังก์ชันที่ขึ้นต้นด้วย `async def` ต้องใช้ `await asyncio.sleep()` แทน `time.sleep()` — ถ้าใช้ `time.sleep()` ทุกงานจะหยุดตาม

## ใช้อย่างไรต่อ

เพิ่มงานใหม่ได้ด้วย `asyncio.create_task(งาน())` เช่น งานอ่านเซนเซอร์ทุก 2 วินาทีเก็บไว้ในตัวแปร แล้วให้ `handle()` ส่งค่าล่าสุดกลับไป — ภารกิจบอสถัดไปจะใช้รูปแบบนี้',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}]', '{"type": "choice", "question": "ภายในฟังก์ชัน async def ควรใช้คำสั่งใดเพื่อรอ 1 วินาทีโดยไม่ทำให้งานอื่นหยุด", "options": ["time.sleep(1)", "await asyncio.sleep(1)", "machine.lightsleep(1000)", "while True: pass"], "answer": 1}', 20, 6, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 2), 5, 'level-2-boss', 'ภารกิจบอส: แดชบอร์ดสภาพอากาศบนมือถือ', 'อ่าน DHT22 อยู่เบื้องหลัง ส่งเป็น JSON และหน้าเว็บอัปเดตเองทุก 5 วินาที',
'รวมทุกอย่างในด่านนี้ — สร้างแดชบอร์ดที่เปิดค้างไว้บนมือถือแล้วตัวเลขเปลี่ยนเอง พร้อมปุ่มสั่งไฟ

- `GET /` — หน้าเว็บแดชบอร์ด
- `GET /api` — ค่าล่าสุดเป็น **JSON** `{"t": 30.1, "h": 65.0, "light": "green"}`
- `GET /light/<สี>` — สั่งไฟ

## ต่อสาย

ไฟจราจร GP13–15 (ภารกิจก่อน) · DHT22: S → **GP22**, V → 3V3(OUT), G → GND

## โค้ด

```python
import asyncio
import json
import dht
from machine import Pin
import wifi

LIGHTS = {"red": Pin(13, Pin.OUT), "yellow": Pin(14, Pin.OUT), "green": Pin(15, Pin.OUT)}
air = dht.DHT22(Pin(22))
state = {"t": None, "h": None, "light": "off"}

PAGE = """<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<style>body{font-family:sans-serif;max-width:24em;margin:auto;padding:1em}
.v{font-size:2.6em;font-weight:700}button{font-size:1.1em;margin:.2em;padding:.6em 1em}</style>
<h2>สถานีอากาศ Pico 2 W</h2>
<p>อุณหภูมิ <span class="v" id="t">-</span> °C</p><p>ความชื้น <span class="v" id="h">-</span> %</p>
<p>ไฟ: <b id="l">-</b></p>
<button onclick="go(''red'')">แดง</button><button onclick="go(''yellow'')">เหลือง</button>
<button onclick="go(''green'')">เขียว</button><button onclick="go(''off'')">ปิด</button>
<script>
async function load(){const d=await (await fetch(''/api'')).json();
t.textContent=d.t??''-'';h.textContent=d.h??''-'';l.textContent=d.light}
async function go(c){await fetch(''/light/''+c);load()}
load();setInterval(load,5000)
</script>"""

def set_light(name):
    for k, p in LIGHTS.items():
        p.value(1 if k == name else 0)
    state["light"] = name

async def read_sensor():
    while True:
        try:
            air.measure()
            state["t"], state["h"] = air.temperature(), air.humidity()
        except OSError:
            pass                                   # อ่านพลาดบางครั้งเป็นเรื่องปกติของ DHT22
        await asyncio.sleep(3)

def reply(writer, ctype, body):
    writer.write(("HTTP/1.0 200 OK\r\nContent-Type: %s\r\n\r\n" % ctype).encode())
    writer.write(body.encode())

async def handle(reader, writer):
    line = await reader.readline()
    while await reader.readline() not in (b"\r\n", b""):
        pass
    parts = line.split()
    path = parts[1].decode() if len(parts) > 1 else "/"
    if path == "/api":
        reply(writer, "application/json", json.dumps(state))
    elif path.startswith("/light/"):
        name = path[7:]
        if name in LIGHTS or name == "off":
            set_light(name)
        reply(writer, "application/json", json.dumps(state))
    else:
        reply(writer, "text/html; charset=utf-8", PAGE)
    await writer.drain()
    writer.close()
    await writer.wait_closed()

async def main():
    print("http://%s/" % wifi.connect())
    asyncio.create_task(read_sensor())
    await asyncio.start_server(handle, "0.0.0.0", 80)
    while True:
        await asyncio.sleep(60)

asyncio.run(main())
```

## ทดสอบ

1. เปิด `http://<IP>/` บนมือถือ ตัวเลขต้องขึ้นภายในไม่กี่วินาที
2. เป่าลมหายใจใส่ DHT22 — ความชื้นบนหน้าเว็บต้องสูงขึ้นเองโดยไม่ต้องรีเฟรช
3. เปิด `http://<IP>/api` ตรง ๆ จะเห็นข้อมูลดิบแบบ JSON ที่แอปอื่นนำไปใช้ต่อได้

> การแยก **หน้าเว็บ** กับ **API (JSON)** แบบนี้คือโครงสร้างเดียวกับเว็บแอปทั่วไป — หน้าเว็บโหลดครั้งเดียว แล้วใช้ `fetch()` ขอเฉพาะข้อมูลที่เปลี่ยน',
   '[{"name": "Raspberry Pi Pico 2 W (พร้อม Header)", "slug": "rpi-pico-2-wh"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Keyestudio DHT22/AM2302 (KS0430)", "slug": "keyestudio-ks0430"}]', '{"type": "choice", "question": "เส้นทาง /api ตอบกลับด้วย Content-Type ใด", "options": ["text/html; charset=utf-8", "application/json", "image/jpeg", "text/plain"], "answer": 1}', 30, 11, 30, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 3), 1, 'mqtt-intro', 'รู้จัก MQTT', 'Broker, Topic, Publish และ Subscribe — ภาษากลางของอุปกรณ์ IoT',
'เว็บเซิร์ฟเวอร์ในด่าน 2 ใช้ได้แค่ในบ้าน ถ้าอยากดูค่าเซนเซอร์จากที่ทำงาน หรือมีอุปกรณ์หลายสิบตัวคุยกัน งาน IoT นิยมใช้ **MQTT**

## องค์ประกอบ

- **Broker** — เซิร์ฟเวอร์กลางที่ทุกอุปกรณ์เชื่อมต่อเข้าไป ทำหน้าที่รับและส่งต่อข้อความ
- **Topic** — "ช่อง" ของข้อความ ตั้งชื่อเป็นลำดับชั้นด้วย `/` เช่น `บ้าน/สวน/ความชื้นดิน`
- **Publish** — ส่งข้อความเข้า topic
- **Subscribe** — ขอรับทุกข้อความใน topic ที่สนใจ

อุปกรณ์ไม่ต้องรู้ IP ของกันและกัน — Pico 2 W ส่งค่าเข้า topic แล้วมือถือที่ subscribe topic นั้นจะได้รับทันที ไม่ว่าอยู่ที่ไหน เพราะทั้งคู่ **เชื่อมต่อออกไปหา broker** (เราเตอร์บ้านจึงไม่ต้องเปิดพอร์ต)

## สัญลักษณ์ตัวแทน (wildcard) ตอน subscribe

| รูปแบบ | ได้รับ |
|---|---|
| `บ้าน/สวน/อุณหภูมิ` | topic นี้ topic เดียว |
| `บ้าน/+/อุณหภูมิ` | `+` แทน **1 ระดับ** เช่น `บ้าน/สวน/อุณหภูมิ`, `บ้าน/ห้องนอน/อุณหภูมิ` |
| `บ้าน/#` | `#` แทน **ทุกระดับที่เหลือ** — ทุกข้อความใต้ `บ้าน/` |

## ติดตั้งไลบรารี

ใน Thonny Shell (บอร์ดต้องต่อ Wi-Fi อยู่)

```python
import wifi, mip
wifi.connect()
mip.install("umqtt.simple")
```

เห็น `Done` แปลว่าติดตั้งลงโฟลเดอร์ `/lib` ในบอร์ดแล้ว

## Broker สาธารณะ — ใช้เรียนเท่านั้น

แล็บนี้ใช้ `broker.hivemq.com` ซึ่งเปิดให้ทุกคนใช้ฟรี **ใครก็ตามที่รู้ชื่อ topic อ่านและส่งข้อความได้** จึงห้ามส่งข้อมูลส่วนตัว และไม่ควรใช้สั่งอุปกรณ์ไฟฟ้าจริง งานจริงควรใช้ broker ส่วนตัวที่มีรหัสผ่านและเข้ารหัส (TLS)',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}]', '{"type": "choice", "question": "ต้องการรับทุกข้อความที่อยู่ใต้ farm/ เช่น farm/a/temp และ farm/b/soil/raw ควร subscribe topic ใด", "options": ["farm/+", "farm/#", "farm/*", "farm"], "answer": 1}', 20, 11, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 3), 2, 'mqtt-publish', 'ส่งค่าเซนเซอร์ขึ้น MQTT', 'Publish อุณหภูมิและความชื้นจาก DHT22 ทุก 10 วินาที แล้วดูผลบนเว็บ',
'## ตั้งชื่อ topic ให้ไม่ชนใคร

broker สาธารณะมีคนใช้ทั่วโลก เราจะใช้รหัสประจำชิป (`unique_id`) เป็นส่วนหนึ่งของ topic

## โค้ด

```python
import json
import time
import dht
import machine
import ubinascii
from machine import Pin
from umqtt.simple import MQTTClient
import wifi

CID = ubinascii.hexlify(machine.unique_id()).decode()
BASE = "bs4u/" + CID
print("topic ของคุณ:", BASE + "/air")

air = dht.DHT22(Pin(22))
wifi.connect()
client = MQTTClient("pico-" + CID, "broker.hivemq.com", keepalive=60)
client.connect()

while True:
    try:
        air.measure()
        msg = json.dumps({"t": air.temperature(), "h": air.humidity(), "ts": time.time()})
        client.publish(BASE + "/air", msg)
        print("ส่ง", msg)
    except OSError as e:
        print("error", e)
    time.sleep(10)
```

## ดูข้อความที่ส่ง

1. เปิด https://www.hivemq.com/demos/websocket-client/ บนคอมพิวเตอร์หรือมือถือ
2. กด **Connect** (ค่าเริ่มต้นชี้ไปที่ `broker.hivemq.com` อยู่แล้ว)
3. **Add New Topic Subscription** ใส่ `bs4u/<รหัสของคุณ>/#` แล้วกด Subscribe
4. ทุก 10 วินาทีจะเห็นข้อความ JSON จากบอร์ดเข้ามา

## ทำไมส่งเป็น JSON

ข้อความ MQTT เป็นแค่ข้อมูลดิบ ผู้ส่งกับผู้รับต้องตกลงรูปแบบกันเอง JSON อ่านง่ายทั้งคนและโปรแกรม เพิ่มค่าใหม่ (เช่น ความกดอากาศ) ได้โดยไม่ทำให้ผู้รับเดิมพัง

> `keepalive=60` บอก broker ว่าถ้าเงียบเกิน 60 วินาทีให้ถือว่าบอร์ดหลุด — เราส่งทุก 10 วินาทีจึงไม่มีปัญหา ถ้าส่งห่างกว่านั้นต้องเรียก `client.ping()` เป็นระยะ',
   '[{"name": "Raspberry Pi Pico 2 W (พร้อม Header)", "slug": "rpi-pico-2-wh"}, {"name": "Keyestudio DHT22/AM2302 (KS0430)", "slug": "keyestudio-ks0430"}]', '{"type": "choice", "question": "ทำไมภารกิจนี้ใส่รหัสประจำชิป (unique_id) ไว้ในชื่อ topic", "options": ["ให้ส่งข้อมูลเร็วขึ้น", "กันไม่ให้ topic ซ้ำกับผู้ใช้คนอื่นบน broker สาธารณะ", "เพื่อเข้ารหัสข้อความ", "broker บังคับให้ใส่"], "answer": 1}', 20, 11, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 3), 3, 'mqtt-subscribe', 'รับคำสั่งผ่าน MQTT', 'Subscribe topic คำสั่ง แล้วเปิด-ปิดไฟจราจรจากที่ไหนก็ได้',
'คราวนี้ให้บอร์ดเป็นผู้ **subscribe** — เมื่อมีข้อความเข้า topic `.../cmd` ให้สั่งไฟตามนั้น

## โค้ด

```python
import time
import machine
import ubinascii
from machine import Pin
from umqtt.simple import MQTTClient
import wifi

CID = ubinascii.hexlify(machine.unique_id()).decode()
BASE = "bs4u/" + CID
LIGHTS = {b"red": Pin(13, Pin.OUT), b"yellow": Pin(14, Pin.OUT), b"green": Pin(15, Pin.OUT)}

def on_message(topic, msg):          # topic และ msg เป็น bytes
    print("รับ", topic, msg)
    cmd = msg.strip().lower()
    for k, p in LIGHTS.items():
        p.value(1 if k == cmd else 0)

wifi.connect()
client = MQTTClient("pico-" + CID, "broker.hivemq.com", keepalive=60)
client.set_callback(on_message)
client.connect()
client.subscribe(BASE + "/cmd")
print("ส่งคำสั่งเข้า", BASE + "/cmd")

last_ping = time.time()
while True:
    client.check_msg()               # มีข้อความรออยู่ไหม — ถ้ามีจะเรียก on_message
    if time.time() - last_ping > 30:
        client.ping()                # บอก broker ว่ายังอยู่
        last_ping = time.time()
    time.sleep(0.1)
```

## ทดสอบ

1. ในหน้า HiveMQ WebSocket Client ส่วน **Publish** ใส่ topic `bs4u/<รหัสของคุณ>/cmd`
2. Message: `red` แล้วกด Publish — ไฟแดงติด
3. ลอง `yellow`, `green` และคำอื่น เช่น `off` (ไม่ตรงชื่อใด ไฟจะดับทุกดวง)
4. ลองปิด Wi-Fi มือถือแล้วใช้เน็ต 4G/5G ส่งคำสั่ง — บอร์ดในบ้านยังทำตาม

## check_msg() กับ wait_msg()

- `check_msg()` — ตรวจแล้วทำงานต่อทันที เหมาะเมื่อมีงานอื่นในลูปด้วย (เช่น อ่านเซนเซอร์)
- `wait_msg()` — หยุดรอจนกว่าข้อความจะมา ใช้เมื่อบอร์ดมีหน้าที่รับคำสั่งอย่างเดียว',
   '[{"name": "Raspberry Pi Pico 2 W (พร้อม Header)", "slug": "rpi-pico-2-wh"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}]', '{"type": "choice", "question": "ถ้าลูปหลักต้องอ่านเซนเซอร์ทุก 2 วินาทีด้วย ควรใช้คำสั่งใดตรวจข้อความ MQTT", "options": ["client.wait_msg()", "client.check_msg()", "client.connect()", "client.subscribe()"], "answer": 1}', 20, 11, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 3), 4, 'mqtt-retain-lwt', 'สถานะออนไลน์: Retain และ Last Will', 'ให้ทุกคนรู้ทันทีว่าบอร์ดออนไลน์อยู่หรือหลุดไปแล้ว',
'ปัญหา: เปิดแอปมาแล้วจอว่างจนกว่าบอร์ดจะส่งรอบถัดไป และถ้าบอร์ดไฟดับ จะไม่มีใครรู้ — MQTT มีสองฟีเจอร์แก้เรื่องนี้

## Retain — จำข้อความล่าสุดไว้

ส่งด้วย `retain=True` แล้ว broker จะ **เก็บข้อความล่าสุด** ของ topic นั้นไว้ ใครเพิ่ง subscribe จะได้รับทันที ไม่ต้องรอรอบถัดไป เหมาะกับค่าที่เป็น "สถานะ" เช่น ไฟเปิดอยู่ไหม หรือค่าเซนเซอร์ล่าสุด

## Last Will — ข้อความสั่งเสีย

ตั้งไว้ **ก่อน connect** ถ้าบอร์ดหลุดโดยไม่บอกลา (ไฟดับ Wi-Fi หาย) broker จะส่งข้อความนี้แทนบอร์ดเมื่อเลยเวลา keepalive ไปแล้ว

## โค้ด

```python
import machine
import ubinascii
from umqtt.simple import MQTTClient
import wifi

CID = ubinascii.hexlify(machine.unique_id()).decode()
STATUS = "bs4u/" + CID + "/status"

wifi.connect()
client = MQTTClient("pico-" + CID, "broker.hivemq.com", keepalive=30)
client.set_last_will(STATUS, "offline", retain=True)   # broker ประกาศแทนเมื่อบอร์ดหลุด
client.connect()
client.publish(STATUS, "online", retain=True)          # ประกาศว่าออนไลน์แล้ว
print("ดูสถานะที่", STATUS)
```

## ทดสอบ

1. รันโค้ด แล้วใน HiveMQ Client subscribe `bs4u/<รหัส>/status` — เห็น `online` ทันที (แม้บอร์ดส่งไปก่อนที่เราจะ subscribe เพราะ retain)
2. **ถอดสาย USB** ออกจากบอร์ด
3. รอประมาณ 45 วินาที (1.5 เท่าของ keepalive) — จะเห็น `offline` เข้ามาเอง

## แดชบอร์ดบนมือถือ

ติดตั้งแอปแดชบอร์ด MQTT เช่น **IoT MQTT Panel** (Android / iOS) แล้วเพิ่ม

- การเชื่อมต่อ: broker `broker.hivemq.com` พอร์ต `1883`
- **LED Indicator** → topic `.../status` (online = เขียว)
- **Button** หรือ **Switch** → topic `.../cmd` ส่ง `red` / `green`
- **Text Log** หรือ **Gauge** → topic `.../air`

ได้แอปควบคุมของตัวเองโดยไม่ต้องเขียนแอปมือถือเลย',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}]', '{"type": "choice", "question": "ข้อความ Last Will ถูกส่งออกไปเมื่อใด", "options": ["ทุกครั้งที่บอร์ด publish", "เมื่อบอร์ดหลุดการเชื่อมต่อโดยไม่ได้บอกลา broker", "เมื่อมีคน subscribe ใหม่", "ทุก 30 วินาที"], "answer": 1}', 20, 12, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 3), 5, 'level-3-boss', 'ภารกิจบอส: สถานีตรวจอากาศออนไลน์', 'BMP280 + DHT22 ส่งขึ้น MQTT รับคำสั่งไฟ มีสถานะออนไลน์ และต่อใหม่เองเมื่อหลุด',
'ภารกิจนี้รวมทั้งด่านเป็นอุปกรณ์ที่ทิ้งไว้ได้จริง

- ส่ง `{"t", "h", "p"}` เข้า `.../air` ทุก 30 วินาที แบบ **retain**
- รับ `red` / `yellow` / `green` / `off` จาก `.../cmd` และรายงานกลับที่ `.../light` (retain)
- `.../status` เป็น `online` / `offline` ด้วย Last Will
- Wi-Fi หรือ broker หลุด — ต่อใหม่เองโดยไม่ต้องกดรีเซ็ต

## ต่อสาย

ไฟจราจร GP13–15 · DHT22 GP22 · BMP280: SDA → **GP4**, SCL → **GP5**, VCC → 3V3(OUT), GND → GND

ไลบรารี BMP280 ใช้ไฟล์ `bmp280.py` ตัวเดียวกับแล็บ Pico 2 (คัดลอกลงบอร์ด) — ถ้ายังไม่มี ให้ส่งเฉพาะ `t` และ `h` ไปก่อน

## โค้ด

```python
import json
import time
import dht
import machine
import ubinascii
from machine import Pin, I2C
from umqtt.simple import MQTTClient
import wifi

try:
    from bmp280 import BMP280
    bmp = BMP280(I2C(0, sda=Pin(4), scl=Pin(5)))
except Exception as e:                    # ไม่มีไลบรารีหรือไม่ได้ต่อ — ข้ามไป
    print("ไม่ใช้ BMP280:", e)
    bmp = None

CID = ubinascii.hexlify(machine.unique_id()).decode()
BASE = "bs4u/" + CID
LIGHTS = {"red": Pin(13, Pin.OUT), "yellow": Pin(14, Pin.OUT), "green": Pin(15, Pin.OUT)}
air = dht.DHT22(Pin(22))
client = None

def set_light(name):
    for k, p in LIGHTS.items():
        p.value(1 if k == name else 0)
    client.publish(BASE + "/light", name, retain=True)

def on_message(topic, msg):
    name = msg.decode().strip().lower()
    set_light(name if name in LIGHTS else "off")

def connect_all():
    global client
    wifi.connect()
    client = MQTTClient("pico-" + CID, "broker.hivemq.com", keepalive=60)
    client.set_last_will(BASE + "/status", "offline", retain=True)
    client.set_callback(on_message)
    client.connect()
    client.subscribe(BASE + "/cmd")
    client.publish(BASE + "/status", "online", retain=True)
    print("พร้อม — topic", BASE + "/#")

def send_reading():
    data = {}
    try:
        air.measure()
        data["t"], data["h"] = air.temperature(), air.humidity()
    except OSError:
        pass
    if bmp:
        data["p"] = round(bmp.pressure / 100, 1)   # Pa → hPa
    client.publish(BASE + "/air", json.dumps(data), retain=True)

last = -30
while True:
    try:
        if client is None:
            connect_all()
        client.check_msg()
        if time.time() - last >= 30:
            send_reading()
            last = time.time()
        time.sleep(0.2)
    except OSError as e:                    # Wi-Fi/broker หลุด — ปิดแล้วต่อใหม่
        print("หลุด:", e, "— ต่อใหม่ใน 5 วินาที")
        try:
            client.disconnect()
        except Exception:
            pass
        client = None
        time.sleep(5)
```

> ส่งทุก 30 วินาทีจึงไม่ต้อง `ping()` แยก (น้อยกว่า keepalive 60 วินาที)

## ทดสอบให้ผ่าน

1. แดชบอร์ดบนมือถือแสดงค่าอากาศ ไฟสถานะเป็น online
2. ส่ง `green` จากมือถือ — ไฟเขียวติด และ `.../light` เปลี่ยนเป็น `green`
3. ปิดเราเตอร์ 1 นาทีแล้วเปิดใหม่ — บอร์ดกลับมาออนไลน์เองโดยไม่ต้องแตะ',
   '[{"name": "Raspberry Pi Pico 2 W (พร้อม Header)", "slug": "rpi-pico-2-wh"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Keyestudio DHT22/AM2302 (KS0430)", "slug": "keyestudio-ks0430"}, {"name": "Keyestudio BMP280 (KS0405)", "slug": "keyestudio-ks0405"}]', '{"type": "choice", "question": "เมื่อเกิด OSError ในลูปหลัก (เช่น broker หลุด) โค้ดบอสนี้ทำอะไร", "options": ["หยุดโปรแกรมทันที", "รีเซ็ตบอร์ดด้วย machine.reset()", "ตั้ง client = None รอ 5 วินาทีแล้วเชื่อมต่อใหม่", "ส่งข้อความ offline เอง"], "answer": 2}', 30, 23, 35, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 4), 1, 'power-saving', 'ประหยัดพลังงานสำหรับอุปกรณ์ใช้แบตเตอรี่', 'ตื่นมาส่งข้อมูลแล้วหลับ — คำนวณว่าแบตเตอรี่อยู่ได้กี่วัน',
'อุปกรณ์ในสวนมักไม่มีปลั๊กไฟ ต้องใช้พาวเวอร์แบงก์หรือแบตเตอรี่ Pico 2 W ที่เปิด Wi-Fi ค้างไว้กินไฟหลายสิบมิลลิแอมป์ แบตเตอรี่จะหมดเร็ว — วิธีแก้คือ **ทำงานเป็นรอบ**

```
ตื่น → ต่อ Wi-Fi → อ่านเซนเซอร์ → ส่ง → ปิด Wi-Fi → หลับ → (วนซ้ำ)
```

## โค้ด

```python
import json
import time
import machine
import ubinascii
from umqtt.simple import MQTTClient
import wifi

CID = ubinascii.hexlify(machine.unique_id()).decode()
SLEEP_MS = 5 * 60 * 1000                 # หลับ 5 นาที

def work():
    wifi.connect()
    c = MQTTClient("pico-" + CID, "broker.hivemq.com")
    c.connect()
    c.publish("bs4u/%s/battery-test" % CID, json.dumps({"up_ms": time.ticks_ms()}), retain=True)
    c.disconnect()

time.sleep(3)                            # เวลาให้กด Stop ใน Thonny ก่อนเริ่มหลับ
while True:
    try:
        work()
    except OSError as e:
        print("ส่งไม่สำเร็จ", e)
    wifi.wlan.disconnect()
    wifi.wlan.active(False)              # ปิดชิปไร้สาย — ประหยัดไฟมากที่สุด
    machine.lightsleep(SLEEP_MS)         # หลับ CPU แล้วตื่นต่อจากบรรทัดนี้
```

> ระหว่าง `lightsleep` การเชื่อมต่อ USB กับ Thonny จะหลุด — ทดสอบโดยเสียบพาวเวอร์แบงก์ แล้วดูผลใน HiveMQ Client แทน

## คำนวณอายุแบตเตอรี่

**กระแสเฉลี่ย** = (กระแสตอนทำงาน × เวลาทำงาน + กระแสตอนหลับ × เวลาหลับ) ÷ เวลาทั้งรอบ

ตัวอย่าง: ทำงาน 10 วินาทีที่ 50 mA แล้วหลับ 290 วินาทีที่ 2 mA

- ช่วงทำงาน 10 × 50 = 500 mA·s · ช่วงหลับ 290 × 2 = 580 mA·s
- เฉลี่ย (500 + 580) ÷ 300 = **3.6 mA**
- พาวเวอร์แบงก์ 5,000 mAh (ใช้ได้จริงราว 70% เพราะสูญเสียในวงจรแปลงไฟ) → 3,500 ÷ 3.6 ≈ 970 ชั่วโมง ≈ **40 วัน**

เทียบกับเปิด Wi-Fi ค้างไว้ที่ 50 mA ตลอด → 3,500 ÷ 50 = 70 ชั่วโมง (ไม่ถึง 3 วัน)

## ข้อควรรู้

- พาวเวอร์แบงก์บางรุ่น **ตัดไฟเองเมื่อกระแสต่ำ** — ถ้าบอร์ดดับหลังหลับ ให้เลือกรุ่นที่มีโหมดกระแสต่ำ (low current / IoT mode)
- ค่ากระแสจริงขึ้นกับเซนเซอร์ที่ต่อ — วัดด้วย USB power meter จะได้ตัวเลขของอุปกรณ์คุณเอง',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}]', '{"type": "range", "question": "อุปกรณ์ทำงาน 20 วินาทีที่ 50 mA แล้วหลับ 580 วินาทีที่ 2 mA (รอบละ 10 นาที) กระแสเฉลี่ยกี่ mA", "placeholder": "ทศนิยม 1 ตำแหน่ง", "unit": "mA", "min": 3.5, "max": 3.7}', 20, 27, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 4), 2, 'watchdog', 'กันค้างด้วย Watchdog Timer', 'ถ้าโปรแกรมค้าง บอร์ดรีเซ็ตตัวเอง — พร้อมบันทึกสาเหตุลงไฟล์',
'อุปกรณ์ที่ติดตั้งไว้ไกลตัวต้อง **ฟื้นตัวเองได้** ถ้าโปรแกรมค้างเพราะบั๊กหรือเครือข่ายแปลก ๆ แล้วไม่มีใครไปกดรีเซ็ต อุปกรณ์จะเงียบไปตลอด

**Watchdog Timer (WDT)** คือตัวจับเวลาในชิป ถ้าโปรแกรมไม่ "ป้อน" (`feed()`) ภายในเวลาที่กำหนด ชิปจะรีเซ็ตตัวเอง

## โค้ด

```python
import time
import machine
from machine import WDT

def log(msg):
    with open("events.log", "a") as f:
        f.write("%d %s\n" % (time.time(), msg))

causes = {machine.PWRON_RESET: "เปิดเครื่อง", machine.WDT_RESET: "WATCHDOG รีเซ็ต"}
log("เริ่มทำงาน: " + causes.get(machine.reset_cause(), "อื่น ๆ"))

time.sleep(3)                    # เวลาให้กด Stop ก่อน watchdog เริ่ม (ปิดเองไม่ได้)
wdt = WDT(timeout=8000)          # 8 วินาที (ค่าสูงสุดของ RP2350 ประมาณ 8.3 วินาที)

n = 0
while True:
    n += 1
    print("รอบ", n)
    wdt.feed()                   # ป้อนทุกรอบ = บอกว่ายังทำงานปกติ
    if n == 5:
        print("จำลองโปรแกรมค้าง ...")
        while True:              # ลูปไม่จบและไม่ feed → 8 วินาทีต่อมาบอร์ดรีเซ็ต
            pass
    time.sleep(1)
```

## ทดสอบ

1. บันทึกเป็น `main.py` เสียบไฟเลี้ยงบอร์ด รอ 30 วินาที
2. เปิด Thonny กด Stop แล้วเปิดไฟล์ `events.log` — จะเห็นบรรทัด `WATCHDOG รีเซ็ต` แสดงว่าบอร์ดรีเซ็ตตัวเองหลังจำลองการค้าง
3. **ลบ `main.py` ตัวทดสอบนี้ทิ้ง** ก่อนทำภารกิจถัดไป

## ใช้กับงานจริง

- เรียก `wdt.feed()` ในลูปหลักจุดเดียว — อย่าโปรยไว้ทุกที่ ไม่อย่างนั้นส่วนที่ค้างจะยังป้อนได้
- งานที่อาจรอนานกว่า 8 วินาที (ต่อ Wi-Fi, ส่ง HTTP) ให้ตั้ง `timeout` ของงานนั้นให้สั้นกว่า หรือแบ่งรอเป็นช่วงแล้ว feed ระหว่างรอ
- เปิด watchdog แล้ว **ปิดไม่ได้** จนกว่าจะรีเซ็ต — `lightsleep` นานกว่า 8 วินาทีจะโดนรีเซ็ต จึงต้องเลือกใช้อย่างใดอย่างหนึ่ง หรือหลับเป็นช่วงสั้น ๆ แล้ว feed',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}]', '{"type": "choice", "question": "ถ้าตั้ง WDT(timeout=8000) แล้วโปรแกรมไม่เรียก wdt.feed() นานเกิน 8 วินาที จะเกิดอะไรขึ้น", "options": ["โปรแกรมหยุดชั่วคราว", "บอร์ดรีเซ็ตตัวเอง", "Wi-Fi ถูกตัด", "ไม่มีอะไรเกิดขึ้น"], "answer": 1}', 20, 27, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 4), 3, 'ap-setup', 'ตั้งค่า Wi-Fi ผ่านโหมด Access Point', 'บอร์ดปล่อย Wi-Fi ของตัวเองพร้อมหน้าเว็บให้กรอกชื่อและรหัส Wi-Fi ปลายทาง',
'ถ้าจะมอบอุปกรณ์ให้คนอื่นใช้ เขาไม่ควรต้องแก้ `config.py` ใน Thonny — อุปกรณ์ IoT ทั่วไปแก้ปัญหานี้ด้วย **โหมด Access Point (AP)**: บอร์ดปล่อย Wi-Fi ของตัวเอง ผู้ใช้ต่อเข้าไปแล้วกรอกรหัส Wi-Fi บ้านบนหน้าเว็บ

## โค้ด `setup_ap.py`

```python
import json
import network
import socket
import time
import machine

ap = network.WLAN(network.AP_IF)
ap.config(ssid="Pico2W-Setup", password="bs4u1234")   # รหัสผ่านอย่างน้อย 8 ตัวอักษร
ap.active(True)
while not ap.active():
    time.sleep(0.2)
print("ต่อ Wi-Fi Pico2W-Setup แล้วเปิด http://%s/" % ap.ifconfig()[0])

FORM = """<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<h2>ตั้งค่า Wi-Fi</h2><form action="/save">
<p>ชื่อ Wi-Fi<br><input name="ssid" required></p>
<p>รหัสผ่าน<br><input name="pw" type="password"></p>
<button>บันทึก</button></form>"""

def unquote(s):                       # แปลง %E0%B8... และ + กลับเป็นข้อความ
    s = s.replace("+", " ")
    out, i = bytearray(), 0
    while i < len(s):
        if s[i] == "%" and i + 2 < len(s):
            out.append(int(s[i + 1:i + 3], 16)); i += 3
        else:
            out.extend(s[i].encode()); i += 1
    return out.decode()

s = socket.socket()
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("0.0.0.0", 80))
s.listen(1)
s.settimeout(300)                     # ไม่มีใครตั้งค่าภายใน 5 นาที → รีสตาร์ตไปลอง Wi-Fi เดิมอีกครั้ง
while True:
    try:
        cl, _ = s.accept()
    except OSError:
        machine.reset()
    cl.settimeout(10)
    line = cl.recv(1024).split(b"\r\n")[0].decode()
    path = line.split(" ")[1] if " " in line else "/"
    if path.startswith("/save?"):
        q = dict(p.split("=", 1) for p in path[6:].split("&") if "=" in p)
        with open("wifi.json", "w") as f:
            json.dump({"ssid": unquote(q.get("ssid", "")), "pw": unquote(q.get("pw", ""))}, f)
        cl.send(b"HTTP/1.0 200 OK\r\nContent-Type: text/html; charset=utf-8\r\n\r\n")
        cl.send("<meta charset=''utf-8''><h2>บันทึกแล้ว กำลังรีสตาร์ต...</h2>".encode())
        cl.close()
        time.sleep(1)
        machine.reset()
    cl.send(b"HTTP/1.0 200 OK\r\nContent-Type: text/html; charset=utf-8\r\n\r\n")
    cl.send(FORM.encode())
    cl.close()
```

## ให้ `wifi.py` อ่านค่าจาก `wifi.json`

แก้ส่วนบนของ `wifi.py` จากด่าน 1 ให้ลองอ่าน `wifi.json` ก่อน ถ้าไม่มีจึงใช้ `config.py`

```python
import json
try:
    with open("wifi.json") as f:
        _c = json.load(f)
    SSID, PASS = _c["ssid"], _c["pw"]
except OSError:
    SSID, PASS = config.WIFI_SSID, config.WIFI_PASS
```

แล้วเปลี่ยนบรรทัด `wlan.connect(...)` เป็น `wlan.connect(SSID, PASS)`

## ทดสอบ

1. รัน `setup_ap.py` — มือถือจะเห็น Wi-Fi ชื่อ `Pico2W-Setup`
2. ต่อด้วยรหัส `bs4u1234` แล้วเปิด `http://192.168.4.1/`
3. กรอกชื่อและรหัส Wi-Fi บ้าน กดบันทึก — บอร์ดรีสตาร์ต
4. ใน Thonny รัน `import wifi; print(wifi.connect())` ต้องได้ IP จากเราเตอร์บ้าน

> ถ้าไม่มีใครเข้ามาตั้งค่าภายใน 5 นาที บอร์ดจะรีสตาร์ตเอง (`settimeout(300)`) — กันอุปกรณ์ค้างอยู่ในโหมดตั้งค่าตอนเราเตอร์ดับชั่วคราว · ในภารกิจบอส เราจะเข้าโหมดนี้อัตโนมัติเมื่อต่อ Wi-Fi ไม่สำเร็จ · ในงานจริงควรเปลี่ยนรหัสผ่าน AP ของแต่ละเครื่องไม่ให้ซ้ำกัน',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}]', '{"type": "value", "question": "ในโหมด Access Point ค่าเริ่มต้น ต้องเปิดเบราว์เซอร์ไปที่ IP ใดเพื่อเข้าหน้าตั้งค่าของบอร์ด", "placeholder": "เช่น 10.0.0.1", "accept": ["192.168.4.1", "http://192.168.4.1", "http://192.168.4.1/"]}', 20, 27, 30, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (2, (SELECT id FROM lms_levels WHERE course_id = 2 AND order_index = 4), 4, 'smart-garden-boss', 'ภารกิจบอส: สวนอัจฉริยะผ่าน Wi-Fi', 'วัดดิน-อากาศส่งขึ้น MQTT สั่งรดน้ำจากมือถือ กันค้าง และเข้าโหมดตั้งค่าเองเมื่อ Wi-Fi ใช้ไม่ได้',
'ภารกิจสุดท้าย — ต่อยอดสถานีดูแลต้นไม้จากแล็บ Pico 2 ให้ **ออนไลน์** ดูและสั่งได้จากทุกที่

- ส่ง `{"soil", "t", "h"}` เข้า `.../garden` ทุก 60 วินาที (retain)
- ไฟจราจรบอกความชื้นดิน: เขียว ≥ 50% · เหลือง 30–49% · แดง < 30%
- ส่ง `water` เข้า `.../cmd` → เปิด **ปั๊มจำลอง** (โมดูลมอเตอร์สั่น) 5 วินาที แล้วปิดเอง
- `.../status` online / offline ด้วย Last Will
- Watchdog 8 วินาที · ต่อ Wi-Fi ไม่ได้ 3 ครั้งติด → เปิด `setup_ap.py` ให้ตั้งค่าใหม่

## ต่อสาย

ไฟจราจร GP13–15 · DHT22 GP22 · เซนเซอร์ดิน S → **GP26 (ADC0)** · มอเตอร์สั่น S → **GP16**, V → 3V3(OUT), G → GND

> งานจริงเปลี่ยนมอเตอร์สั่นเป็นโมดูลรีเลย์หรือ MOSFET ขับปั๊มน้ำ ห้ามต่อปั๊มเข้าขา GPIO ตรง ๆ

## โค้ด `main.py`

```python
import json
import os
import time
import dht
import machine
import ubinascii
from machine import Pin, ADC, WDT
from umqtt.simple import MQTTClient

time.sleep(3)                                    # เวลาให้กด Stop ใน Thonny
if "setup.flag" in os.listdir():                 # รอบก่อนต่อ Wi-Fi ไม่ได้ → เปิดโหมดตั้งค่า (ยังไม่เปิด watchdog)
    os.remove("setup.flag")
    import setup_ap                              # รอจนบันทึกค่าหรือครบ 5 นาที แล้วรีสตาร์ตเอง

import wifi
CID = ubinascii.hexlify(machine.unique_id()).decode()
BASE = "bs4u/" + CID
red, yellow, green = Pin(13, Pin.OUT), Pin(14, Pin.OUT), Pin(15, Pin.OUT)
pump = Pin(16, Pin.OUT, value=0)
soil, air = ADC(26), dht.DHT22(Pin(22))
DRY, WET = 12000, 42000                          # ค่าคาลิเบรตของคุณจากแล็บ Pico 2
pump_until = 0
client = None
fails = 0

def moisture():
    pct = (soil.read_u16() - DRY) * 100 / (WET - DRY)
    return max(0, min(100, round(pct)))

def show(m):
    red.value(m < 30); yellow.value(30 <= m < 50); green.value(m >= 50)

def on_message(topic, msg):
    global pump_until
    if msg.strip().lower() == b"water":
        pump.on()
        pump_until = time.ticks_add(time.ticks_ms(), 5000)
        client.publish(BASE + "/pump", "on")

def connect_all():
    global client
    wifi.connect(timeout=7)                      # สั้นกว่า watchdog
    client = MQTTClient("pico-" + CID, "broker.hivemq.com", keepalive=120)
    client.set_last_will(BASE + "/status", "offline", retain=True)
    client.set_callback(on_message)
    client.connect()
    client.subscribe(BASE + "/cmd")
    client.publish(BASE + "/status", "online", retain=True)

def report(m):
    data = {"soil": m}
    try:
        air.measure()
        data["t"], data["h"] = air.temperature(), air.humidity()
    except OSError:
        pass
    client.publish(BASE + "/garden", json.dumps(data), retain=True)

wdt = WDT(timeout=8000)
last = time.ticks_add(time.ticks_ms(), -60000)
while True:
    wdt.feed()
    m = moisture()
    show(m)
    if pump.value() and time.ticks_diff(time.ticks_ms(), pump_until) >= 0:
        pump.off()                               # ปิดปั๊มเองเสมอ แม้เน็ตหลุด
        if client:
            client.publish(BASE + "/pump", "off")
    try:
        if client is None:
            connect_all()
            fails = 0
        client.check_msg()
        if time.ticks_diff(time.ticks_ms(), last) >= 60000:
            report(m)
            last = time.ticks_ms()
    except OSError as e:
        print("เครือข่ายขัดข้อง:", e)
        client = None
        fails += 1
        if fails >= 3:                           # ต่อไม่ได้ 3 ครั้งติด → รีสตาร์ตเข้าโหมดตั้งค่า
            open("setup.flag", "w").close()
            machine.reset()
    time.sleep(0.5)
```

> ทำไมต้องรีสตาร์ตก่อนเข้าโหมดตั้งค่า: watchdog ที่เปิดแล้ว **ปิดไม่ได้** ถ้าเรียก `setup_ap` ตรง ๆ หน้าเว็บจะถูกรีเซ็ตทุก 8 วินาที จึงเขียนไฟล์ `setup.flag` ไว้ แล้วให้รอบบูตถัดไปเข้าโหมด AP ก่อนเปิด watchdog

## ทดสอบให้ผ่าน

1. แดชบอร์ดมือถือ (IoT MQTT Panel) แสดงความชื้นดิน อุณหภูมิ และสถานะ online
2. ยกเซนเซอร์ขึ้นจากดิน — ไฟเปลี่ยนเป็นแดง และค่าบนมือถือลดลงในรอบถัดไป
3. กดปุ่มส่ง `water` จากมือถือ — มอเตอร์สั่น 5 วินาทีแล้วหยุดเอง
4. ปิดเราเตอร์แล้วเปิดใหม่ — บอร์ดกลับมาออนไลน์เอง

ผ่านภารกิจนี้แล้วคุณพิชิตแล็บ Raspberry Pi Pico 2 W 🎉 รับโบนัสพิชิตแล็บ — ถ่ายรูปสวนของคุณพร้อมแดชบอร์ดบนมือถือ แล้วโพสต์ในหน้าผลงานได้เลย',
   '[{"name": "Raspberry Pi Pico 2 W (พร้อม Header)", "slug": "rpi-pico-2-wh"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Keyestudio DHT22/AM2302 (KS0430)", "slug": "keyestudio-ks0430"}, {"name": "Keyestudio Soil Humidity Sensor (KS0049)", "slug": "keyestudio-ks0049"}, {"name": "Keyestudio Vibration Motor Module (KS6044)", "slug": "keyestudio-ks6044"}]', '{"type": "choice", "question": "ในโค้ดบอส ถ้าส่งคำสั่ง water แล้วอินเทอร์เน็ตหลุดทันที ปั๊มจำลองจะเป็นอย่างไร", "options": ["ทำงานค้างไปจนกว่าเน็ตจะกลับมา", "หยุดเองหลังครบ 5 วินาที เพราะเช็กเวลาในลูปหลักทุกรอบ", "ไม่ทำงานเลย", "บอร์ดรีเซ็ตทันที"], "answer": 1}', 40, 55, 45, 'published');
