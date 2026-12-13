-- LMS — แล็บ ESP32-S3 (Keyestudio MD0750 N16R8) course id 3 ด่าน 1-4 · 19 ภารกิจ · เหรียญ 17/34/68/136 + โบนัส 45 = 300 · XP 420
-- เขียนด้วย Arduino (esp32 core 3.x) · ทุก sketch คอมไพล์ผ่านกับ esp32:esp32:esp32s3 (FlashSize=16M, PSRAM=opi, app3M_fat9M_16MB)
-- ปลดล็อกด่าน 2-4 ด้วย MD0750 · ขา: ไฟจราจร 4/5/6, DHT22 7, I2C 8/9, ดิน 1, สวิตช์ 15, มอเตอร์ 16, touch 14, RGB 38
-- สร้างจาก scratchpad gen_0020.py · apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0020_lms_esp32s3_course.sql

UPDATE lms_courses SET status = 'published', completion_coins = 45, completion_xp = 200,
  title = 'ESP32-S3 AI Smartie — Wi-Fi, Bluetooth และ AIoT', board = 'Keyestudio ESP32-S3 N16R8 (MD0750)',
  summary = 'เขียน Arduino บน ESP32-S3 N16R8 ตั้งแต่ไฟ RGB เซนเซอร์ PSRAM เว็บแดชบอร์ด MQTT Bluetooth LE จนถึง AI ตรวจจับค่าผิดปกติบนบอร์ด',
  products_json = '[{"sku": "SBC-ESP-KYS-MD0750", "name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}]', updated_at = datetime('now') WHERE id = 3;

INSERT INTO lms_levels (course_id, order_index, title, summary, is_free) VALUES
  (3, 1, 'ด่าน 1 — ปลุก ESP32-S3', 'รู้จักบอร์ด ตั้งค่า Arduino IDE คุมไฟ RGB และ GPIO อ่านสวิตช์ และสร้างโคมไฟแบบสัมผัส', 1),
  (3, 2, 'ด่าน 2 — เซนเซอร์และหน่วยความจำ', 'อ่าน ADC, DHT22, BMP280 ผ่าน I2C ใช้ PSRAM 8MB และระบบไฟล์ใน Flash 16MB บันทึกข้อมูล', 0),
  (3, 3, 'ด่าน 3 — Wi-Fi, MQTT และ Bluetooth', 'ต่อ Wi-Fi ตั้งเวลา NTP ทำเว็บแดชบอร์ด ส่งข้อมูลผ่าน MQTT และคุยกับมือถือด้วย Bluetooth LE', 0),
  (3, 4, 'ด่าน 4 — AIoT: โปรเจกต์จริง', 'หลับลึกประหยัดไฟ อัปเดตโปรแกรมผ่าน Wi-Fi (OTA) ตรวจจับค่าผิดปกติบนบอร์ด และสร้างสวนอัจฉริยะ', 0);

INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 1), 1, 'meet-esp32-s3', 'รู้จัก ESP32-S3 N16R8', 'สเปก หน่วยความจำ และขาที่ห้ามใช้บนบอร์ด MD0750',
'Keyestudio MD0750 คือบอร์ดพัฒนาแบบ **ESP32-S3-DevKitC-1** ที่ใช้ชิป ESP32-S3 ของ Espressif รุ่นหน่วยความจำ **N16R8** — มี Wi-Fi และ Bluetooth ในตัว ประมวลผลเร็ว และหน่วยความจำมากพอสำหรับงาน AIoT (AI + IoT)

## สเปกที่ควรรู้

| รายการ | ค่า |
|---|---|
| ชิป | ESP32-S3 — Xtensa LX7 2 คอร์ สูงสุด 240 MHz พร้อมคำสั่งเร่งงาน AI (vector instructions) |
| SRAM ในชิป | 512 KB |
| **N16** | Flash **16 MB** — เก็บโปรแกรมและไฟล์ |
| **R8** | PSRAM **8 MB** (Octal SPI) — หน่วยความจำเสริมสำหรับข้อมูลก้อนใหญ่ |
| ไร้สาย | Wi-Fi 4 (2.4 GHz) และ Bluetooth 5 (LE) |
| ไฟ RGB บนบอร์ด | ต่อที่ **GPIO38** |
| ระดับสัญญาณ | **3.3 V** |
| ขนาด | ประมาณ 70 × 28 มม. ขา header 2 แถว แถวละ 22 ขา |

"AI Smartie" ในชื่อสินค้าหมายถึงสเปก N16R8 ที่แรงพอสำหรับงาน AI บนบอร์ด เช่น ผู้ช่วยสั่งงานด้วยเสียง (ต้องต่อไมโครโฟนและลำโพงเพิ่ม) — แล็บนี้เริ่มจาก AI ขนาดเล็กที่ใช้เซนเซอร์ชุดเดิมได้ในด่าน 4

## ขาที่ห้ามใช้หรือควรเลี่ยง

| ขา | เหตุผล |
|---|---|
| GPIO35, 36, 37 | **ใช้กับ PSRAM แบบ Octal** ของรุ่น R8 — ห้ามต่ออะไร |
| GPIO19, 20 | สาย USB D− / D+ ของชิป |
| GPIO43, 44 | TX / RX ของ Serial (ใช้อัปโหลดโปรแกรม) |
| GPIO0, 3, 45, 46 | ขา strapping กำหนดโหมดตอนบูต — เลี่ยงถ้าไม่จำเป็น |
| GPIO38 | ต่อไฟ RGB บนบอร์ดอยู่แล้ว |

แล็บนี้ใช้ GPIO1, 4–9, 14–16 ซึ่งปลอดภัยทั้งหมด

## เทียบกับ Raspberry Pi Pico 2 W

ทั้งคู่เป็นไมโครคอนโทรลเลอร์ที่ต่อ Wi-Fi ได้ แต่ ESP32-S3 เร็วกว่า มี PSRAM และ Flash ใหญ่กว่า มี Bluetooth และขาแบบสัมผัส (touch) ในตัว — แล็บนี้เขียนด้วย **Arduino (C++)** ซึ่งเป็นภาษาที่ใช้กันมากที่สุดกับ ESP32

> สัญญาณ 3.3 V — อย่าต่ออุปกรณ์ที่ส่งสัญญาณ 5 V เข้าขา GPIO โดยตรง',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}]', '{"type": "choice", "question": "ตัวเลข R8 ในชื่อ ESP32-S3-N16R8 หมายถึงอะไร", "options": ["Flash 8 MB", "PSRAM 8 MB", "CPU 8 คอร์", "GPIO 8 ขา"], "answer": 1}', 10, 3, 5, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 1), 2, 'arduino-setup', 'ตั้งค่า Arduino IDE สำหรับ ESP32-S3', 'ติดตั้งบอร์ด ESP32 ไดรเวอร์ และตั้งค่า Flash/PSRAM ให้ตรงกับรุ่น N16R8',
'## 1. ติดตั้ง

1. ดาวน์โหลด **Arduino IDE 2** จาก https://www.arduino.cc/en/software
2. เปิด **Boards Manager** (ไอคอนบอร์ดด้านซ้าย) ค้นหา `esp32` แล้วติดตั้ง **esp32 by Espressif Systems** (เวอร์ชัน 3.x)
3. ไดรเวอร์ USB: บอร์ดใช้ชิปแปลง USB เป็น Serial ตระกูล **CH340** — macOS / Linux รุ่นใหม่มักใช้ได้ทันที ถ้า Windows ไม่เห็นพอร์ต ให้ติดตั้งไดรเวอร์จาก https://www.wch.cn/downloads/CH341SER_ZIP.html

## 2. ตั้งค่าเมนู Tools — สำคัญที่สุดของด่านนี้

| เมนู | ค่า |
|---|---|
| Board | **ESP32S3 Dev Module** |
| Flash Size | **16MB (128Mb)** |
| PSRAM | **OPI PSRAM** |
| Partition Scheme | **16M Flash (3MB APP/9.9MB FATFS)** |
| USB CDC On Boot | ดูหัวข้อถัดไป |
| Port | พอร์ตของบอร์ด (เช่น `COM5` หรือ `/dev/cu.wchusbserial…`) |

ถ้าเลือก PSRAM ผิด (Disabled หรือ QSPI) โปรแกรมจะมองไม่เห็นหน่วยความจำ 8 MB หรือบูตไม่ขึ้น

## 3. ช่อง USB-C ช่องไหน

- ช่องที่ผ่านชิป **CH340** (มักเขียนว่า `COM` หรือ `UART`) — ตั้ง **USB CDC On Boot: Disabled**
- ถ้าบอร์ดของคุณมีอีกช่องเขียนว่า `USB` (ต่อตรงเข้าชิป ESP32-S3) และเลือกใช้ช่องนั้น — ตั้ง **USB CDC On Boot: Enabled** ไม่อย่างนั้น Serial Monitor จะว่างเปล่า

## 4. โปรแกรมแรก: ถามชิปว่าเป็นใคร

```cpp
void setup() {
  Serial.begin(115200);
  delay(1000);
  Serial.println("สวัสดี ESP32-S3!");
  Serial.printf("ชิป %s rev %d, %d คอร์, %lu MHz\n", ESP.getChipModel(), ESP.getChipRevision(),
                ESP.getChipCores(), (unsigned long)ESP.getCpuFreqMHz());
  Serial.printf("Flash: %lu MB\n", (unsigned long)(ESP.getFlashChipSize() / 1024 / 1024));
  Serial.printf("PSRAM: %lu bytes\n", (unsigned long)ESP.getPsramSize());
}

void loop() {}
```

กด **Upload** (ลูกศรขวา) แล้วเปิด **Serial Monitor** ตั้งความเร็ว **115200 baud** — กดปุ่ม **RST** บนบอร์ดหนึ่งครั้งเพื่อให้โปรแกรมเริ่มใหม่ขณะเปิดจอดูอยู่

## อัปโหลดไม่ผ่าน?

ถ้าขึ้น `Failed to connect to ESP32-S3` ให้ **กดปุ่ม BOOT ค้าง → กด RST แล้วปล่อย → ปล่อย BOOT** แล้วกด Upload อีกครั้ง (บังคับเข้าโหมดรับโปรแกรม)',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}]', '{"type": "value", "question": "รันโปรแกรมแล้วบรรทัด Flash: บอกว่ากี่ MB (ตอบเป็นตัวเลข)", "placeholder": "ตัวเลข", "accept": ["16", "16mb"]}', 20, 3, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 1), 3, 'rgb-led', 'ไฟ RGB บนบอร์ด', 'ผสมสีแดง เขียว น้ำเงิน ด้วย rgbLedWrite() บน GPIO38',
'บนบอร์ดมีไฟ **RGB แบบระบุตำแหน่งได้** (addressable LED ตระกูล WS2812) หนึ่งดวง ต่ออยู่ที่ **GPIO38** — ใช้สายสัญญาณเส้นเดียวกำหนดได้ทุกสี

