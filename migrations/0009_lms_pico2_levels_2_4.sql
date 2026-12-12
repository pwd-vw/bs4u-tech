-- LMS — เนื้อหา Raspberry Pi Pico 2 ด่าน 2-4 (ภารกิจ 6-19) · อุปกรณ์อ้างอิงสินค้า Keyestudio ที่มีในร้าน
-- สร้างจาก scratchpad gen_0009.py — แก้เนื้อหาต่อได้ที่ /admin/courses/
-- apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0009_lms_pico2_levels_2_4.sql

UPDATE lms_levels SET title = 'ด่าน 2 — สวิตช์และ PWM', summary = 'ต่อโมดูลไฟจราจร อ่านค่าสวิตช์ นับการกดแบบกันสัญญาณเด้ง และหรี่ไฟด้วย PWM' WHERE id = 2 AND course_id = 1;
UPDATE lms_levels SET title = 'ด่าน 3 — เซนเซอร์และ I2C', summary = 'วัดอุณหภูมิ-ความชื้นด้วย DHT22 ความกดอากาศด้วย BMP280 ผ่านบัส I2C และวัดระยะด้วย Ultrasonic' WHERE id = 3 AND course_id = 1;
UPDATE lms_levels SET title = 'ด่าน 4 — โปรเจกต์จริง: สถานีดูแลต้นไม้', summary = 'วัดความชื้นดินและอากาศ แสดงสถานะด้วยไฟ บันทึกข้อมูล และให้บอร์ดทำงานเองโดยไม่ต่อคอมพิวเตอร์' WHERE id = 4 AND course_id = 1;