## โค้ด

```cpp
const int RGB_PIN = 38;

void setup() {}

void loop() {
  rgbLedWrite(RGB_PIN, 40, 0, 0);   // แดง  (ค่า 0–255 ต่อสี)
  delay(500);
  rgbLedWrite(RGB_PIN, 0, 40, 0);   // เขียว
  delay(500);
  rgbLedWrite(RGB_PIN, 0, 0, 40);   // น้ำเงิน
  delay(500);
  rgbLedWrite(RGB_PIN, 40, 25, 0);  // แดง + เขียว = เหลืองส้ม
  delay(500);
  rgbLedWrite(RGB_PIN, 0, 0, 0);    // ดับ
  delay(500);
}
```

## สิ่งที่ควรรู้

- ค่าสูงสุดของแต่ละสีคือ 255 แต่ไฟดวงนี้สว่างมาก ใช้ราว 20–60 ก็พอ และไม่แสบตา
- ผสมสีแบบแสง: แดง+เขียว = เหลือง · เขียว+น้ำเงิน = ฟ้า · แดง+น้ำเงิน = ม่วง · ทุกสีเท่ากัน = ขาว
- ลองทำไฟรุ้งโดยค่อย ๆ เปลี่ยนค่าในลูป `for`

> ถ้าไฟไม่ติดเลย ให้ลองเปลี่ยน `RGB_PIN` เป็น `48` — บอร์ด DevKitC-1 บางรุ่นต่อไฟ RGB ที่ GPIO48 · ถ้าสีสลับกัน (สั่งแดงแต่ได้เขียว) แปลว่าไฟเป็นรุ่นที่เรียงสีต่างกัน ให้สลับค่าสองตัวแรก',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}]', '{"type": "choice", "question": "rgbLedWrite(38, 0, 40, 40) จะได้ไฟสีใด", "options": ["เหลือง", "ม่วง", "ฟ้า (cyan)", "ขาว"], "answer": 2}', 20, 3, 10, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 1), 4, 'gpio-traffic', 'GPIO: ไฟจราจรและสวิตช์', 'สั่งขาออก digitalWrite อ่านขาเข้า digitalRead และนับการกดสวิตช์',
'## ต่อสาย

| อุปกรณ์ | ขาโมดูล | ESP32-S3 |
|---|---|---|
| ไฟจราจร | R | GPIO4 |
| | Y | GPIO5 |
| | G | GPIO6 |
| | GND | GND |
| สวิตช์ชน (KS0021) | S | GPIO15 |
| | V / + | 3V3 |
| | G / − | GND |

## โค้ด: กดสวิตช์แล้วไฟเลื่อนดวง

```cpp
const int RED = 4, YELLOW = 5, GREEN = 6, SW = 15;
int presses = 0;
int lastState = HIGH;

void setup() {
  Serial.begin(115200);
  pinMode(RED, OUTPUT);
  pinMode(YELLOW, OUTPUT);
  pinMode(GREEN, OUTPUT);
  pinMode(SW, INPUT_PULLUP);       // ไม่กด = HIGH, กด = LOW
}

void loop() {
  int state = digitalRead(SW);
  if (lastState == HIGH && state == LOW) {   // เพิ่งถูกกด (ขอบขาลง)
    presses++;
    Serial.printf("กดครั้งที่ %d\n", presses);
    delay(30);                     // กันสัญญาณเด้ง (debounce)
  }
  lastState = state;

  int step = presses % 3;          // 0 = แดง, 1 = เหลือง, 2 = เขียว
  digitalWrite(RED, step == 0);
  digitalWrite(YELLOW, step == 1);
  digitalWrite(GREEN, step == 2);
}
```

## เข้าใจโค้ด

- `pinMode(..., OUTPUT)` / `digitalWrite(ขา, HIGH/LOW)` — สั่งไฟติด/ดับ (HIGH = 3.3 V)
- `INPUT_PULLUP` — เปิดตัวต้านทานดึงขึ้นในชิป ขาจึงเป็น HIGH เมื่อไม่มีอะไรกด
- นับเฉพาะ **จังหวะที่เปลี่ยนจาก HIGH เป็น LOW** จึงไม่นับซ้ำขณะกดค้าง
- `presses % 3` — เศษจากการหาร 3 วนค่า 0, 1, 2 ไปเรื่อย ๆ

> ถ้านับตอนปล่อยแทนตอนกด แปลว่าโมดูลของคุณให้สัญญาณกลับด้าน — สลับ `HIGH` กับ `LOW` ในเงื่อนไข',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Keyestudio Collision Sensor Module (KS0021)", "slug": "keyestudio-ks0021"}]', '{"type": "choice", "question": "เปิดเครื่องแล้วกดสวิตช์ 4 ครั้ง ไฟดวงใดจะติด", "options": ["แดง", "เหลือง", "เขียว", "ดับทุกดวง"], "answer": 1}', 20, 3, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 1), 5, 'level-1-boss', 'ภารกิจบอส: โคมไฟแบบสัมผัส', 'ใช้ขา touch ในตัวชิปสลับโหมด และหรี่ไฟด้วย PWM',
'ESP32-S3 มี **ขาสัมผัส (capacitive touch)** ในตัว — แตะสายไฟหรือแผ่นโลหะที่ต่อกับขาก็สั่งงานได้โดยไม่ต้องมีปุ่ม ภารกิจนี้สร้างโคมไฟ 3 โหมด สลับด้วยการแตะ

- โหมด 0 — ปิด
- โหมด 1 — ไฟเขียวหายใจ (ค่อย ๆ สว่างและหรี่ด้วย PWM)
- โหมด 2 — ไฟเขียวเต็มดวง + ไฟ RGB สีส้มอบอุ่น

## ต่อสาย

ไฟจราจรเหมือนภารกิจก่อน (ใช้ดวงเขียว GPIO6) · เสียบสายจัมเปอร์ตัวผู้ที่ **GPIO14** ปล่อยปลายอีกด้านไว้ หรือติดกับฟอยล์อะลูมิเนียมเป็นแผ่นสัมผัส

## โค้ด

```cpp
const int TOUCH_PIN = 14, GREEN = 6, RGB_PIN = 38;
uint32_t baseline;
int mode = 0;
bool wasTouched = false;

void setup() {
  Serial.begin(115200);
  ledcAttach(GREEN, 5000, 8);         // PWM 5 kHz ความละเอียด 8 บิต (ค่า 0–255)
  delay(500);
  baseline = touchRead(TOUCH_PIN);    // อย่าแตะสายตอนเปิดเครื่อง
  Serial.printf("ค่าตอนไม่แตะ: %lu\n", (unsigned long)baseline);
}

void loop() {
  uint32_t v = touchRead(TOUCH_PIN);
  bool touched = v > baseline * 1.3;  // ESP32-S3: แตะแล้วค่าเพิ่มขึ้น
  if (touched && !wasTouched) {
    mode = (mode + 1) % 3;
    Serial.printf("โหมด %d (ค่า %lu)\n", mode, (unsigned long)v);
  }
  wasTouched = touched;

  if (mode == 0) {
    ledcWrite(GREEN, 0);
    rgbLedWrite(RGB_PIN, 0, 0, 0);
  } else if (mode == 1) {
    int b = (millis() / 8) % 512;     // 0→511 แล้ววนใหม่
    ledcWrite(GREEN, b < 256 ? b : 511 - b);
    rgbLedWrite(RGB_PIN, 0, 0, 0);
  } else {
    ledcWrite(GREEN, 255);
    rgbLedWrite(RGB_PIN, 30, 10, 0);
  }
  delay(20);
}
```

## PWM คืออะไร

PWM (Pulse Width Modulation) เปิด-ปิดไฟเร็วมาก (5,000 ครั้งต่อวินาที) แล้วปรับสัดส่วนเวลาที่เปิด — เปิด 50% ของเวลา ตาเราจะเห็นไฟสว่างครึ่งเดียว `ledcAttach()` ผูกขากับวงจร PWM ในชิป แล้ว `ledcWrite(ขา, ค่า)` กำหนดความสว่าง 0–255

## ปรับแต่ง

ถ้าแตะแล้วไม่เปลี่ยนโหมด ให้ดูค่าที่พิมพ์ใน Serial Monitor ตอนแตะ แล้วลดตัวคูณ `1.3` ลง · ถ้าเปลี่ยนเองโดยไม่แตะ ให้เพิ่มตัวคูณ',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}]', '{"type": "choice", "question": "บน ESP32-S3 เมื่อแตะขา touch ค่าที่ได้จาก touchRead() เปลี่ยนอย่างไร", "options": ["ลดลง", "เพิ่มขึ้น", "เป็น 0 เสมอ", "ไม่เปลี่ยน"], "answer": 1}', 30, 5, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 2), 1, 'adc-soil', 'อ่านค่าแอนะล็อก: เซนเซอร์ความชื้นดิน', 'ใช้ ADC 12 บิต อ่านแรงดันจากเซนเซอร์ และแปลงเป็นเปอร์เซ็นต์',
'## ต่อสาย

| เซนเซอร์ดิน (KS0049) | ESP32-S3 |
|---|---|
| S / AO | **GPIO1** (ADC1 ช่อง 0) |
| V / + | 3V3 |
| G / − | GND |

## โค้ด

```cpp
const int SOIL = 1;
const int DRY = 700, WET = 2600;   // แก้เป็นค่าที่คุณวัดได้

void setup() {
  Serial.begin(115200);
  analogReadResolution(12);        // 0–4095
}

void loop() {
  int raw = analogRead(SOIL);
  int mv = analogReadMilliVolts(SOIL);
  int pct = constrain(map(raw, DRY, WET, 0, 100), 0, 100);
  Serial.printf("raw=%4d  %4d mV  ความชื้นดิน %3d%%\n", raw, mv, pct);
  delay(1000);
}
```

## คาลิเบรต

1. ถือเซนเซอร์ไว้กลางอากาศ (แห้งสุด) จดค่า `raw` → ใส่ใน `DRY`
2. จุ่มขาเซนเซอร์ลงแก้วน้ำ (เปียกสุด) จดค่า → ใส่ใน `WET`
3. อัปโหลดใหม่ ปักลงดินกระถาง — ได้เปอร์เซ็นต์ที่ใช้งานจริง

## ADC1 กับ ADC2

ESP32-S3 มีวงจร ADC สองชุด

- **ADC1** — GPIO1 ถึง GPIO10 · ใช้ได้เสมอ
- **ADC2** — GPIO11 ถึง GPIO20 · **ใช้ไม่ได้ขณะเปิด Wi-Fi** เพราะ Wi-Fi ใช้วงจรนี้อยู่

แล็บนี้จะเปิด Wi-Fi ในด่าน 3 จึงต่อเซนเซอร์แอนะล็อกที่ ADC1 ตั้งแต่ตอนนี้

> `analogReadMilliVolts()` ใช้ค่าคาลิเบรตจากโรงงานในชิป ได้แรงดันแม่นกว่าคำนวณจาก `raw` เอง — แต่สำหรับเปอร์เซ็นต์ความชื้น ค่า `raw` ก็เพียงพอ',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio Soil Humidity Sensor (KS0049)", "slug": "keyestudio-ks0049"}]', '{"type": "choice", "question": "ทำไมแล็บนี้ต่อเซนเซอร์แอนะล็อกที่ GPIO1 (ADC1) แทนขาในกลุ่ม ADC2", "options": ["ADC1 ละเอียดกว่า", "ADC2 ใช้ไม่ได้ขณะเปิด Wi-Fi", "ADC2 รับได้แค่ 5 V", "ADC1 อ่านได้เฉพาะดิจิทัล"], "answer": 1}', 20, 5, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 2), 2, 'dht22', 'วัดอุณหภูมิและความชื้นด้วย DHT22', 'ติดตั้งไลบรารีจาก Library Manager แล้วอ่านค่าทุก 2 วินาที',
'## ติดตั้งไลบรารี

เปิด **Library Manager** (ไอคอนหนังสือด้านซ้าย) ค้นหาแล้วติดตั้ง **DHT sensor library** by Adafruit — ถ้าถามว่าจะติดตั้งไลบรารีที่ต้องใช้ร่วมด้วยไหม (Adafruit Unified Sensor) ให้กด **Install All**

## ต่อสาย

| DHT22 (KS0430) | ESP32-S3 |
|---|---|
| S / DATA | **GPIO7** |
| V / + | 3V3 |
| G / − | GND |

## โค้ด

```cpp
#include <DHT.h>

DHT dht(7, DHT22);

void setup() {
  Serial.begin(115200);
  dht.begin();
}

void loop() {
  delay(2000);                       // DHT22 อ่านได้ไม่ถี่กว่าทุก 2 วินาที
  float t = dht.readTemperature();
  float h = dht.readHumidity();
  if (isnan(t) || isnan(h)) {
    Serial.println("อ่าน DHT22 ไม่สำเร็จ — ตรวจสายสัญญาณ");
    return;
  }
  Serial.printf("อุณหภูมิ %.1f °C  ความชื้น %.1f %%  รู้สึกเหมือน %.1f °C\n",
                t, h, dht.computeHeatIndex(t, h, false));
}
```

## เข้าใจผลลัพธ์

- `isnan()` — ตรวจว่าค่าเป็น NaN (Not a Number) ซึ่งไลบรารีคืนมาเมื่ออ่านพลาด อย่านำค่านี้ไปคำนวณต่อ
- **ดัชนีความร้อน (heat index)** — อุณหภูมิที่ร่างกายรู้สึกเมื่อรวมความชื้น อากาศร้อนชื้นแบบเมืองไทยมักรู้สึกร้อนกว่าตัวเลขจริงหลายองศา
- ลองเป่าลมหายใจใส่เซนเซอร์ ความชื้นจะพุ่งขึ้นแล้วค่อย ๆ ลดลง',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio DHT22/AM2302 (KS0430)", "slug": "keyestudio-ks0430"}]', '{"type": "value", "question": "ควรอ่านค่า DHT22 ห่างกันอย่างน้อยกี่วินาที (ตอบเป็นตัวเลข)", "placeholder": "ตัวเลข", "accept": ["2"]}', 20, 6, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 2), 3, 'i2c-bmp280', 'I2C: ความกดอากาศด้วย BMP280', 'สแกนหาอุปกรณ์บนบัส I2C แล้วอ่านอุณหภูมิ ความกดอากาศ และความสูง',
'**I2C** ใช้สายเพียง 2 เส้น — **SDA** (ข้อมูล) และ **SCL** (นาฬิกา) ต่ออุปกรณ์หลายตัวบนสายคู่เดียวกัน แยกกันด้วย **ที่อยู่ (address)** · บน ESP32-S3 เลือกขา I2C ได้เกือบทุกขา แล็บนี้ใช้ GPIO8 / GPIO9

## ติดตั้งไลบรารีและต่อสาย

Library Manager → ติดตั้ง **Adafruit BMP280 Library** (กด Install All)

| BMP280 (KS0405) | ESP32-S3 |
|---|---|
| SDA | **GPIO8** |
| SCL | **GPIO9** |
| VCC | 3V3 |
| GND | GND |

## โค้ด

```cpp
#include <Wire.h>
#include <Adafruit_BMP280.h>

Adafruit_BMP280 bmp;

void setup() {
  Serial.begin(115200);
  delay(500);
  Wire.begin(8, 9);                       // SDA = GPIO8, SCL = GPIO9
  for (uint8_t addr = 1; addr < 127; addr++) {
    Wire.beginTransmission(addr);
    if (Wire.endTransmission() == 0) Serial.printf("พบอุปกรณ์ที่ 0x%02X\n", addr);
  }
  if (!bmp.begin(0x76) && !bmp.begin(0x77)) {
    Serial.println("ไม่พบ BMP280 — ตรวจสาย SDA/SCL");
    while (true) delay(1000);
  }
}

void loop() {
  Serial.printf("%.2f °C  %.1f hPa  ความสูงโดยประมาณ %.0f m\n",
                bmp.readTemperature(), bmp.readPressure() / 100.0, bmp.readAltitude(1013.25));
  delay(2000);
}
```

## ทดสอบ

- ความกดอากาศระดับน้ำทะเลประมาณ **1013 hPa** — กรุงเทพฯ จะได้ใกล้เคียงค่านี้
- ยกบอร์ดจากพื้นขึ้นเหนือศีรษะ ความกดอากาศลดลงเล็กน้อย (ราว 0.12 hPa ต่อความสูง 1 เมตร)
- ค่า "ความสูง" คำนวณจากความกดอากาศ จึงเปลี่ยนตามสภาพอากาศด้วย ใช้ดูการเปลี่ยนแปลงความสูงได้ แต่ไม่ใช่ความสูงจริงแบบ GPS',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio BMP280 (KS0405)", "slug": "keyestudio-ks0405"}]', '{"type": "value", "question": "โปรแกรมสแกนพบ BMP280 ที่ที่อยู่ใด (ตอบแบบ 0x..)", "placeholder": "เช่น 0x3C", "accept": ["0x76", "0x77", "118", "119"]}', 20, 6, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 2), 4, 'psram-ffat', 'PSRAM 8MB และระบบไฟล์ใน Flash', 'จองหน่วยความจำก้อนใหญ่ด้วย ps_malloc และเขียนไฟล์ที่อยู่รอดหลังปิดเครื่อง',
'รุ่น N16R8 มีหน่วยความจำมากกว่าไมโครคอนโทรลเลอร์ทั่วไปหลายเท่า

| หน่วยความจำ | ขนาด | ลักษณะ |
|---|---|---|
| SRAM ในชิป | 512 KB | เร็วที่สุด แต่ Wi-Fi และระบบใช้ไปส่วนหนึ่ง |
| **PSRAM** | 8 MB | ข้อมูลหายเมื่อปิดเครื่อง — ใช้เก็บข้อมูลก้อนใหญ่ระหว่างทำงาน |
| **Flash** | 16 MB | ข้อมูลอยู่ถาวร — เก็บโปรแกรมและ **ไฟล์** |

ภารกิจนี้ต้องตั้ง **PSRAM: OPI PSRAM** และ **Partition Scheme: 16M Flash (3MB APP/9.9MB FATFS)** ตามด่าน 1

## โค้ด

```cpp
#include <FFat.h>

void setup() {
  Serial.begin(115200);
  delay(1000);
  Serial.printf("PSRAM ทั้งหมด %lu bytes, ว่าง %lu bytes\n",
                (unsigned long)ESP.getPsramSize(), (unsigned long)ESP.getFreePsram());

  // จอง 400 KB ใน PSRAM — ใหญ่เกินกว่าจะวางใน SRAM สบาย ๆ
  float *buf = (float *)ps_malloc(100000 * sizeof(float));
  if (!buf) {
    Serial.println("จอง PSRAM ไม่ได้ — ตรวจเมนู Tools > PSRAM");
    return;
  }
  for (int i = 0; i < 100000; i++) buf[i] = i * 0.5f;
  Serial.printf("buf[99999] = %.1f\n", buf[99999]);
  free(buf);

  // ระบบไฟล์ FAT ในพาร์ทิชันขนาด 9.9 MB (true = ฟอร์แมตให้ถ้ายังไม่เคยใช้)
  if (!FFat.begin(true)) {
    Serial.println("เปิดระบบไฟล์ไม่ได้ — ตรวจ Partition Scheme");
    return;
  }
  File f = FFat.open("/boot.txt", FILE_APPEND);
  f.printf("เปิดเครื่อง ทำงานไป %lu ms\n", millis());
  f.close();

  f = FFat.open("/boot.txt");
  while (f.available()) Serial.write(f.read());
  f.close();
  Serial.printf("ใช้ไป %lu / %lu bytes\n", (unsigned long)FFat.usedBytes(), (unsigned long)FFat.totalBytes());
}

void loop() {}
```

## ทดสอบ

กดปุ่ม RST หลายครั้ง — ไฟล์ `boot.txt` มีบรรทัดเพิ่มขึ้นทุกครั้ง เพราะไฟล์อยู่ใน Flash ที่ไม่หายเมื่อรีเซ็ตหรือถอดไฟ

> Flash เขียนซ้ำได้จำกัด (ราวหลักหมื่นถึงแสนครั้งต่อบล็อก) — อย่าเขียนไฟล์ทุกวินาที ให้รวบรวมใน PSRAM ก่อนแล้วค่อยเขียนเป็นช่วง ซึ่งเป็นแนวคิดของภารกิจบอสถัดไป',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}]', '{"type": "range", "question": "นำค่า PSRAM ทั้งหมดที่บอร์ดของคุณพิมพ์ออกมา หารด้วย 1,048,576 ได้ประมาณกี่ MB (ทศนิยม 1 ตำแหน่ง)", "placeholder": "เช่น 7.9", "unit": "MB", "min": 7.5, "max": 8.1}', 20, 6, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 2), 5, 'level-2-boss', 'ภารกิจบอส: เครื่องบันทึกข้อมูลสวน', 'เก็บค่าทุก 10 วินาทีใน PSRAM เขียนค่าเฉลี่ยรายนาทีลงไฟล์ CSV และไฟบอกความชื้นดิน',
'รวมเซนเซอร์ทั้งด่านเป็นเครื่องบันทึกข้อมูล (data logger)