INSERT INTO lms_missions (id, course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (6, 1, 2, 1, 'traffic-light', 'ต่อโมดูลไฟจราจร', 'ต่อสายบนเบรดบอร์ดครั้งแรก แล้วสั่งไฟแดง-เหลือง-เขียวทีละดวง',
'ด่านนี้เริ่มต่ออุปกรณ์ภายนอกบอร์ด — ใช้ **Pico 2 แบบมี Header** (หรือบัดกรีขาเอง) เสียบลงเบรดบอร์ด แล้วต่อสายจัมเปอร์ไปยังโมดูล

## ต่อสาย

| โมดูลไฟจราจร | Pico 2 |
|---|---|
| R (แดง) | GP13 |
| Y (เหลือง) | GP14 |
| G (เขียว) | GP15 |
| GND | GND |

> ถอดสาย USB ทุกครั้งก่อนต่อหรือย้ายสาย แล้วตรวจอีกรอบก่อนเสียบกลับ

## โค้ด

```python
from machine import Pin
import time

red = Pin(13, Pin.OUT)
yellow = Pin(14, Pin.OUT)
green = Pin(15, Pin.OUT)

def show(r, y, g):
    red.value(r)
    yellow.value(y)
    green.value(g)

while True:
    show(0, 0, 1)      # เขียว
    time.sleep(3)
    show(0, 1, 0)      # เหลือง
    time.sleep(1)
    show(1, 0, 0)      # แดง
    time.sleep(3)
```

## อธิบาย

- `Pin(13, Pin.OUT)` — ใช้ขา GP13 เป็นขาส่งออก ส่ง 3.3 V เมื่อเป็น 1 และ 0 V เมื่อเป็น 0
- ฟังก์ชัน `show()` รวมการสั่งไฟสามดวงไว้ที่เดียว อ่านง่ายและแก้ไขง่าย
- โมดูลมีตัวต้านทานจำกัดกระแสอยู่แล้ว จึงต่อกับขา GPIO ได้โดยตรง

## ลองเล่น

เพิ่มจังหวะ "แดง + เหลือง" ก่อนกลับเป็นเขียว เหมือนไฟจราจรบางประเทศ',
   '[{"name": "Raspberry Pi Pico 2 (พร้อม Header)", "slug": "rpi-pico-2-h"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}]',
   '{"type": "choice", "question": "ในโค้ดตัวอย่าง ไฟเหลืองติดนานกี่วินาทีในแต่ละรอบ", "options": ["0.5 วินาที", "1 วินาที", "3 วินาที", "7 วินาที"], "answer": 1}',
   20, 10, 20, 'published'),

  (7, 1, 2, 2, 'read-switch', 'อ่านค่าสวิตช์', 'ตั้งขาเป็นอินพุต ใช้ตัวต้านทาน pull-up ในชิป และดูค่าตอนกด-ปล่อย',
'ด่านที่แล้วเราสั่งงานออกไป ครั้งนี้รับค่าเข้ามา — โมดูลสวิตช์ชน (Collision Sensor) คือสวิตช์กดที่มีแขนยื่นออกมา ใช้ตรวจการชนหรือใช้เป็นปุ่มกดก็ได้

## ต่อสาย

| โมดูลสวิตช์ | Pico 2 |
|---|---|
| S (สัญญาณ) | GP16 |
| V / + | 3V3(OUT) |
| G / − | GND |

ไม่ต้องถอดโมดูลไฟจราจรออก — เราจะใช้ทั้งสองอย่างร่วมกันในภารกิจบอส

## โค้ด

```python
from machine import Pin
import time

switch = Pin(16, Pin.IN, Pin.PULL_UP)

while True:
    print(switch.value())
    time.sleep(0.2)
```

กด Run แล้วลองกดและปล่อยสวิตช์ ดูตัวเลขในช่อง Shell

## pull-up คืออะไร

ขาอินพุตที่ไม่ได้ต่อกับอะไรจะ "ลอย" อ่านได้ทั้ง 0 และ 1 สลับไปมาแบบสุ่ม `Pin.PULL_UP` เปิดตัวต้านทานในชิปที่ดึงขาไว้กับ 3.3 V ทำให้ค่าปกติเป็น **1** เสมอ จนกว่าสวิตช์จะดึงขาลงกราวด์

> จดไว้ว่าโมดูลของคุณให้ค่า **0 หรือ 1 ตอนกด** — ภารกิจถัดไปต้องใช้',
   '[{"name": "Raspberry Pi Pico 2 (พร้อม Header)", "slug": "rpi-pico-2-h"}, {"name": "Keyestudio Collision Sensor Module (KS0021)", "slug": "keyestudio-ks0021"}]',
   '{"type": "choice", "question": "เมื่อใช้ Pin.PULL_UP และยังไม่มีอะไรดึงขาลงกราวด์ ขาอินพุตจะอ่านค่าเป็นเท่าใด", "options": ["0", "1", "สุ่มระหว่าง 0 กับ 1", "3.3"], "answer": 1}',
   20, 10, 10, 'published'),

  (8, 1, 2, 3, 'press-counter', 'นับจำนวนครั้งที่กด', 'ตรวจจังหวะที่สวิตช์เปลี่ยนสถานะ และกันสัญญาณเด้งของหน้าสัมผัส',
'ถ้านับทุกครั้งที่อ่านได้ค่า "กด" ตัวเลขจะวิ่งขึ้นรัว ๆ ตลอดเวลาที่กดค้าง — เราต้องนับเฉพาะ **จังหวะที่เปลี่ยน** จากปล่อยเป็นกด

## โค้ด

```python
from machine import Pin
import time

switch = Pin(16, Pin.IN, Pin.PULL_UP)
PRESSED = 0          # ถ้าโมดูลของคุณให้ค่า 1 ตอนกด ให้แก้เป็น 1
count = 0
last = switch.value()

while True:
    now = switch.value()
    if now != last:
        time.sleep_ms(30)            # รอให้หน้าสัมผัสหยุดเด้ง
        now = switch.value()
        if now != last:
            if now == PRESSED:
                count += 1
                print("กดครั้งที่", count)
            last = now
    time.sleep_ms(5)
```

## สัญญาณเด้ง (bounce) คืออะไร

หน้าสัมผัสโลหะในสวิตช์ไม่ได้แตะกันสนิทในครั้งเดียว ช่วงไม่กี่มิลลิวินาทีแรกจะกระทบกันเด้งไปมา ไมโครคอนโทรลเลอร์อ่านเร็วมากจึงเห็นเป็นการกดหลายครั้ง การรอ 20–50 มิลลิวินาทีแล้วอ่านซ้ำช่วยตัดสัญญาณเด้งทิ้ง

## ลองเล่น

ลบบรรทัด `time.sleep_ms(30)` และ `now = switch.value()` ที่ตามมาออก แล้วกดสวิตช์เร็ว ๆ — ตัวเลขกระโดดเกินจริงไหม',
   '[{"name": "Raspberry Pi Pico 2 (พร้อม Header)", "slug": "rpi-pico-2-h"}, {"name": "Keyestudio Collision Sensor Module (KS0021)", "slug": "keyestudio-ks0021"}]',
   '{"type": "choice", "question": "เหตุผลที่ต้องรอประมาณ 30 มิลลิวินาทีแล้วอ่านค่าสวิตช์ซ้ำคืออะไร", "options": ["ให้ CPU ได้พัก", "กันสัญญาณเด้งของหน้าสัมผัสที่ทำให้นับเกิน", "ให้ไฟ 3.3 V คงที่", "MicroPython บังคับให้รอ"], "answer": 1}',
   20, 10, 15, 'published'),

  (9, 1, 2, 4, 'pwm-dimming', 'หรี่ไฟด้วย PWM', 'ใช้ PWM ปรับความสว่างของไฟเขียวให้ค่อย ๆ สว่างและหรี่',
'ขา GPIO ส่งได้แค่ 0 V หรือ 3.3 V แต่ถ้าสลับติด-ดับเร็วมากพอ ตาเราจะเห็นเป็นความสว่างเฉลี่ย นี่คือ **PWM (Pulse Width Modulation)**

## หลักการ

- **ความถี่ (freq)** — สลับกี่รอบต่อวินาที 1000 Hz เร็วพอที่ตามองไม่เห็นการกะพริบ
- **duty** — สัดส่วนเวลาที่ "ติด" ในแต่ละรอบ MicroPython ใช้ `duty_u16()` ค่า 0–65535
  - 0 = ดับตลอด
  - 65535 = ติดตลอด
  - ค่าครึ่งหนึ่ง = ติดครึ่งเวลา สว่างประมาณครึ่งหนึ่ง

## โค้ด

ใช้ไฟเขียวของโมดูลไฟจราจรที่ GP15

```python
from machine import Pin, PWM
import time

green = PWM(Pin(15))
green.freq(1000)

while True:
    for d in range(0, 65536, 1024):      # ค่อย ๆ สว่าง
        green.duty_u16(d)
        time.sleep_ms(15)
    for d in range(65535, -1, -1024):    # ค่อย ๆ หรี่
        green.duty_u16(d)
        time.sleep_ms(15)
```

## ลองเล่น

- เปลี่ยน `freq(1000)` เป็น `freq(10)` แล้วสังเกต — ตอนนี้ตาเห็นการกะพริบแล้ว
- PWM ใช้กับงานอื่นได้อีก เช่น ปรับความเร็วมอเตอร์ หมุนเซอร์โว และสร้างเสียงจากลำโพง',
   '[{"name": "Raspberry Pi Pico 2 (พร้อม Header)", "slug": "rpi-pico-2-h"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}]',
   '{"type": "value", "question": "ถ้าต้องการให้ไฟสว่างประมาณครึ่งหนึ่ง ต้องใส่ค่าใดใน duty_u16()", "placeholder": "ตัวเลข 0–65535", "accept": ["32768", "32767"]}',
   20, 10, 15, 'published'),

  (10, 1, 2, 5, 'level-2-boss', 'ภารกิจบอส: ไฟจราจรมีปุ่มคนข้าม', 'รวมสวิตช์กับไฟจราจร กดปุ่มแล้วไฟเปลี่ยนให้คนข้ามถนน',
'สร้างไฟจราจรหน้าทางม้าลาย — ปกติไฟ **เขียว** ให้รถวิ่ง เมื่อคนกดปุ่ม ไฟจะเปลี่ยนเป็น **เหลือง** 2 วินาที แล้วเป็น **แดง** 5 วินาทีให้คนข้าม จากนั้นกลับเป็นเขียว

ใช้การต่อสายเดิมจากภารกิจก่อนหน้า (ไฟจราจร GP13–15 · สวิตช์ GP16)

## โค้ดตั้งต้น

```python
from machine import Pin
import time

red = Pin(13, Pin.OUT)
yellow = Pin(14, Pin.OUT)
green = Pin(15, Pin.OUT)
switch = Pin(16, Pin.IN, Pin.PULL_UP)
PRESSED = 0          # แก้เป็น 1 ถ้าโมดูลของคุณให้ค่า 1 ตอนกด

def show(r, y, g):
    red.value(r)
    yellow.value(y)
    green.value(g)

show(0, 0, 1)
while True:
    if switch.value() == PRESSED:
        show(0, 1, 0)
        time.sleep(2)
        show(1, 0, 0)
        time.sleep(5)
        show(0, 0, 1)
        time.sleep(3)    # กันคนกดซ้ำทันที รถได้วิ่งอย่างน้อย 3 วินาที
    time.sleep_ms(20)
```

## ภารกิจเสริม (ไม่บังคับ)

- ระหว่างไฟแดง ให้ไฟแดงกะพริบเร็วในวินาทีสุดท้ายเพื่อเตือนคนข้าม
- ใช้ PWM ให้ไฟเขียวค่อย ๆ สว่างขึ้นตอนกลับมา

ผ่านภารกิจนี้แล้วคุณจบด่าน 2 — ด่าน 3 จะอ่านเซนเซอร์จริงทั้งแบบดิจิทัลและบัส I2C',
   '[{"name": "Raspberry Pi Pico 2 (พร้อม Header)", "slug": "rpi-pico-2-h"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Keyestudio Collision Sensor Module (KS0021)", "slug": "keyestudio-ks0021"}]',
   '{"type": "choice", "question": "ในโค้ดตั้งต้น หลังจากกดปุ่ม ต้องรอนานเท่าใดจนกว่าไฟจะกลับเป็นเขียว", "options": ["2 วินาที", "5 วินาที", "7 วินาที", "10 วินาที"], "answer": 2}',
   30, 20, 20, 'published'),

  (11, 1, 3, 1, 'dht22-humidity', 'วัดความชื้นด้วย DHT22', 'ใช้ไลบรารี dht ที่มากับ MicroPython อ่านอุณหภูมิและความชื้นสัมพัทธ์',
'DHT22 วัดอุณหภูมิอากาศและความชื้นสัมพัทธ์ ส่งข้อมูลเป็นสัญญาณดิจิทัลผ่านสายเส้นเดียว MicroPython มีไลบรารี `dht` ให้ใช้ทันที

## ต่อสาย

| DHT22 | Pico 2 |
|---|---|
| S / DATA | GP22 |
| V / + | 3V3(OUT) |
| G / − | GND |

## โค้ด

```python
from machine import Pin
import dht
import time

sensor = dht.DHT22(Pin(22))

while True:
    try:
        sensor.measure()
        print("อุณหภูมิ", sensor.temperature(), "°C  ความชื้น", sensor.humidity(), "%")
    except OSError:
        print("อ่านค่าไม่ได้ — ตรวจสายอีกครั้ง")
    time.sleep(2)
```

## ข้อควรรู้

- DHT22 อ่านได้ทุก 2 วินาที อ่านถี่กว่านี้จะได้ค่าเดิมหรือเกิดข้อผิดพลาด
- `try / except OSError` ช่วยให้โปรแกรมไม่หยุดเมื่ออ่านพลาดบางครั้ง ซึ่งเกิดได้ตามปกติ
- ถ้าใช้ DHT11 (KS0034) ให้เปลี่ยนเป็น `dht.DHT11(Pin(22))` — DHT11 ละเอียดน้อยกว่า

## ลองเล่น

หายใจรดเซนเซอร์เบา ๆ แล้วดูค่าความชื้นพุ่งขึ้น',
   '[{"name": "Raspberry Pi Pico 2 (พร้อม Header)", "slug": "rpi-pico-2-h"}, {"name": "Keyestudio DHT22/AM2302 (KS0430)", "slug": "keyestudio-ks0430"}]',
   '{"type": "range", "question": "ความชื้นสัมพัทธ์ที่ DHT22 ของคุณอ่านได้ (%)", "placeholder": "เช่น 65.2", "unit": "%", "min": 10, "max": 100}',
   20, 10, 15, 'published'),

  (12, 1, 3, 2, 'i2c-scan', 'สแกนอุปกรณ์บนบัส I2C', 'รู้จัก I2C บัสสองสายที่ต่ออุปกรณ์ได้หลายตัว แล้วหาที่อยู่ของ BMP280',
'**I2C** คือบัสสื่อสารที่ใช้สายเพียง 2 เส้น — **SDA** (ข้อมูล) และ **SCL** (สัญญาณนาฬิกา) ต่ออุปกรณ์หลายตัวบนสายคู่เดียวกันได้ แต่ละตัวมี **ที่อยู่ (address)** ของตัวเอง

## ต่อสาย BMP280

| BMP280 | Pico 2 |
|---|---|
| SDA | GP4 |
| SCL | GP5 |
| VCC | 3V3(OUT) |
| GND | GND |

GP4 และ GP5 คือขา SDA/SCL ของบัส I2C ช่อง 0 ใน Pico 2

## โค้ด

```python
from machine import Pin, I2C

i2c = I2C(0, sda=Pin(4), scl=Pin(5), freq=100000)
found = i2c.scan()
print(found)
print([hex(a) for a in found])
```

`scan()` ส่งคำถามไปทุกที่อยู่ แล้วคืนรายการที่อยู่ของอุปกรณ์ที่ตอบกลับ

## ถ้าได้ `[]` (รายการว่าง)

- ตรวจว่าไม่ได้สลับ SDA กับ SCL
- ตรวจไฟเลี้ยง 3V3 และ GND
- กดปุ่ม Stop แล้ว Run ใหม่',
   '[{"name": "Raspberry Pi Pico 2 (พร้อม Header)", "slug": "rpi-pico-2-h"}, {"name": "Keyestudio BMP280 (KS0405)", "slug": "keyestudio-ks0405"}]',
   '{"type": "value", "question": "ที่อยู่ของ BMP280 ที่ scan() พบ (ตัวเลขฐานสิบ หรือฐานสิบหกแบบ 0x..)", "placeholder": "เช่น 60 หรือ 0x3c", "accept": ["118", "119", "0x76", "0x77", "[118]", "[119]"]}',
   20, 10, 10, 'published'),

  (13, 1, 3, 3, 'bmp280-pressure', 'อ่านความกดอากาศ BMP280', 'อ่านรีจิสเตอร์ผ่าน I2C และแปลงค่าดิบด้วยค่าคาลิเบรตจากโรงงาน',
'BMP280 วัดความกดอากาศและอุณหภูมิ ค่าที่อ่านจากชิปเป็น "ค่าดิบ" ต้องนำมาคำนวณร่วมกับค่าคาลิเบรตที่โรงงานบันทึกไว้ในชิปแต่ละตัว ภารกิจนี้เขียนตัวอ่านเองทั้งหมดโดยไม่ต้องติดตั้งไลบรารีเพิ่ม

ใช้การต่อสายเดิมจากภารกิจก่อน (SDA GP4 · SCL GP5)

## โค้ด

```python
from machine import Pin, I2C
import struct
import time

i2c = I2C(0, sda=Pin(4), scl=Pin(5), freq=100000)
ADDR = i2c.scan()[0]                       # ที่อยู่ที่พบในภารกิจก่อน

print("chip id:", hex(i2c.readfrom_mem(ADDR, 0xD0, 1)[0]))   # BMP280 = 0x58

# ค่าคาลิเบรต 24 ไบต์ เริ่มที่รีจิสเตอร์ 0x88
T1, T2, T3, P1, P2, P3, P4, P5, P6, P7, P8, P9 = struct.unpack("<HhhHhhhhhhhh", i2c.readfrom_mem(ADDR, 0x88, 24))
i2c.writeto_mem(ADDR, 0xF4, bytes([0x27]))  # เริ่มวัดต่อเนื่อง (normal mode)

def read():
    d = i2c.readfrom_mem(ADDR, 0xF7, 6)
    adc_p = (d[0] << 12) | (d[1] << 4) | (d[2] >> 4)
    adc_t = (d[3] << 12) | (d[4] << 4) | (d[5] >> 4)
    v1 = (adc_t / 16384 - T1 / 1024) * T2
    v2 = (adc_t / 131072 - T1 / 8192) ** 2 * T3
    t_fine = v1 + v2
    temp = t_fine / 5120
    v1 = t_fine / 2 - 64000
    v2 = v1 * v1 * P6 / 32768 + v1 * P5 * 2
    v2 = v2 / 4 + P4 * 65536
    v1 = (P3 * v1 * v1 / 524288 + P2 * v1) / 524288
    v1 = (1 + v1 / 32768) * P1
    p = (1048576 - adc_p - v2 / 4096) * 6250 / v1
    p = p + (P9 * p * p / 2147483648 + p * P8 / 32768 + P7) / 16
    return temp, p / 100                     # °C, hPa

while True:
    t, p = read()
    print(round(t, 1), "°C ", round(p, 1), "hPa")
    time.sleep(1)
```

## ทำความเข้าใจ

- `readfrom_mem(ที่อยู่, รีจิสเตอร์, จำนวนไบต์)` — อ่านข้อมูลจากรีจิสเตอร์ภายในชิป
- `struct.unpack("<HhhH…")` — แปลงไบต์เป็นตัวเลข `H` = ไม่มีเครื่องหมาย 16 บิต `h` = มีเครื่องหมาย 16 บิต `<` = ไบต์ต่ำมาก่อน
- สูตรคำนวณมาจากเอกสาร (datasheet) ของ BMP280
- ความกดอากาศที่ระดับน้ำทะเลประมาณ 1013 hPa และลดลงราว 1 hPa ทุกความสูง 8 เมตร

## ลองเล่น

ยกบอร์ดขึ้นลงช่วงบันไดหนึ่งชั้น ดูค่าความกดอากาศเปลี่ยน',
   '[{"name": "Raspberry Pi Pico 2 (พร้อม Header)", "slug": "rpi-pico-2-h"}, {"name": "Keyestudio BMP280 (KS0405)", "slug": "keyestudio-ks0405"}]',
   '{"type": "range", "question": "ความกดอากาศที่ BMP280 ของคุณอ่านได้ (hPa)", "placeholder": "เช่น 1008.6", "unit": "hPa", "min": 850, "max": 1100}',
   20, 15, 20, 'published'),

  (14, 1, 3, 4, 'ultrasonic-distance', 'วัดระยะด้วย Ultrasonic', 'ส่งคลื่นเสียงแล้วจับเวลาเสียงสะท้อน คำนวณเป็นระยะทาง',
'เซนเซอร์ Ultrasonic ส่งคลื่นเสียงความถี่สูงเกินกว่าหูได้ยินออกไป แล้วจับเวลาที่เสียงสะท้อนกลับมา เสียงเดินทางในอากาศประมาณ 343 เมตรต่อวินาที เราจึงคำนวณระยะทางได้

## ต่อสาย

| SR01 | Pico 2 |
|---|---|
| VCC | 3V3(OUT) |
| Trig | GP17 |
| Echo | GP18 |
| GND | GND |

> จ่ายไฟ 3.3 V เท่านั้น — ถ้าจ่าย 5 V ขา Echo จะส่งสัญญาณ 5 V เข้าขาของ Pico 2 ซึ่งรับได้แค่ 3.3 V

## โค้ด

```python
from machine import Pin, time_pulse_us
import time

trig = Pin(17, Pin.OUT)
echo = Pin(18, Pin.IN)

def distance_cm():
    trig.low()
    time.sleep_us(2)
    trig.high()
    time.sleep_us(10)                    # สั่งยิงคลื่น 10 ไมโครวินาที
    trig.low()
    t = time_pulse_us(echo, 1, 30000)    # เวลาที่ Echo เป็น 1 (ไป-กลับ)
    if t < 0:
        return None                      # ไม่มีเสียงสะท้อนภายใน 30 ms
    return t / 58                        # ไมโครวินาที → เซนติเมตร

while True:
    d = distance_cm()
    print("ไม่พบวัตถุ" if d is None else f"{d:.1f} cm")
    time.sleep(0.3)
```

## ทำไมหารด้วย 58

เสียงเดินทาง 1 เซนติเมตรใช้เวลาประมาณ 29 ไมโครวินาที เวลาที่วัดได้เป็นเวลาไป **และ** กลับ จึงใช้ 29 × 2 = 58 ไมโครวินาทีต่อระยะ 1 เซนติเมตร

## ลองเล่น

วัดระยะถึงผนังด้วยตลับเมตร แล้วเทียบกับค่าที่เซนเซอร์อ่านได้',
   '[{"name": "Raspberry Pi Pico 2 (พร้อม Header)", "slug": "rpi-pico-2-h"}, {"name": "Keyestudio SR01 Ultrasonic Sensor V2 (KS0375)", "slug": "keyestudio-ks0375"}]',
   '{"type": "choice", "question": "time_pulse_us() วัดได้ 1160 ไมโครวินาที วัตถุอยู่ห่างประมาณเท่าใด", "options": ["10 cm", "20 cm", "40 cm", "58 cm"], "answer": 1}',
   20, 10, 15, 'published'),

  (15, 1, 3, 5, 'level-3-boss', 'ภารกิจบอส: เครื่องเตือนระยะถอยรถ', 'รวม Ultrasonic กับไฟจราจร แสดงระยะเป็นสีไฟ',
'สร้างเซนเซอร์ถอยรถ — วัตถุอยู่ไกลกว่า 30 cm ไฟ **เขียว** · 10–30 cm ไฟ **เหลือง** · ใกล้กว่า 10 cm ไฟ **แดง**

ใช้การต่อสายเดิม (ไฟจราจร GP13–15 · Ultrasonic Trig GP17 Echo GP18)

## โค้ดตั้งต้น

```python
from machine import Pin, time_pulse_us
import time

red = Pin(13, Pin.OUT)
yellow = Pin(14, Pin.OUT)
green = Pin(15, Pin.OUT)
trig = Pin(17, Pin.OUT)
echo = Pin(18, Pin.IN)
NEAR = 10
FAR = 30

def show(r, y, g):
    red.value(r)
    yellow.value(y)
    green.value(g)

def distance_cm():
    trig.low(); time.sleep_us(2)
    trig.high(); time.sleep_us(10)
    trig.low()
    t = time_pulse_us(echo, 1, 30000)
    return None if t < 0 else t / 58

while True:
    d = distance_cm()
    if d is None or d > FAR:
        show(0, 0, 1)
    elif d >= NEAR:
        show(0, 1, 0)
    else:
        show(1, 0, 0)
    time.sleep(0.1)
```

## ภารกิจเสริม (ไม่บังคับ)

- เมื่อใกล้กว่า 10 cm ให้ไฟแดงกะพริบเร็วขึ้นตามระยะที่ใกล้ลง
- อ่านค่า 3 ครั้งแล้วใช้ค่ากลาง (median) เพื่อลดค่ากระโดด

ผ่านภารกิจนี้แล้วคุณจบด่าน 3 — ด่านสุดท้ายจะรวมทุกอย่างเป็นสถานีดูแลต้นไม้',
   '[{"name": "Raspberry Pi Pico 2 (พร้อม Header)", "slug": "rpi-pico-2-h"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Keyestudio SR01 Ultrasonic Sensor V2 (KS0375)", "slug": "keyestudio-ks0375"}]',
   '{"type": "choice", "question": "ถ้าวัตถุอยู่ห่าง 18 cm ไฟดวงใดจะติด", "options": ["แดง", "เหลือง", "เขียว", "ดับทุกดวง"], "answer": 1}',
   30, 20, 20, 'published'),

  (16, 1, 4, 1, 'soil-calibrate', 'วัดความชื้นในดินและคาลิเบรต', 'อ่านเซนเซอร์แอนะล็อกด้วย ADC แล้วแปลงเป็นเปอร์เซ็นต์จากค่าดินแห้ง-ดินเปียก',
'เซนเซอร์ความชื้นดินให้แรงดันไฟที่เปลี่ยนตามความชื้น เราอ่านด้วย ADC เหมือนตอนอ่านอุณหภูมิชิปในด่าน 1 แต่ใช้ขาภายนอก

## ต่อสาย

| เซนเซอร์ดิน | Pico 2 |
|---|---|
| S / AO | GP26 (ADC0) |
| V / + | 3V3(OUT) |
| G / − | GND |

## ขั้นที่ 1 — อ่านค่าดิบ

```python
from machine import ADC
import time

soil = ADC(26)
while True:
    print(soil.read_u16())
    time.sleep(1)
```

จดค่า 2 ค่า:
1. **DRY** — ตอนเซนเซอร์อยู่ในอากาศหรือดินแห้งสนิท
2. **WET** — ตอนจุ่มส่วนที่เป็นแผ่นลงในน้ำ (ห้ามให้น้ำโดนส่วนวงจรด้านบน)

## ขั้นที่ 2 — แปลงเป็นเปอร์เซ็นต์

```python
DRY = 12000      # แก้เป็นค่าที่คุณวัดได้
WET = 42000

def moisture_percent(raw):
    pct = (raw - DRY) * 100 / (WET - DRY)
    return max(0, min(100, round(pct)))

print(moisture_percent(soil.read_u16()), "%")
```

สูตรนี้ใช้ได้ทั้งเซนเซอร์ที่ค่าเพิ่มขึ้นและลดลงเมื่อดินชื้น เพราะคำนวณจากค่า DRY และ WET ที่คุณวัดเอง

> เซนเซอร์แบบขั้วโลหะจะสึกกร่อนถ้าเสียบในดินชื้นและจ่ายไฟตลอดเวลา — งานจริงควรจ่ายไฟเฉพาะตอนอ่าน',
   '[{"name": "Raspberry Pi Pico 2 (พร้อม Header)", "slug": "rpi-pico-2-h"}, {"name": "Keyestudio Soil Humidity Sensor (KS0049)", "slug": "keyestudio-ks0049"}]',
   '{"type": "choice", "question": "DRY = 12000, WET = 42000 และอ่านค่าได้ 27000 ความชื้นดินเป็นกี่เปอร์เซ็นต์", "options": ["25%", "50%", "64%", "90%"], "answer": 1}',
   20, 10, 20, 'published'),

  (17, 1, 4, 2, 'data-logger', 'บันทึกข้อมูลลงไฟล์ในบอร์ด', 'เขียนไฟล์ CSV ลงหน่วยความจำ Flash ของ Pico 2 แล้วเปิดดูใน Thonny',
'Pico 2 มีหน่วยความจำ Flash 4 MB ที่ MicroPython ใช้เป็นที่เก็บไฟล์ได้ เราจะบันทึกค่าอุณหภูมิและความชื้นจาก DHT22 ลงไฟล์ CSV ซึ่งเปิดด้วย Excel หรือ Google Sheets ได้

ต่อ DHT22 ไว้ที่ GP22 เหมือนด่าน 3

## โค้ด

```python
from machine import Pin
import dht
import time

sensor = dht.DHT22(Pin(22))

with open("log.csv", "a") as f:
    if f.tell() == 0:                       # ไฟล์ใหม่ → เขียนหัวตาราง
        f.write("seconds,temp_c,humidity\n")

start = time.time()
for i in range(10):
    sensor.measure()
    line = f"{time.time() - start},{sensor.temperature()},{sensor.humidity()}\n"
    with open("log.csv", "a") as f:
        f.write(line)
    print(line, end="")
    time.sleep(5)
```

## เปิดดูไฟล์

ใน Thonny เลือกเมนู **View → Files** จะเห็นไฟล์ `log.csv` ในส่วน "Raspberry Pi Pico" ดับเบิลคลิกเพื่อเปิด หรือคลิกขวาเลือก **Download** มาที่คอมพิวเตอร์

## ข้อควรรู้

- โหมด `"a"` (append) เขียนต่อท้ายไฟล์เดิม ส่วนโหมด `"w"` ลบของเดิมแล้วเขียนใหม่
- เปิด-ปิดไฟล์ทุกครั้งที่เขียน ข้อมูลจึงไม่หายถ้าไฟดับกลางทาง
- Flash เขียนซ้ำได้จำนวนจำกัด งานจริงควรบันทึกทุก 1–10 นาที ไม่ใช่ทุกวินาที',
   '[{"name": "Raspberry Pi Pico 2 (พร้อม Header)", "slug": "rpi-pico-2-h"}, {"name": "Keyestudio DHT22/AM2302 (KS0430)", "slug": "keyestudio-ks0430"}]',
   '{"type": "choice", "question": "open(\"log.csv\", \"a\") ต่างจาก open(\"log.csv\", \"w\") อย่างไร", "options": ["\"a\" อ่านอย่างเดียว", "\"a\" เขียนต่อท้ายข้อมูลเดิม ส่วน \"w\" ลบของเดิมแล้วเขียนใหม่", "\"a\" เขียนเร็วกว่า", "ไม่ต่างกัน"], "answer": 1}',
   20, 10, 15, 'published'),

  (18, 1, 4, 3, 'run-standalone', 'ให้บอร์ดทำงานเองโดยไม่ต่อคอมพิวเตอร์', 'บันทึกโปรแกรมเป็น main.py ให้รันทันทีเมื่อเสียบไฟ',
'ที่ผ่านมาโปรแกรมทำงานเมื่อกด Run ใน Thonny เท่านั้น อุปกรณ์จริงต้องทำงานเองทันทีที่เสียบไฟ แม้ไม่ได้ต่อคอมพิวเตอร์

## วิธีทำ

1. เปิดโปรแกรมไฟกะพริบจากด่าน 1 (หรือโปรแกรมใดก็ได้ที่มี `while True:`)
2. เลือก **File → Save as…** แล้วเลือก **Raspberry Pi Pico**
3. ตั้งชื่อไฟล์ว่า `main.py`
4. ถอดสาย USB แล้วเสียบกับที่ชาร์จมือถือหรือพาวเวอร์แบงก์ — โปรแกรมจะเริ่มทำงานเอง

## ลำดับการเริ่มทำงานของ MicroPython

1. รัน `boot.py` (ถ้ามี) — ใช้ตั้งค่าระบบ
2. รัน `main.py` (ถ้ามี) — โปรแกรมหลักของเรา

## หยุดโปรแกรมเพื่อแก้ไข

เสียบบอร์ดกลับเข้าคอมพิวเตอร์แล้วกด **Stop** ใน Thonny (หรือ Ctrl+C ในช่อง Shell) จากนั้นแก้ไขหรือลบ `main.py` ได้ตามปกติ

> ใส่ `time.sleep(2)` ไว้บรรทัดแรกของ `main.py` เพื่อให้มีเวลากด Stop ก่อนโปรแกรมเริ่มทำงานหนัก',
   '[{"name": "Raspberry Pi Pico 2 (พร้อม Header)", "slug": "rpi-pico-2-h"}]',
   '{"type": "choice", "question": "ต้องบันทึกไฟล์ในบอร์ดด้วยชื่อใด MicroPython จึงจะรันโปรแกรมเองเมื่อเสียบไฟ", "options": ["start.py", "run.py", "main.py", "code.txt"], "answer": 2}',
   20, 10, 10, 'published'),

  (19, 1, 4, 4, 'plant-station-boss', 'ภารกิจบอส: สถานีดูแลต้นไม้', 'รวมเซนเซอร์ดิน DHT22 ไฟสถานะ และบันทึกข้อมูล เป็นอุปกรณ์ที่ใช้งานได้จริง',
'ภารกิจสุดท้าย — สร้างสถานีดูแลต้นไม้ที่ทำงานเองทั้งวัน

- ไฟ **เขียว** — ดินชื้นพอ
- ไฟ **เหลือง** — ดินเริ่มแห้ง ควรรดน้ำเร็ว ๆ นี้
- ไฟ **แดง** — ดินแห้ง ต้องรดน้ำ
- บันทึกความชื้นดิน อุณหภูมิ และความชื้นอากาศลง `log.csv` ทุก 10 นาที

## ต่อสาย (รวมจากภารกิจก่อน)

ไฟจราจร GP13–15 · DHT22 GP22 · เซนเซอร์ดิน GP26

## โค้ดตั้งต้น

```python
from machine import Pin, ADC
import dht
import time

time.sleep(2)                       # เวลาให้กด Stop ก่อนเริ่ม
red, yellow, green = Pin(13, Pin.OUT), Pin(14, Pin.OUT), Pin(15, Pin.OUT)
soil = ADC(26)
air = dht.DHT22(Pin(22))

DRY, WET = 12000, 42000             # ค่าคาลิเบรตของคุณจากภารกิจแรกของด่านนี้
DRY_ALERT = 30                      # ต่ำกว่านี้ = ต้องรดน้ำ (%)
SOON = 50                           # ต่ำกว่านี้ = เริ่มแห้ง (%)
LOG_EVERY = 600                     # บันทึกทุก 600 วินาที (10 นาที)

def show(r, y, g):
    red.value(r); yellow.value(y); green.value(g)

def moisture():
    pct = (soil.read_u16() - DRY) * 100 / (WET - DRY)
    return max(0, min(100, round(pct)))

last_log = -LOG_EVERY
while True:
    m = moisture()
    if m < DRY_ALERT:
        show(1, 0, 0)
    elif m < SOON:
        show(0, 1, 0)
    else:
        show(0, 0, 1)
    if time.time() - last_log >= LOG_EVERY:
        last_log = time.time()
        try:
            air.measure()
            t, h = air.temperature(), air.humidity()
        except OSError:
            t, h = "", ""
        with open("log.csv", "a") as f:
            f.write(f"{last_log},{m},{t},{h}\n")
    time.sleep(2)
```

## ขั้นตอน

1. แก้ค่า `DRY` และ `WET` เป็นค่าที่คาลิเบรตไว้
2. ทดสอบใน Thonny ก่อน — ยกเซนเซอร์ขึ้นจากดินแล้วดูไฟเปลี่ยนเป็นแดง
3. บันทึกเป็น `main.py` แล้วเสียบพาวเวอร์แบงก์ไว้ข้างกระถาง
4. ผ่านไปหนึ่งวัน ดาวน์โหลด `log.csv` มาทำกราฟใน Google Sheets

ผ่านภารกิจนี้แล้วคุณจบหลักสูตร Raspberry Pi Pico 2 ตั้งแต่ศูนย์ 🎉 รับโบนัสจบหลักสูตร — หลักสูตรถัดไป Pico 2 W จะส่งข้อมูลนี้ขึ้นอินเทอร์เน็ตผ่าน Wi-Fi',
   '[{"name": "Raspberry Pi Pico 2 (พร้อม Header)", "slug": "rpi-pico-2-h"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Keyestudio DHT22/AM2302 (KS0430)", "slug": "keyestudio-ks0430"}, {"name": "Keyestudio Soil Humidity Sensor (KS0049)", "slug": "keyestudio-ks0049"}]',
   '{"type": "choice", "question": "ถ้าความชื้นดินอ่านได้ 25% โดยตั้ง DRY_ALERT = 30 และ SOON = 50 ไฟดวงใดจะติด", "options": ["เขียว", "เหลือง", "แดง", "ดับทุกดวง"], "answer": 2}',
   40, 20, 30, 'published');

-- ปรับข้อความท้ายภารกิจบอสด่าน 1 ให้ตรงกับด่าน 2 ใหม่
UPDATE lms_missions SET body_md = replace(body_md, 'ด่าน 2 จะใช้ปุ่มกดและ PWM ควบคุมความสว่างของไฟ', 'ด่าน 2 จะต่อโมดูลไฟจราจร อ่านค่าสวิตช์ และหรี่ไฟด้วย PWM') WHERE id = 5;