- อ่านความชื้นดิน อุณหภูมิ ความชื้นอากาศ **ทุก 10 วินาที** เก็บใน **ring buffer** บน PSRAM (เก็บย้อนหลังได้ 1 วัน)
- ทุก 1 นาที เขียน **ค่าเฉลี่ย** ลงไฟล์ `/log.csv` ใน Flash
- ไฟจราจร: เขียว = ดินชื้นพอ (≥ 50%) · เหลือง = เริ่มแห้ง (30–49%) · แดง = ต้องรดน้ำ (< 30%)
- พิมพ์ `dump` ใน Serial Monitor เพื่อดูไฟล์ · `clear` เพื่อลบ

## ต่อสาย (รวมจากภารกิจก่อน)

ไฟจราจร GPIO4–6 · DHT22 GPIO7 · เซนเซอร์ดิน GPIO1

## โค้ด

```cpp
#include <DHT.h>
#include <FFat.h>

const int RED = 4, YELLOW = 5, GREEN = 6, SOIL = 1;
const int DRY = 700, WET = 2600;           // ค่าคาลิเบรตของคุณ

struct Sample { uint32_t ms; float t, h; int soil; };
const int N = 8640;                        // 1 วัน ที่ทุก 10 วินาที
Sample *ring;
int head = 0, count = 0;
DHT dht(7, DHT22);
unsigned long lastSample = 0, lastSave = 0;

int soilPct() {
  return constrain(map(analogRead(SOIL), DRY, WET, 0, 100), 0, 100);
}

void setup() {
  Serial.begin(115200);
  pinMode(RED, OUTPUT);
  pinMode(YELLOW, OUTPUT);
  pinMode(GREEN, OUTPUT);
  dht.begin();
  ring = (Sample *)ps_malloc(N * sizeof(Sample));   // ประมาณ 138 KB ใน PSRAM
  if (!ring || !FFat.begin(true)) {
    Serial.println("ตรวจการตั้งค่า PSRAM / Partition Scheme");
    while (true) delay(1000);
  }
  Serial.println("พิมพ์ dump เพื่อดู log.csv หรือ clear เพื่อลบ");
}

void loop() {
  unsigned long now = millis();

  if (now - lastSample >= 10000) {
    lastSample = now;
    Sample s = { (uint32_t)now, dht.readTemperature(), dht.readHumidity(), soilPct() };
    ring[head] = s;
    head = (head + 1) % N;
    if (count < N) count++;
    digitalWrite(RED, s.soil < 30);
    digitalWrite(YELLOW, s.soil >= 30 && s.soil < 50);
    digitalWrite(GREEN, s.soil >= 50);
  }

  if (now - lastSave >= 60000 && count > 0) {
    lastSave = now;
    float t = 0, h = 0, soil = 0;
    int n = 0, nt = 0;
    for (int i = 1; i <= 6 && i <= count; i++) {     // 6 ค่าล่าสุด = 1 นาที
      const Sample &s = ring[(head - i + N) % N];
      soil += s.soil;
      n++;
      if (!isnan(s.t) && !isnan(s.h)) { t += s.t; h += s.h; nt++; }
    }
    File f = FFat.open("/log.csv", FILE_APPEND);
    if (nt) f.printf("%lu,%.1f,%.1f,%.0f\n", now / 1000, t / nt, h / nt, soil / n);
    else f.printf("%lu,,,%.0f\n", now / 1000, soil / n);
    f.close();
  }

  if (Serial.available()) {
    String cmd = Serial.readStringUntil(''\n'');
    cmd.trim();
    if (cmd == "dump") {
      File f = FFat.open("/log.csv");
      while (f && f.available()) Serial.write(f.read());
      f.close();
    } else if (cmd == "clear") {
      FFat.remove("/log.csv");
      Serial.println("ลบ log.csv แล้ว");
    }
  }
}
```

## Ring buffer คืออะไร

อาร์เรย์ขนาดคงที่ที่เขียนวนเป็นวงกลม — เมื่อถึงช่องสุดท้าย `head` จะกลับไปช่อง 0 แล้วเขียนทับข้อมูลเก่าที่สุด จึงเก็บ "ข้อมูลล่าสุด N ค่า" ได้ตลอดโดยหน่วยความจำไม่โตขึ้น

## ทดสอบให้ผ่าน

1. ปล่อยทิ้งไว้ 5 นาที แล้วพิมพ์ `dump` — ต้องเห็นอย่างน้อย 4–5 บรรทัด
2. ยกเซนเซอร์ดินขึ้น ไฟเปลี่ยนเป็นแดงภายใน 10 วินาที
3. คัดลอกข้อความจาก `dump` ไปวางใน Google Sheets แล้วแยกคอลัมน์ด้วยจุลภาค ทำกราฟได้ทันที',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Keyestudio DHT22/AM2302 (KS0430)", "slug": "keyestudio-ks0430"}, {"name": "Keyestudio Soil Humidity Sensor (KS0049)", "slug": "keyestudio-ks0049"}]', '{"type": "value", "question": "เก็บตัวอย่างทุก 10 วินาที 1 วัน (24 ชั่วโมง) ได้กี่ตัวอย่าง (ตอบเป็นตัวเลข)", "placeholder": "ตัวเลข", "accept": ["8640"]}', 30, 11, 30, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 3), 1, 'wifi-ntp', 'เชื่อมต่อ Wi-Fi และตั้งเวลาไทย', 'ใช้ WiFi.h ต่อเครือข่าย เก็บรหัสผ่านแยกไฟล์ และดึงเวลาจาก NTP',
'## 1. เก็บรหัส Wi-Fi แยกไฟล์

ใน Arduino IDE กดปุ่ม **⋯** มุมขวาบนของแท็บโค้ด → **New Tab** ตั้งชื่อ `secrets.h`

```cpp
#define WIFI_SSID "ชื่อ Wi-Fi ของคุณ"
#define WIFI_PASS "รหัสผ่าน Wi-Fi"
```

แยกไว้แบบนี้เวลาแชร์โค้ดหรือโพสต์ผลงานจะได้ไม่เผลอส่งรหัสผ่านไปด้วย — ทุกโปรเจกต์ในด่าน 3–4 ต้องมีแท็บ `secrets.h` นี้ (คัดลอกได้ด้วย **Sketch → Add File…**)

## 2. โค้ด

```cpp
#include <WiFi.h>
#include <time.h>
#include "secrets.h"

void setup() {
  Serial.begin(115200);
  WiFi.mode(WIFI_STA);                 // โหมดลูกข่าย ต่อเข้าเราเตอร์
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  Serial.print("กำลังเชื่อมต่อ");
  for (int i = 0; i < 40 && WiFi.status() != WL_CONNECTED; i++) {
    delay(500);
    Serial.print(".");
  }
  if (WiFi.status() != WL_CONNECTED) {
    Serial.printf("\nไม่สำเร็จ status=%d\n", WiFi.status());
    return;
  }
  Serial.printf("\nIP %s  RSSI %d dBm\n", WiFi.localIP().toString().c_str(), WiFi.RSSI());
  configTzTime("ICT-7", "pool.ntp.org", "time.google.com");   // เขตเวลาไทย UTC+7
}

void loop() {
  struct tm t;
  if (getLocalTime(&t)) Serial.println(&t, "%Y-%m-%d %H:%M:%S");
  delay(5000);
}
```

## เข้าใจโค้ด

- ESP32-S3 ต่อได้เฉพาะ Wi-Fi **2.4 GHz** — ถ้าเราเตอร์แยกชื่อ 5 GHz ให้เลือกชื่อ 2.4 GHz
- `status` ที่พบบ่อย: `3` = ต่อแล้ว (WL_CONNECTED) · `1` = ไม่พบชื่อ Wi-Fi · `4` = เชื่อมต่อล้มเหลว (มักเป็นรหัสผิด) · `6` = ถูกตัดการเชื่อมต่อ
- `configTzTime("ICT-7", ...)` — สตริงเขตเวลาแบบ POSIX: ชื่อ `ICT` (Indochina Time) และ `-7` ซึ่งในรูปแบบนี้ **เครื่องหมายกลับด้าน** หมายถึง UTC**+7**
- หลังตั้งเวลาแล้ว ชิปจะซิงก์เวลากับ NTP ใหม่เองเป็นระยะ',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}]', '{"type": "choice", "question": "configTzTime(\"ICT-7\", ...) ตั้งเขตเวลาเป็นเท่าใด", "options": ["UTC−7", "UTC+7", "UTC+0", "UTC+17"], "answer": 1}', 20, 11, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 3), 2, 'web-dashboard', 'เว็บแดชบอร์ดบนบอร์ด', 'WebServer + JSON API + mDNS เปิดดูค่าเซนเซอร์และสั่งไฟจากมือถือ',
'ให้ ESP32-S3 เป็นเว็บเซิร์ฟเวอร์ในบ้าน เปิดจากมือถือด้วยชื่อ `http://esp32s3.local` ไม่ต้องจำ IP

- `GET /` — หน้าแดชบอร์ด (อัปเดตเองทุก 5 วินาที)
- `GET /api` — ค่าล่าสุดเป็น **JSON**
- `GET /light?c=red` — สั่งไฟ (`red` / `yellow` / `green` / `off`)

## ติดตั้งไลบรารี

Library Manager → **ArduinoJson** by Benoit Blanchon (เวอร์ชัน 7)

## โค้ด (อย่าลืมแท็บ secrets.h)

```cpp
#include <WiFi.h>
#include <WebServer.h>
#include <ESPmDNS.h>
#include <ArduinoJson.h>
#include <DHT.h>
#include "secrets.h"

WebServer server(80);
DHT dht(7, DHT22);
const int LIGHTS[3] = {4, 5, 6};
const char *NAMES[3] = {"red", "yellow", "green"};
int current = -1;

const char PAGE[] PROGMEM = R"HTML(<!doctype html><meta charset="utf-8">
<meta name="viewport" content="width=device-width">
<style>body{font-family:sans-serif;max-width:24em;margin:auto;padding:1em}
.v{font-size:2.4em;font-weight:700}button{font-size:1.1em;margin:.2em;padding:.6em 1em}</style>
<h2>ESP32-S3 Dashboard</h2>
<p>อุณหภูมิ <span class="v" id="t">-</span> °C</p>
<p>ความชื้น <span class="v" id="h">-</span> %</p>
<p>ไฟ: <b id="l">-</b></p>
<button onclick="go(''red'')">แดง</button><button onclick="go(''yellow'')">เหลือง</button>
<button onclick="go(''green'')">เขียว</button><button onclick="go(''off'')">ปิด</button>
<script>
async function load(){const d=await (await fetch(''/api'')).json();
t.textContent=d.t??''-'';h.textContent=d.h??''-'';l.textContent=d.light}
async function go(c){await fetch(''/light?c=''+c);load()}
load();setInterval(load,5000)
</script>)HTML";

void setLight(int i) {
  for (int k = 0; k < 3; k++) digitalWrite(LIGHTS[k], k == i);
  current = i;
}

void handleApi() {
  JsonDocument doc;
  doc["t"] = dht.readTemperature();     // อ่านพลาด (NaN) จะกลายเป็น null ใน JSON
  doc["h"] = dht.readHumidity();
  doc["light"] = current < 0 ? "off" : NAMES[current];
  String out;
  serializeJson(doc, out);
  server.send(200, "application/json", out);
}

void handleLight() {
  String c = server.arg("c");
  int idx = -1;
  for (int k = 0; k < 3; k++) if (c == NAMES[k]) idx = k;
  setLight(idx);
  handleApi();
}

void setup() {
  Serial.begin(115200);
  for (int k = 0; k < 3; k++) pinMode(LIGHTS[k], OUTPUT);
  dht.begin();
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  while (WiFi.status() != WL_CONNECTED) delay(500);
  MDNS.begin("esp32s3");                 // เปิดด้วย http://esp32s3.local
  server.on("/", []() { server.send_P(200, "text/html; charset=utf-8", PAGE); });
  server.on("/api", handleApi);
  server.on("/light", handleLight);
  server.begin();
  Serial.printf("เปิด http://esp32s3.local หรือ http://%s\n", WiFi.localIP().toString().c_str());
}

void loop() {
  server.handleClient();                 // ตรวจคำขอที่เข้ามา — ต้องเรียกบ่อย ๆ
}
```

## ทดสอบ

1. มือถือต่อ Wi-Fi **วงเดียวกับบอร์ด** เปิด `http://esp32s3.local` (Android บางรุ่นไม่รองรับชื่อ `.local` — ใช้ IP ที่พิมพ์ใน Serial Monitor แทน)
2. เป่าลมใส่ DHT22 — ความชื้นบนหน้าเว็บเพิ่มขึ้นเองภายใน 5 วินาที
3. กดปุ่มสี ไฟบนโมดูลเปลี่ยนตาม

> `R"HTML( ... )HTML"` คือ raw string ของ C++ — เขียน HTML หลายบรรทัดได้โดยไม่ต้อง escape เครื่องหมายคำพูด',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Keyestudio DHT22/AM2302 (KS0430)", "slug": "keyestudio-ks0430"}]', '{"type": "value", "question": "โค้ดนี้ตั้งชื่อ mDNS ไว้ ต้องเปิดเบราว์เซอร์ที่ชื่อใด (ไม่ต้องใส่ http://)", "placeholder": "ชื่อ.local", "accept": ["esp32s3.local", "esp32s3.local/"]}', 20, 11, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 3), 3, 'mqtt', 'MQTT: ส่งข้อมูลและรับคำสั่งจากทุกที่', 'ใช้ PubSubClient publish ค่าเซนเซอร์ subscribe คำสั่ง พร้อมสถานะออนไลน์ด้วย Last Will',
'เว็บแดชบอร์ดใช้ได้แค่ในบ้าน — ถ้าจะดูจากที่ทำงานหรือสั่งงานผ่านเน็ตมือถือ ใช้ **MQTT**: ทุกอุปกรณ์เชื่อมต่อออกไปหาเซิร์ฟเวอร์กลาง (**broker**) แล้วส่ง/รับข้อความผ่าน **topic**

| คำ | ความหมาย |
|---|---|
| Publish | ส่งข้อความเข้า topic |
| Subscribe | ขอรับข้อความของ topic |
| Retain | broker จำข้อความล่าสุดไว้ให้คนที่เพิ่ง subscribe |
| Last Will | ข้อความที่ broker ประกาศแทนเมื่ออุปกรณ์หลุดโดยไม่บอกลา |

## ติดตั้งไลบรารี

Library Manager → **PubSubClient** by Nick O''Leary

## โค้ด

```cpp
#include <WiFi.h>
#include <PubSubClient.h>
#include <DHT.h>
#include "secrets.h"

WiFiClient net;
PubSubClient mqtt(net);
DHT dht(7, DHT22);
const int LIGHTS[3] = {4, 5, 6};
const char *NAMES[3] = {"red", "yellow", "green"};
String base;                             // bs4u/<รหัสชิป>
unsigned long last = 0;

void onMessage(char *topic, byte *payload, unsigned int len) {
  String cmd;
  for (unsigned int i = 0; i < len; i++) cmd += (char)payload[i];
  cmd.trim();
  cmd.toLowerCase();
  for (int k = 0; k < 3; k++) digitalWrite(LIGHTS[k], cmd == NAMES[k]);
  mqtt.publish((base + "/light").c_str(), cmd.c_str(), true);
}

void connectMqtt() {
  String id = "esp32s3-" + base.substring(5);
  String status = base + "/status";
  if (mqtt.connect(id.c_str(), status.c_str(), 0, true, "offline")) {   // Last Will
    mqtt.publish(status.c_str(), "online", true);
    mqtt.subscribe((base + "/cmd").c_str());
    Serial.println("MQTT พร้อม — topic " + base + "/#");
  } else {
    Serial.printf("MQTT ไม่สำเร็จ rc=%d ลองใหม่\n", mqtt.state());
    delay(3000);
  }
}

void setup() {
  Serial.begin(115200);
  for (int k = 0; k < 3; k++) pinMode(LIGHTS[k], OUTPUT);
  dht.begin();
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  while (WiFi.status() != WL_CONNECTED) delay(500);
  char chip[13];
  snprintf(chip, sizeof chip, "%012llx", (unsigned long long)ESP.getEfuseMac());
  base = String("bs4u/") + chip;
  mqtt.setServer("broker.hivemq.com", 1883);
  mqtt.setCallback(onMessage);
}

void loop() {
  if (!mqtt.connected()) connectMqtt();
  mqtt.loop();                           // รับข้อความและรักษาการเชื่อมต่อ — ต้องเรียกทุกรอบ
  if (millis() - last >= 10000) {
    last = millis();
    float t = dht.readTemperature(), h = dht.readHumidity();
    if (!isnan(t) && !isnan(h)) {
      char msg[48];
      snprintf(msg, sizeof msg, "{\"t\":%.1f,\"h\":%.1f}", t, h);
      mqtt.publish((base + "/air").c_str(), msg, true);
    }
  }
}
```

## ทดสอบ

1. เปิด https://www.hivemq.com/demos/websocket-client/ กด **Connect**
2. Subscribe `bs4u/<รหัสชิปของคุณ>/#` (ดูรหัสใน Serial Monitor) — เห็นค่า `air` ทุก 10 วินาที และ `status` = `online`
3. Publish ข้อความ `green` ไปที่ `bs4u/<รหัส>/cmd` — ไฟเขียวติด
4. ถอดสาย USB รอราว 20 วินาที — `status` เปลี่ยนเป็น `offline` เอง (Last Will)
5. ทำแดชบอร์ดบนมือถือด้วยแอปเช่น **IoT MQTT Panel** ชี้ไปที่ topic เดียวกัน

> `broker.hivemq.com` เป็น broker สาธารณะสำหรับเรียน — ใครรู้ชื่อ topic ก็อ่านและส่งได้ ห้ามส่งข้อมูลส่วนตัวและห้ามใช้สั่งเครื่องใช้ไฟฟ้าจริง งานจริงควรใช้ broker ส่วนตัวที่มีรหัสผ่านและ TLS',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Keyestudio DHT22/AM2302 (KS0430)", "slug": "keyestudio-ks0430"}]', '{"type": "choice", "question": "ใน loop() ต้องเรียกฟังก์ชันใดของ PubSubClient ทุกรอบ เพื่อรับข้อความและรักษาการเชื่อมต่อ", "options": ["mqtt.publish()", "mqtt.subscribe()", "mqtt.loop()", "mqtt.setServer()"], "answer": 2}', 20, 11, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 3), 4, 'ble-uart', 'Bluetooth LE: คุยกับมือถือโดยไม่ใช้ Wi-Fi', 'ส่งค่าอุณหภูมิแบบ notify และรับคำสั่งเปิดไฟผ่าน BLE UART',
'Bluetooth LE (Low Energy) เชื่อมบอร์ดกับมือถือ **โดยตรง** ไม่ต้องมีเราเตอร์ เหมาะกับงานในสวนหรือในรถที่ไม่มี Wi-Fi (ระยะราว 10–30 เมตร)

เราจะใช้ **Nordic UART Service (NUS)** ซึ่งเป็นรูปแบบมาตรฐานที่แอปมือถือหลายตัวรู้จัก — ทำงานเหมือนสาย Serial ไร้สาย

## โค้ด

```cpp
#include <BLEDevice.h>
#include <BLEServer.h>
#include <DHT.h>

#define NUS_SERVICE "6e400001-b5a3-f393-e0a9-e50e24dcca9e"
#define NUS_RX      "6e400002-b5a3-f393-e0a9-e50e24dcca9e"   // มือถือ → บอร์ด
#define NUS_TX      "6e400003-b5a3-f393-e0a9-e50e24dcca9e"   // บอร์ด → มือถือ

const int LIGHTS[3] = {4, 5, 6};
const char *NAMES[3] = {"red", "yellow", "green"};
DHT dht(7, DHT22);
BLECharacteristic *tx;
bool connected = false;
unsigned long last = 0;

class ServerCallbacks : public BLEServerCallbacks {
  void onConnect(BLEServer *s) override { connected = true; }
  void onDisconnect(BLEServer *s) override {
    connected = false;
    BLEDevice::startAdvertising();       // ให้มือถือเชื่อมต่อใหม่ได้
  }
};

class RxCallbacks : public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic *c) override {
    String cmd = c->getValue();
    cmd.trim();
    cmd.toLowerCase();
    for (int k = 0; k < 3; k++) digitalWrite(LIGHTS[k], cmd == NAMES[k]);
    Serial.println("คำสั่ง: " + cmd);
  }
};

void setup() {
  Serial.begin(115200);
  for (int k = 0; k < 3; k++) pinMode(LIGHTS[k], OUTPUT);
  dht.begin();

  BLEDevice::init("ESP32-S3 Garden");    // ชื่อที่มือถือจะเห็น
  BLEServer *server = BLEDevice::createServer();
  server->setCallbacks(new ServerCallbacks());
  BLEService *svc = server->createService(NUS_SERVICE);
  tx = svc->createCharacteristic(NUS_TX, BLECharacteristic::PROPERTY_NOTIFY);
  BLECharacteristic *rx = svc->createCharacteristic(NUS_RX, BLECharacteristic::PROPERTY_WRITE);
  rx->setCallbacks(new RxCallbacks());
  svc->start();
  BLEDevice::getAdvertising()->addServiceUUID(NUS_SERVICE);
  BLEDevice::startAdvertising();
  Serial.println("รอมือถือเชื่อมต่อ ...");
}

void loop() {
  if (connected && millis() - last >= 3000) {
    last = millis();
    float t = dht.readTemperature();
    if (!isnan(t)) {
      String msg = String(t, 1) + " C\n";
      tx->setValue(msg.c_str());
      tx->notify();                      // ส่งให้มือถือทันที
    }
  }
}
```

## ทดสอบด้วยมือถือ

1. ติดตั้งแอป **nRF Connect** (Android / iOS) หรือ **Serial Bluetooth Terminal** (Android)
2. สแกนหา `ESP32-S3 Garden` แล้วเชื่อมต่อ
3. ใน nRF Connect เปิด service **Nordic UART** กดไอคอนลูกศรลงหลายเส้นที่ TX (`6e400003…`) เพื่อเปิด notify — ค่าอุณหภูมิจะเข้ามาทุก 3 วินาที
4. ที่ RX (`6e400002…`) กดลูกศรขึ้น เลือกชนิด **Text** พิมพ์ `red` แล้วส่ง — ไฟแดงติด

## Wi-Fi หรือ Bluetooth LE

| | Wi-Fi | Bluetooth LE |
|---|---|---|
| ต้องมีเราเตอร์ | ใช่ | ไม่ต้อง |
| ระยะ | ทั้งบ้าน และทั่วโลกผ่านอินเทอร์เน็ต | ราว 10–30 เมตร |
| ใช้ไฟ | มากกว่า | น้อยกว่า |
| เหมาะกับ | ส่งข้อมูลขึ้นคลาวด์ | ตั้งค่าอุปกรณ์ ควบคุมระยะใกล้',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Keyestudio DHT22/AM2302 (KS0430)", "slug": "keyestudio-ks0430"}]', '{"type": "choice", "question": "ข้อใดคือข้อดีของ Bluetooth LE เมื่อเทียบกับ Wi-Fi ในงานนี้", "options": ["ส่งข้อมูลไปได้ทั่วโลก", "เชื่อมกับมือถือได้โดยตรงโดยไม่ต้องมีเราเตอร์", "ระยะไกลกว่า 1 กิโลเมตร", "ไม่ต้องใช้แอปใด ๆ"], "answer": 1}', 20, 12, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 3), 5, 'level-3-boss', 'ภารกิจบอส: สถานีอากาศออนไลน์ไม่มีสะดุด', 'DHT22 + BMP280 ส่งขึ้น MQTT ไฟ RGB บอกสถานะเครือข่าย และต่อใหม่เองโดยไม่ค้าง',
'อุปกรณ์จริงต้องอยู่รอดเมื่อเราเตอร์รีสตาร์ตหรือ broker ล่ม ภารกิจนี้เขียนแบบ **ไม่บล็อก (non-blocking)** — ห้ามมี `while` รอเครือข่ายค้างไว้ ไฟจราจรและเซนเซอร์ยังทำงานแม้ไม่มีเน็ต

- ไฟ RGB บนบอร์ด: **แดง** = ไม่มี Wi-Fi · **เหลือง** = มี Wi-Fi แต่ต่อ MQTT ไม่ได้ · **เขียว** = ออนไลน์
- ส่ง `{"t","h","p"}` เข้า `.../air` ทุก 30 วินาที (retain) · รับ `.../cmd` สั่งไฟจราจร · `.../status` ด้วย Last Will
- ลองต่อใหม่ทุก 5 วินาทีโดยไม่หยุดงานอื่น

## ต่อสาย

ไฟจราจร GPIO4–6 · DHT22 GPIO7 · BMP280 SDA GPIO8 / SCL GPIO9

## โค้ด

```cpp
#include <WiFi.h>
#include <PubSubClient.h>
#include <ArduinoJson.h>
#include <DHT.h>
#include <Wire.h>
#include <Adafruit_BMP280.h>
#include "secrets.h"

const int RGB_PIN = 38;
const int LIGHTS[3] = {4, 5, 6};
const char *NAMES[3] = {"red", "yellow", "green"};
WiFiClient net;
PubSubClient mqtt(net);
DHT dht(7, DHT22);
Adafruit_BMP280 bmp;
bool hasBmp = false;
String base;
unsigned long lastTry = 0, lastSend = 0;

void onMessage(char *topic, byte *payload, unsigned int len) {
  String cmd;
  for (unsigned int i = 0; i < len; i++) cmd += (char)payload[i];
  cmd.trim();
  cmd.toLowerCase();
  for (int k = 0; k < 3; k++) digitalWrite(LIGHTS[k], cmd == NAMES[k]);
  mqtt.publish((base + "/light").c_str(), cmd.c_str(), true);
}

void tryConnect() {                      // เรียกได้บ่อย — ทำงานจริงทุก 5 วินาที
  if (millis() - lastTry < 5000) return;
  lastTry = millis();
  if (WiFi.status() != WL_CONNECTED) {
    WiFi.reconnect();
    return;
  }
  String status = base + "/status";
  if (mqtt.connect(("esp32s3-" + base.substring(5)).c_str(), status.c_str(), 0, true, "offline")) {
    mqtt.publish(status.c_str(), "online", true);
    mqtt.subscribe((base + "/cmd").c_str());
  }
}

void sendReading() {
  JsonDocument doc;
  doc["t"] = dht.readTemperature();
  doc["h"] = dht.readHumidity();
  if (hasBmp) doc["p"] = round(bmp.readPressure() / 10.0) / 10.0;   // hPa ทศนิยม 1 ตำแหน่ง
  char buf[96];
  serializeJson(doc, buf);
  mqtt.publish((base + "/air").c_str(), buf, true);
}

void setup() {
  Serial.begin(115200);
  for (int k = 0; k < 3; k++) pinMode(LIGHTS[k], OUTPUT);
  dht.begin();
  Wire.begin(8, 9);
  hasBmp = bmp.begin(0x76) || bmp.begin(0x77);
  char chip[13];
  snprintf(chip, sizeof chip, "%012llx", (unsigned long long)ESP.getEfuseMac());
  base = String("bs4u/") + chip;
  Serial.println("topic: " + base + "/#");
  WiFi.mode(WIFI_STA);
  WiFi.setAutoReconnect(true);
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  mqtt.setServer("broker.hivemq.com", 1883);
  mqtt.setCallback(onMessage);
}

void loop() {
  bool wifiOk = WiFi.status() == WL_CONNECTED;
  bool mqttOk = wifiOk && mqtt.connected();
  if (!mqttOk) tryConnect();
  else mqtt.loop();

  if (!wifiOk) rgbLedWrite(RGB_PIN, 30, 0, 0);
  else if (!mqttOk) rgbLedWrite(RGB_PIN, 30, 20, 0);
  else rgbLedWrite(RGB_PIN, 0, 30, 0);

  if (mqttOk && millis() - lastSend >= 30000) {
    lastSend = millis();
    sendReading();
  }
  delay(10);
}
```

## ทดสอบให้ผ่าน

1. เปิดเครื่อง — ไฟ RGB แดง → เหลือง → เขียว ภายในไม่กี่วินาที
2. แดชบอร์ด MQTT บนมือถือแสดงค่าอากาศและสถานะ online · ส่ง `yellow` แล้วไฟจราจรเปลี่ยน
3. ปิดเราเตอร์ — ไฟ RGB เป็นแดง แต่ยังสั่งงานอื่นได้ · เปิดเราเตอร์ — กลับเป็นเขียวเองโดยไม่ต้องกดรีเซ็ต',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Keyestudio DHT22/AM2302 (KS0430)", "slug": "keyestudio-ks0430"}, {"name": "Keyestudio BMP280 (KS0405)", "slug": "keyestudio-ks0405"}]', '{"type": "choice", "question": "ถ้าไฟ RGB บนบอร์ดเป็นสีเหลือง หมายความว่าอะไร", "options": ["ไม่มี Wi-Fi", "มี Wi-Fi แต่ยังต่อ MQTT broker ไม่ได้", "ออนไลน์ครบ", "เซนเซอร์อ่านค่าไม่ได้"], "answer": 1}', 30, 23, 35, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 4), 1, 'deep-sleep', 'Deep Sleep: ใช้แบตเตอรี่ได้นานขึ้น', 'ตื่นมาวัดและส่งข้อมูล แล้วหลับลึก — จำค่าข้ามรอบด้วย RTC memory',
'เปิด Wi-Fi ค้างไว้ ESP32-S3 กินไฟราว 80–120 mA พาวเวอร์แบงก์อยู่ได้ไม่กี่วัน อุปกรณ์ในสวนจึงทำงานเป็นรอบ: **ตื่น → วัด → ส่ง → หลับลึก**

ในโหมด **deep sleep** ชิปปิดเกือบทุกส่วน เหลือแค่นาฬิกาปลุกและหน่วยความจำ RTC ขนาดเล็ก เมื่อตื่นโปรแกรมจะ **เริ่มที่ `setup()` ใหม่** เหมือนกดรีเซ็ต

## โค้ด

```cpp
#include <WiFi.h>
#include <PubSubClient.h>
#include <DHT.h>
#include "secrets.h"

RTC_DATA_ATTR uint32_t bootCount = 0;          // อยู่ใน RTC memory — ไม่หายตอนหลับลึก
const uint64_t SLEEP_US = 5ULL * 60 * 1000000; // หลับ 5 นาที (หน่วยไมโครวินาที)

void setup() {
  Serial.begin(115200);
  bootCount++;
  DHT dht(7, DHT22);
  dht.begin();
  delay(2000);
  float t = dht.readTemperature();

  WiFi.begin(WIFI_SSID, WIFI_PASS);
  for (int i = 0; i < 20 && WiFi.status() != WL_CONNECTED; i++) delay(500);   // รอไม่เกิน 10 วินาที
  if (WiFi.status() == WL_CONNECTED) {
    WiFiClient net;
    PubSubClient mqtt(net);
    mqtt.setServer("broker.hivemq.com", 1883);
    char chip[13];
    snprintf(chip, sizeof chip, "%012llx", (unsigned long long)ESP.getEfuseMac());
    if (mqtt.connect(chip)) {
      char msg[64];
      snprintf(msg, sizeof msg, "{\"boot\":%lu,\"t\":%.1f}", (unsigned long)bootCount, t);
      mqtt.publish((String("bs4u/") + chip + "/sleepy").c_str(), msg, true);
      mqtt.disconnect();
    }
  }
  Serial.printf("รอบที่ %lu — หลับ 5 นาที\n", (unsigned long)bootCount);
  WiFi.disconnect(true);
  esp_sleep_enable_timer_wakeup(SLEEP_US);
  esp_deep_sleep_start();                      // ไม่กลับมาบรรทัดถัดไป — ตื่นแล้วเริ่ม setup() ใหม่
}

void loop() {}
```

> ขณะหลับ Serial Monitor จะหลุด และอัปโหลดโปรแกรมใหม่ไม่ได้ — ใช้วิธีกด **BOOT ค้าง + RST** จากด่าน 1 เพื่อเข้าโหมดรับโปรแกรม · ดูผลผ่าน HiveMQ Client ที่ topic `bs4u/<รหัส>/sleepy` แทน (ค่า `boot` เพิ่มทีละ 1 ทุก 5 นาที)

## คำนวณกระแสเฉลี่ย

**กระแสเฉลี่ย** = (กระแสตอนตื่น × เวลาตื่น + กระแสตอนหลับ × เวลาหลับ) ÷ เวลาทั้งรอบ

ตัวอย่าง: ตื่น 10 วินาทีที่ 100 mA แล้วหลับ 290 วินาทีที่ 1 mA → (1,000 + 290) ÷ 300 ≈ **4.3 mA** · พาวเวอร์แบงก์ 5,000 mAh (ใช้ได้จริงราว 70%) อยู่ได้ราว 3,500 ÷ 4.3 ≈ 810 ชั่วโมง ≈ **34 วัน** เทียบกับเปิดค้างที่ 100 mA ได้แค่ 35 ชั่วโมง

## ทำไมตอนหลับยังกิน 1 mA

ตัวชิป ESP32-S3 ขณะหลับลึกใช้ไฟระดับ **ไมโครแอมป์** แต่บอร์ดพัฒนามีชิป USB, วงจรแปลงไฟ และไฟแสดงสถานะที่ยังกินไฟอยู่ — งานแบตเตอรี่จริงจึงมักออกแบบแผงวงจรเฉพาะ หรือตัดไฟส่วนที่ไม่ใช้ออก',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio DHT22/AM2302 (KS0430)", "slug": "keyestudio-ks0430"}]', '{"type": "range", "question": "ตื่น 8 วินาทีที่ 100 mA แล้วหลับ 292 วินาทีที่ 1 mA (รอบละ 5 นาที) กระแสเฉลี่ยกี่ mA", "placeholder": "ทศนิยม 1 ตำแหน่ง", "unit": "mA", "min": 3.5, "max": 3.8}', 20, 27, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 4), 2, 'ota-update', 'อัปเดตโปรแกรมผ่าน Wi-Fi (OTA)', 'อัปโหลดโค้ดใหม่จาก Arduino IDE โดยไม่ต้องถอดบอร์ดจากที่ติดตั้ง',
'เมื่อติดตั้งอุปกรณ์ไว้ในสวนหรือบนเพดานแล้ว การถอดมาเสียบสาย USB ทุกครั้งที่แก้โค้ดไม่สะดวก **OTA (Over-The-Air)** ให้อัปโหลดโปรแกรมผ่าน Wi-Fi ได้เลย

Partition Scheme ที่ตั้งไว้ในด่าน 1 (3MB APP) มีพื้นที่โปรแกรม **สองช่อง** — โปรแกรมใหม่ถูกเขียนลงช่องที่ว่าง ตรวจครบแล้วจึงสลับไปใช้ ถ้าไฟดับระหว่างอัปเดต บอร์ดยังบูตโปรแกรมเดิมได้

## โค้ด

```cpp
#include <WiFi.h>
#include <ArduinoOTA.h>
#include "secrets.h"

const int RGB_PIN = 38;

void setup() {
  Serial.begin(115200);
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  while (WiFi.status() != WL_CONNECTED) delay(500);

  ArduinoOTA.setHostname("esp32s3-garden");    // ชื่อพอร์ตที่จะเห็นใน Arduino IDE
  ArduinoOTA.setPassword("garden1234");        // เปลี่ยนเป็นรหัสของคุณ — กันคนอื่นอัปโหลดทับ
  ArduinoOTA.onStart([]() { Serial.println("เริ่มอัปเดต"); });
  ArduinoOTA.onProgress([](unsigned int done, unsigned int total) {
    rgbLedWrite(RGB_PIN, 0, 0, done * 40 / total);   // ไฟน้ำเงินสว่างขึ้นตามความคืบหน้า
  });
  ArduinoOTA.onEnd([]() { Serial.println("อัปเดตเสร็จ กำลังรีสตาร์ต"); });
  ArduinoOTA.onError([](ota_error_t e) { Serial.printf("OTA ผิดพลาด %u\n", e); });
  ArduinoOTA.begin();
  Serial.printf("พร้อมรับ OTA ที่ %s\n", WiFi.localIP().toString().c_str());
}

void loop() {
  ArduinoOTA.handle();                         // ต้องมีในทุกเวอร์ชันที่อัปโหลด
  // ... งานอื่นของคุณ (ห้ามมี delay ยาว ๆ)
}
```

## ขั้นตอน

1. อัปโหลดโค้ดนี้ผ่านสาย USB ครั้งแรก
2. ถอดสาย USB แล้วจ่ายไฟด้วยอะแดปเตอร์หรือพาวเวอร์แบงก์แทน
3. ใน Arduino IDE เมนู **Tools → Port** จะมีพอร์ตเครือข่ายชื่อ `esp32s3-garden at 192.168.x.x` — เลือกพอร์ตนี้
4. แก้โค้ดเล็กน้อย (เช่น ข้อความใน `onEnd`) แล้วกด Upload — ใส่รหัส `garden1234` เมื่อถูกถาม ไฟน้ำเงินค่อย ๆ สว่างขึ้นระหว่างอัปโหลด

## ข้อควรระวัง

- คอมพิวเตอร์และบอร์ดต้องอยู่ใน Wi-Fi วงเดียวกัน · ไฟร์วอลล์ของคอมพิวเตอร์อาจบล็อก ให้อนุญาต Arduino IDE
- **ทุกเวอร์ชันที่อัปโหลดต้องมีโค้ด OTA** ไม่อย่างนั้นครั้งถัดไปต้องกลับไปใช้สาย USB
- โปรแกรมที่ใช้ deep sleep จะไม่ตอบ OTA ขณะหลับ — ออกแบบให้มีช่วงตื่นรอ OTA หรือสั่งผ่าน MQTT ให้ตื่นค้าง',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}]', '{"type": "choice", "question": "ถ้าอัปโหลดเวอร์ชันใหม่ที่ลืมใส่ ArduinoOTA.handle() ใน loop() จะเกิดอะไรขึ้น", "options": ["บอร์ดเสียถาวร", "อัปเดตผ่าน Wi-Fi ครั้งถัดไปไม่ได้ ต้องกลับไปใช้สาย USB", "Wi-Fi ใช้ไม่ได้", "ไม่มีผลอะไร"], "answer": 1}', 20, 27, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 4), 3, 'anomaly-detection', 'AI บนบอร์ด: ตรวจจับค่าผิดปกติ', 'ให้บอร์ดเรียนรู้ค่าปกติเองด้วยค่าเฉลี่ยเคลื่อนที่ แล้วเตือนเมื่อ z-score สูงเกิน',
'ไม่ใช่ AI ทุกแบบต้องใช้โมเดลใหญ่ — งาน IoT จำนวนมากต้องการแค่ **"ค่านี้ผิดปกติไหม"** เช่น ห้องเย็นอุณหภูมิพุ่ง หรือดินแห้งเร็วผิดปกติจากท่อรั่ว แทนที่จะตั้งเกณฑ์ตายตัว เราให้บอร์ด **เรียนรู้ค่าปกติเอง** จากข้อมูลที่เห็นตลอดเวลา

## แนวคิด

1. เก็บ **ค่าเฉลี่ย (mean)** และ **ความแปรปรวน (variance)** แบบเคลื่อนที่ — ค่าใหม่มีน้ำหนัก α (เช่น 0.05) ค่าเก่าค่อย ๆ จางไป จึงปรับตามสภาพแวดล้อมที่เปลี่ยนช้า ๆ ได้ (กลางวัน-กลางคืน)
2. ทุกค่าที่อ่านได้ คำนวณ **z-score** = (ค่าใหม่ − ค่าเฉลี่ย) ÷ ส่วนเบี่ยงเบนมาตรฐาน — บอกว่าค่าใหม่ห่างจากปกติกี่เท่าของความแกว่งปกติ
3. ถ้า |z| > 3 ถือว่า **ผิดปกติ** (ข้อมูลปกติแทบไม่ห่างเกิน 3 เท่า)

## โค้ด

```cpp
#include <DHT.h>

const int RGB_PIN = 38;
DHT dht(7, DHT22);

struct AnomalyDetector {
  float alpha, mean = 0, var = 0, minStd;
  int n = 0;
  AnomalyDetector(float a, float floorStd) : alpha(a), minStd(floorStd) {}

  float zscore(float x) {                // ห่างจากค่าปกติกี่เท่าของส่วนเบี่ยงเบน
    float sd = max(sqrtf(var), minStd);
    return n < 2 ? 0 : (x - mean) / sd;
  }
  void learn(float x) {                  // ปรับค่าปกติด้วยค่าใหม่
    if (n++ == 0) { mean = x; return; }
    float d = x - mean;
    mean += alpha * d;
    var = (1 - alpha) * (var + alpha * d * d);
  }
  bool ready() { return n >= 30; }       // เรียนรู้ 30 ค่าแรกก่อนเริ่มตัดสิน
};

AnomalyDetector temp(0.05, 0.2);         // α = 0.05, ส่วนเบี่ยงเบนต่ำสุด 0.2 °C

void setup() {
  Serial.begin(115200);
  dht.begin();
}

void loop() {
  delay(2000);
  float t = dht.readTemperature();
  if (isnan(t)) return;
  float z = temp.zscore(t);
  bool anomaly = temp.ready() && fabsf(z) > 3;
  if (!anomaly) temp.learn(t);           // ไม่เอาค่าผิดปกติมาสอนว่า "ปกติ"
  rgbLedWrite(RGB_PIN, anomaly ? 40 : 0, anomaly ? 0 : 10, 0);
  Serial.printf("t=%.1f  ค่าปกติ=%.2f ± %.2f  z=%+.1f %s\n", t, temp.mean,
                sqrtf(temp.var), z, anomaly ? "<< ผิดปกติ!" : "");
}
```

## ทดสอบ

1. วางบอร์ดนิ่ง ๆ 1–2 นาที ให้เรียนรู้ (ไฟเขียวอ่อน ค่า z อยู่ระหว่าง −1 ถึง +1)
2. กำเซนเซอร์ไว้ในมือ หรือเป่าลมร้อนจากไดร์เป่าผม (ระยะห่างพอสมควร) — ไฟเปลี่ยนเป็นแดง พร้อมข้อความ "ผิดปกติ!"
3. ปล่อยไว้ อุณหภูมิกลับสู่ปกติ — ไฟกลับเป็นเขียว

## ทำไมต้องมี minStd

DHT22 วัดละเอียด 0.1 °C ถ้าห้องนิ่งมาก ความแปรปรวนเกือบเป็นศูนย์ ค่าที่ขยับแค่ 0.1 ก็จะได้ z สูงลิ่ว การกำหนดส่วนเบี่ยงเบนต่ำสุดกันการเตือนพร่ำเพรื่อ — การเลือกค่านี้คือการใส่ **ความรู้ของมนุษย์** ประกอบกับสิ่งที่เครื่องเรียนรู้',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio DHT22/AM2302 (KS0430)", "slug": "keyestudio-ks0430"}]', '{"type": "value", "question": "ค่าปกติเฉลี่ย 30.0 °C ส่วนเบี่ยงเบน 0.5 °C แล้วอ่านได้ 32.0 °C ค่า z-score คือเท่าใด (ตอบเป็นตัวเลข)", "placeholder": "ตัวเลข", "accept": ["4", "4.0", "+4"]}', 20, 27, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  (3, (SELECT id FROM lms_levels WHERE course_id = 3 AND order_index = 4), 4, 'smart-garden-boss', 'ภารกิจบอส: สวนอัจฉริยะ AIoT', 'ดิน-อากาศขึ้น MQTT เตือนค่าผิดปกติด้วย AI บนบอร์ด สั่งรดน้ำจากมือถือ และอัปเดตผ่าน OTA',
'ภารกิจสุดท้าย — รวมทุกด่านเป็นอุปกรณ์ AIoT ที่ติดตั้งในสวนได้จริง

- ส่ง `{"soil","t","h","z"}` เข้า `.../garden` ทุก 60 วินาที (retain)
- **AI บนบอร์ด** เรียนรู้ความชื้นดินปกติ — ถ้าดินแห้งลงเร็วผิดปกติ (z < −3) ส่งเตือนที่ `.../alert`
- ไฟจราจรบอกความชื้นดิน · ไฟ RGB บอกสถานะเครือข่าย (แดง / เหลือง / เขียว)
- ส่ง `water` เข้า `.../cmd` → ปั๊มจำลอง (มอเตอร์สั่น) ทำงาน 5 วินาทีแล้ว **หยุดเองเสมอ** แม้เน็ตหลุด
- `.../status` ด้วย Last Will · อัปเดตโปรแกรมผ่าน OTA ได้

## ต่อสาย

ไฟจราจร GPIO4–6 · DHT22 GPIO7 · เซนเซอร์ดิน GPIO1 · มอเตอร์สั่น (KS6044) S → **GPIO16**, V → 3V3, G → GND

> งานจริงเปลี่ยนมอเตอร์สั่นเป็นโมดูลรีเลย์หรือ MOSFET ขับปั๊มน้ำ ห้ามต่อปั๊มเข้าขา GPIO ตรง ๆ

## โค้ด (แท็บ secrets.h เหมือนเดิม)

```cpp
#include <WiFi.h>
#include <PubSubClient.h>
#include <ArduinoJson.h>
#include <ArduinoOTA.h>
#include <DHT.h>
#include "secrets.h"

const int RED = 4, YELLOW = 5, GREEN = 6, SOIL = 1, PUMP = 16, RGB_PIN = 38;
const int DRY = 700, WET = 2600;                 // ค่าคาลิเบรตของคุณ
WiFiClient net;
PubSubClient mqtt(net);
DHT dht(7, DHT22);
String base;
unsigned long lastTry = 0, lastSend = 0, pumpUntil = 0;

struct AnomalyDetector {
  float alpha, mean = 0, var = 0, minStd;
  int n = 0;
  AnomalyDetector(float a, float floorStd) : alpha(a), minStd(floorStd) {}
  float zscore(float x) { return n < 2 ? 0 : (x - mean) / max(sqrtf(var), minStd); }
  void learn(float x) {
    if (n++ == 0) { mean = x; return; }
    float d = x - mean;
    mean += alpha * d;
    var = (1 - alpha) * (var + alpha * d * d);
  }
  bool ready() { return n >= 30; }
};
AnomalyDetector soilAI(0.05, 2.0);               // ส่วนเบี่ยงเบนต่ำสุด 2%

int soilPct() { return constrain(map(analogRead(SOIL), DRY, WET, 0, 100), 0, 100); }

void onMessage(char *topic, byte *payload, unsigned int len) {
  String cmd;
  for (unsigned int i = 0; i < len; i++) cmd += (char)payload[i];
  cmd.trim();
  if (cmd.equalsIgnoreCase("water")) {
    digitalWrite(PUMP, HIGH);
    pumpUntil = millis() + 5000;
    mqtt.publish((base + "/pump").c_str(), "on");
  }
}

void tryConnect() {
  if (millis() - lastTry < 5000) return;
  lastTry = millis();
  if (WiFi.status() != WL_CONNECTED) { WiFi.reconnect(); return; }
  String status = base + "/status";
  if (mqtt.connect(("esp32s3-" + base.substring(5)).c_str(), status.c_str(), 0, true, "offline")) {
    mqtt.publish(status.c_str(), "online", true);
    mqtt.subscribe((base + "/cmd").c_str());
  }
}

void report(int soil) {
  float z = soilAI.zscore(soil);
  bool anomaly = soilAI.ready() && z < -3;      // ดินแห้งลงเร็วผิดปกติ
  if (!anomaly) soilAI.learn(soil);
  JsonDocument doc;
  doc["soil"] = soil;
  doc["t"] = dht.readTemperature();
  doc["h"] = dht.readHumidity();
  doc["z"] = round(z * 10) / 10.0;
  char buf[128];
  serializeJson(doc, buf);
  mqtt.publish((base + "/garden").c_str(), buf, true);
  if (anomaly) mqtt.publish((base + "/alert").c_str(), "ความชื้นดินลดลงผิดปกติ — ตรวจท่อน้ำหรือรดน้ำ");
}

void setup() {
  Serial.begin(115200);
  pinMode(RED, OUTPUT);
  pinMode(YELLOW, OUTPUT);
  pinMode(GREEN, OUTPUT);
  pinMode(PUMP, OUTPUT);
  digitalWrite(PUMP, LOW);
  dht.begin();
  char chip[13];
  snprintf(chip, sizeof chip, "%012llx", (unsigned long long)ESP.getEfuseMac());
  base = String("bs4u/") + chip;
  Serial.println("topic: " + base + "/#");
  WiFi.mode(WIFI_STA);
  WiFi.setAutoReconnect(true);
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  mqtt.setServer("broker.hivemq.com", 1883);
  mqtt.setCallback(onMessage);
  ArduinoOTA.setHostname("esp32s3-garden");
  ArduinoOTA.setPassword("garden1234");
  ArduinoOTA.begin();
}

void loop() {
  ArduinoOTA.handle();
  if (digitalRead(PUMP) && (long)(millis() - pumpUntil) >= 0) {
    digitalWrite(PUMP, LOW);                     // ปิดปั๊มเองเสมอ แม้ไม่มีเน็ต
    if (mqtt.connected()) mqtt.publish((base + "/pump").c_str(), "off");
  }

  int soil = soilPct();
  digitalWrite(RED, soil < 30);
  digitalWrite(YELLOW, soil >= 30 && soil < 50);
  digitalWrite(GREEN, soil >= 50);

  bool wifiOk = WiFi.status() == WL_CONNECTED;
  bool mqttOk = wifiOk && mqtt.connected();
  if (!mqttOk) tryConnect();
  else mqtt.loop();
  rgbLedWrite(RGB_PIN, mqttOk ? 0 : 30, wifiOk ? 30 : 0, 0);   // แดง / เหลือง / เขียว

  if (mqttOk && millis() - lastSend >= 60000) {
    lastSend = millis();
    report(soil);
  }
  delay(10);
}
```

## ทดสอบให้ผ่าน

1. แดชบอร์ดมือถือแสดงความชื้นดิน อุณหภูมิ และสถานะ online · ไฟ RGB เขียว
2. ส่ง `water` จากมือถือ — มอเตอร์สั่น 5 วินาทีแล้วหยุดเอง และ `.../pump` แสดง `on` → `off`
3. ปล่อยให้เรียนรู้ราว 30 นาที แล้วดึงเซนเซอร์ขึ้นจากดิน — รอบถัดไปจะได้ข้อความใน `.../alert`
4. ถอดสาย USB ใช้พาวเวอร์แบงก์ แล้วอัปโหลดเวอร์ชันใหม่ผ่าน OTA

ผ่านภารกิจนี้แล้วคุณพิชิตแล็บ ESP32-S3 🎉 รับโบนัสพิชิตแล็บ — ถ่ายรูปสวนพร้อมแดชบอร์ดบนมือถือ แล้วโพสต์ในหน้าผลงานได้เลย',
   '[{"name": "Keyestudio ESP32-S3-N16R8 AI Smartie (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Keyestudio DHT22/AM2302 (KS0430)", "slug": "keyestudio-ks0430"}, {"name": "Keyestudio Soil Humidity Sensor (KS0049)", "slug": "keyestudio-ks0049"}, {"name": "Keyestudio Vibration Motor Module (KS6044)", "slug": "keyestudio-ks6044"}]', '{"type": "choice", "question": "ทำไมโค้ดบอสไม่นำค่าความชื้นดินที่ถูกตัดสินว่า ''ผิดปกติ'' ไปเรียนรู้ (learn) ต่อ", "options": ["เพื่อประหยัดหน่วยความจำ", "กันไม่ให้ค่าผิดปกติกลายเป็นค่าปกติใหม่ จนตรวจจับไม่ได้", "เพราะ MQTT ส่งไม่ทัน", "เพราะ DHT22 อ่านค่าไม่ได้"], "answer": 1}', 40, 55, 45, 'published');
