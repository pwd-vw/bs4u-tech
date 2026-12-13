-- LMS — แล็บใหม่ ESP32-S3 CAM (Keyestudio MB0184, OV3660, N16R8) slug esp32-s3-cam ด่าน 1-4 · 19 ภารกิจ · เหรียญ 17/34/68/136 + โบนัส 45 = 300 · XP 420
-- Arduino (esp32 core 3.x) · ทุก sketch คอมไพล์ผ่านกับ esp32:esp32:esp32s3 (FlashSize=16M, PSRAM=opi, app3M_fat9M_16MB)
-- ขากล้องเหมือน ESP32-S3-EYE · microSD SDMMC 1 บิต CLK39/CMD38/D0 40 · ไฟจราจร 21/47/14 · สวิตช์ 42 · ปุ่ม BOOT GPIO0
-- สร้างจาก scratchpad gen_0022.py · apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0022_lms_esp32s3_cam_course.sql

INSERT INTO lms_courses (slug, title, board, summary, products_json, completion_coins, completion_xp, sort_order, status, kind, experiment_coin_rate) VALUES
  ('esp32-s3-cam', 'ESP32-S3 CAM — กล้อง AI Vision ผ่าน Wi-Fi', 'Keyestudio ESP32-S3 CAM N16R8 (MB0184)',
   'ถ่ายภาพด้วยกล้อง OV3660 บันทึกลง microSD ตรวจจับการเคลื่อนไหว ส่งภาพเข้า Telegram แจ้งเหตุผ่าน MQTT จนถึงฝึกโมเดล AI จำแนกวัตถุบนบอร์ด',
   '[{"sku": "SBC-ESP-KYS-MB0184", "name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}]', 45, 200, 3, 'published', 'product', 0.2);

INSERT INTO lms_levels (course_id, order_index, title, summary, is_free) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), 1, 'ด่าน 1 — เปิดตากล้อง', 'รู้จักบอร์ดและกล้อง OV3660 ตั้งค่า Arduino IDE เปิดเว็บกล้องสำเร็จรูป ถ่ายภาพเอง และบันทึกลง microSD', 1),
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), 2, 'ด่าน 2 — กล้องอัจฉริยะบนบอร์ด', 'ปรับค่ากล้อง ทำเว็บถ่ายภาพ ตรวจจับการเคลื่อนไหวบนบอร์ด ถ่าย time-lapse และสร้างกล้องเฝ้าบ้าน', 0),
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), 3, 'ด่าน 3 — ส่งภาพถึงมือถือ', 'สตรีมวิดีโอ ส่งภาพเข้า Telegram แจ้งเหตุผ่าน MQTT ป้องกันกล้องด้วยรหัสผ่าน และสร้างกล้องกริ่งประตู', 0),
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), 4, 'ด่าน 4 — AI Vision: โปรเจกต์จริง', 'ติดตามวัตถุด้วยสี เก็บชุดข้อมูลภาพ ฝึกโมเดล AI บน Edge Impulse และสร้างกล้องคัดแยกอัจฉริยะ', 0);

INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 1), 1, 'meet-s3-cam', 'รู้จัก ESP32-S3 CAM (MB0184)', 'สเปก กล้อง OV3660 ช่อง microSD และขาที่ยังว่างให้ใช้',
'Keyestudio MB0184 คือบอร์ด ESP32-S3 ที่มาพร้อม **กล้อง OV3660** และ **ช่อง microSD** ในตัว — ใช้ทำกล้องวงจรปิด กล้องแจ้งเตือน หรืองาน AI Vision ที่ประมวลผลภาพบนบอร์ดเอง

## สเปกที่ควรรู้

| รายการ | ค่า |
|---|---|
| โมดูล | ESP32-S3-WROOM-1-**N16R8** — Xtensa LX7 2 คอร์ 240 MHz |
| หน่วยความจำ | Flash **16 MB** · PSRAM **8 MB** (เก็บภาพหลายเฟรมได้สบาย) |
| กล้อง | **OV3660** ความละเอียดสูงสุด 3 ล้านพิกเซล (2048 × 1536) ส่งภาพเป็น JPEG ได้เอง |
| ที่เก็บข้อมูล | ช่อง microSD (FAT32) |
| ไร้สาย | Wi-Fi 2.4 GHz และ Bluetooth LE 5 |
| USB-C | 2 ช่อง — **UART** (ผ่านชิป CH340 ใช้อัปโหลดและดู Serial) และ **USB OTG** |
| ไฟเลี้ยง | 3.3–5 V ใช้กระแสเฉลี่ยราว 120 mA (สูงขึ้นขณะใช้ Wi-Fi + กล้อง) |

## ขาที่ถูกใช้แล้ว

| ขา | ใช้กับ |
|---|---|
| GPIO4–13, 15–18 | กล้อง (ข้อมูลภาพ นาฬิกา และบัสตั้งค่า) |
| GPIO38, 39, 40 | ช่อง microSD (CMD, CLK, DATA) |
| GPIO35, 36, 37 | PSRAM แบบ Octal ภายในโมดูล |
| GPIO19, 20 | สาย USB ของชิป |
| GPIO43, 44 | Serial (TX/RX) ผ่าน CH340 |
| GPIO0 | ปุ่ม BOOT (อ่านเป็นปุ่มกดได้หลังบูตเสร็จ) |

กล้องและ microSD ใช้ขาไปเกือบหมด แล็บนี้จึงต่ออุปกรณ์ภายนอกที่ **GPIO14, 21, 42, 47** ซึ่งยังว่าง

## กล้องดิจิทัลทำงานอย่างไร

เซนเซอร์ภาพเป็นตารางจุดรับแสงนับล้านจุด ชิปกล้องอ่านค่าทุกจุดแล้วส่งเป็นภาพทีละเฟรมผ่านสายข้อมูล 8 เส้น (Y2–Y9) — OV3660 บีบอัดเป็น **JPEG** ให้ในตัว ESP32-S3 จึงรับภาพขนาดเล็กไปส่งต่อหรือบันทึกได้ทันที

> ห้ามต่อมอเตอร์หรืออุปกรณ์กินไฟสูงเข้าขา GPIO โดยตรง · ระวังอย่าดึงสายแพกล้อง — ขั้วต่อเปราะ',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}]', '{"type": "choice", "question": "กล้องบนบอร์ด MB0184 ใช้เซนเซอร์ภาพรุ่นใด", "options": ["OV2640", "OV3660", "OV5640", "IMX219"], "answer": 1}', 10, 3, 5, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 1), 2, 'arduino-setup-cam', 'ตั้งค่า Arduino IDE และทดสอบบอร์ด', 'ติดตั้งบอร์ด ESP32 ตั้ง PSRAM/Flash ให้ตรงรุ่น N16R8 และอ่านขนาดหน่วยความจำ',
'## 1. ติดตั้ง

1. ติดตั้ง **Arduino IDE 2** จาก https://www.arduino.cc/en/software
2. **Boards Manager** → ค้นหา `esp32` → ติดตั้ง **esp32 by Espressif Systems** (เวอร์ชัน 3.x)
3. เสียบสาย USB-C ที่ช่อง **UART** (ชิป CH340) — ถ้า Windows ไม่เห็นพอร์ต ติดตั้งไดรเวอร์จาก https://www.wch.cn/downloads/CH341SER_ZIP.html หรือลองเปลี่ยนสาย (สายชาร์จอย่างเดียวส่งข้อมูลไม่ได้)

## 2. ตั้งค่าเมนู Tools

| เมนู | ค่า |
|---|---|
| Board | **ESP32S3 Dev Module** |
| Flash Size | **16MB (128Mb)** |
| PSRAM | **OPI PSRAM** — สำคัญมาก กล้องเก็บภาพใน PSRAM |
| Partition Scheme | **16M Flash (3MB APP/9.9MB FATFS)** |
| USB CDC On Boot | **Disabled** (เพราะใช้ช่อง UART) |

## 3. โปรแกรมทดสอบ

```cpp
void setup() {
  Serial.begin(115200);
  delay(1000);
  Serial.printf("ชิป %s, %d คอร์, %lu MHz\n", ESP.getChipModel(), ESP.getChipCores(), (unsigned long)ESP.getCpuFreqMHz());
  Serial.printf("Flash %lu MB\n", (unsigned long)(ESP.getFlashChipSize() / 1048576));
  Serial.printf("PSRAM %lu bytes (ว่าง %lu)\n", (unsigned long)ESP.getPsramSize(), (unsigned long)ESP.getFreePsram());
}

void loop() {
  rgbLedWrite(48, 0, 0, 30);   // ไฟ RGB บนบอร์ด — สีน้ำเงิน
  delay(500);
  rgbLedWrite(48, 0, 0, 0);
  delay(500);
}
```

กด Upload แล้วเปิด Serial Monitor ที่ **115200** baud (กดปุ่ม RST หนึ่งครั้งถ้ายังไม่เห็นข้อความ)

- ถ้า PSRAM ขึ้น **0 bytes** — กลับไปตั้งเมนู PSRAM เป็น OPI PSRAM แล้วอัปโหลดใหม่
- เอกสารของผู้ผลิตไม่ได้ระบุขาไฟ RGB — บอร์ดกล้อง ESP32-S3 แบบนี้ส่วนใหญ่ใช้ **GPIO48** ถ้าไฟไม่กะพริบ ลองเปลี่ยนเลข `48` เป็น `2` (แล็บนี้ใช้ไฟ RGB เป็นไฟสถานะเสริมเท่านั้น ไม่มีผลต่อจุดตรวจ)
- อัปโหลดไม่ผ่าน: กดปุ่ม **BOOT** ค้าง → กด **RST** → ปล่อย BOOT แล้ว Upload ใหม่',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}]', '{"type": "range", "question": "นำค่า PSRAM ที่บอร์ดพิมพ์ออกมา หารด้วย 1,048,576 ได้ประมาณกี่ MB (ทศนิยม 1 ตำแหน่ง)", "placeholder": "เช่น 7.9", "unit": "MB", "min": 7.5, "max": 8.1}', 20, 3, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 1), 3, 'camera-web-server', 'เปิดเว็บกล้องสำเร็จรูป (CameraWebServer)', 'ใช้ตัวอย่างของ Espressif ดูภาพสดและลองปรับค่ากล้องจากเบราว์เซอร์',
'ESP32 core มีตัวอย่าง **CameraWebServer** ที่ทำหน้าเว็บกล้องครบ — ดูภาพสด ถ่ายภาพ ปรับความสว่างและความละเอียดได้จากมือถือ เป็นวิธีที่เร็วที่สุดเพื่อพิสูจน์ว่ากล้องทำงาน

## ขั้นตอน

1. **File → Examples → ESP32 → Camera → CameraWebServer** (จะเปิดเป็นหน้าต่างใหม่ — บันทึกเป็นโปรเจกต์ของคุณก่อน)
2. แท็บ **board_config.h** — ใส่ `//` หน้าบรรทัด `#define CAMERA_MODEL_ESP_EYE` แล้ว **ลบ** `//` หน้าบรรทัดนี้

```cpp
#define CAMERA_MODEL_ESP32S3_EYE // Has PSRAM
```

3. แท็บ **CameraWebServer.ino** — แก้ชื่อและรหัส Wi-Fi (2.4 GHz)

```cpp
const char *ssid = "ชื่อ Wi-Fi ของคุณ";
const char *password = "รหัสผ่าน Wi-Fi";
```

4. ตั้งเมนู Tools ตามภารกิจก่อน แล้วกด Upload (ใช้เวลานานกว่าปกติเพราะโปรแกรมใหญ่)
5. Serial Monitor จะแสดง `Camera Ready! Use ''http://192.168.x.x'' to connect`
6. เปิดลิงก์นั้นบนมือถือหรือคอมพิวเตอร์ **ที่ต่อ Wi-Fi เดียวกัน** แล้วกด **Start Stream**

## ลองเล่นในหน้าเว็บ

- **Resolution** — ลองเปลี่ยนจาก QVGA (320×240) เป็น UXGA (1600×1200) สังเกตว่าภาพคมขึ้นแต่เฟรมช้าลง
- **Quality** — ค่าน้อย = คมชัด ไฟล์ใหญ่
- **V-Flip / H-Mirror** — กลับภาพเมื่อติดตั้งกล้องกลับหัว
- **Get Still** — ถ่ายภาพนิ่งหนึ่งภาพ

## ทำไมเลือก ESP32S3_EYE

ขากล้องของ MB0184 **ตรงกับบอร์ด ESP32-S3-EYE** ของ Espressif ทุกขา (XCLK=15, SIOD=4, SIOC=5, Y2–Y9, VSYNC=6, HREF=7, PCLK=13) จึงใช้การตั้งค่าเดียวกันได้ — ไดรเวอร์ตรวจรุ่นเซนเซอร์ (OV3660) เองอัตโนมัติ

> ถ้าขึ้น `Camera init failed with error 0x105` ให้ตรวจว่าเลือก **OPI PSRAM** และเลือก CAMERA_MODEL ถูกบรรทัดเดียว (มี `#define CAMERA_MODEL_...` ได้บรรทัดเดียว)',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}]', '{"type": "choice", "question": "ต้องเลือก CAMERA_MODEL ใดในไฟล์ board_config.h สำหรับบอร์ด MB0184", "options": ["CAMERA_MODEL_AI_THINKER", "CAMERA_MODEL_ESP32S3_EYE", "CAMERA_MODEL_WROVER_KIT", "CAMERA_MODEL_M5STACK_PSRAM"], "answer": 1}', 20, 3, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 1), 4, 'first-photo', 'เขียนโค้ดถ่ายภาพเอง', 'สร้างไฟล์ cam.h สำหรับเริ่มกล้อง แล้วถ่ายภาพ JPEG และอ่านรหัสรุ่นเซนเซอร์',
'ตัวอย่างสำเร็จรูปซับซ้อนเกินจะดัดแปลง ภารกิจนี้เขียนโค้ดกล้องเองแบบสั้นที่สุด และแยกส่วนเริ่มกล้องไว้ในไฟล์ `cam.h` ให้ทุกภารกิจหลังจากนี้เรียกใช้

## 1. สร้างแท็บ cam.h

สร้างโปรเจกต์ใหม่ กดปุ่ม **⋯** มุมขวาบนของแท็บโค้ด → **New Tab** ตั้งชื่อ `cam.h` แล้ววางโค้ดนี้

```cpp
// ไฟล์: cam.h — เริ่มกล้องของ Keyestudio MB0184 (ขาเหมือนบอร์ด ESP32-S3-EYE)
#pragma once
#include "esp_camera.h"

inline bool cameraBegin(pixformat_t format = PIXFORMAT_JPEG, framesize_t size = FRAMESIZE_VGA, int quality = 12) {
  camera_config_t c = {};
  c.pin_pwdn = -1;
  c.pin_reset = -1;
  c.pin_xclk = 15;
  c.pin_sccb_sda = 4;
  c.pin_sccb_scl = 5;
  c.pin_d7 = 16; c.pin_d6 = 17; c.pin_d5 = 18; c.pin_d4 = 12;   // Y9 – Y6
  c.pin_d3 = 10; c.pin_d2 = 8;  c.pin_d1 = 9;  c.pin_d0 = 11;   // Y5 – Y2
  c.pin_vsync = 6;
  c.pin_href = 7;
  c.pin_pclk = 13;
  c.xclk_freq_hz = 20000000;
  c.ledc_timer = LEDC_TIMER_0;
  c.ledc_channel = LEDC_CHANNEL_0;
  c.pixel_format = format;
  c.frame_size = size;
  c.jpeg_quality = quality;               // 0–63 ยิ่งน้อยยิ่งคมชัด (ไฟล์ใหญ่ขึ้น)
  c.fb_count = 2;
  c.fb_location = CAMERA_FB_IN_PSRAM;     // เก็บภาพใน PSRAM 8 MB
  c.grab_mode = CAMERA_GRAB_LATEST;       // ได้ภาพล่าสุดเสมอ
  esp_err_t err = esp_camera_init(&c);
  if (err != ESP_OK) {
    Serial.printf("เริ่มกล้องไม่ได้ (0x%x) — ตรวจสายแพกล้องและเมนู PSRAM\n", err);
    return false;
  }
  sensor_t *s = esp_camera_sensor_get();
  if (s->id.PID == OV3660_PID) {          // ค่าเริ่มต้นที่ Espressif แนะนำสำหรับ OV3660
    s->set_vflip(s, 1);
    s->set_brightness(s, 1);
    s->set_saturation(s, -2);
  }
  return true;
}
```

## 2. โปรแกรมหลัก

```cpp
#include "cam.h"

void setup() {
  Serial.begin(115200);
  delay(1000);
  if (!cameraBegin()) return;
  sensor_t *s = esp_camera_sensor_get();
  Serial.printf("เซนเซอร์ PID = 0x%04X\n", s->id.PID);
}

void loop() {
  camera_fb_t *fb = esp_camera_fb_get();       // ขอภาพหนึ่งเฟรม
  if (!fb) {
    Serial.println("ถ่ายภาพไม่สำเร็จ");
    delay(1000);
    return;
  }
  Serial.printf("ภาพ %dx%d ขนาด %u bytes (JPEG)\n", fb->width, fb->height, (unsigned)fb->len);
  esp_camera_fb_return(fb);                    // คืนบัฟเฟอร์ให้กล้องใช้ต่อ — ห้ามลืม
  delay(2000);
}
```

## เข้าใจโค้ด

- `esp_camera_fb_get()` — ได้ **frame buffer** ที่มีภาพ (`buf`), ขนาดไบต์ (`len`), กว้าง-สูง
- `esp_camera_fb_return(fb)` — **ต้องคืนทุกครั้ง** ถ้าไม่คืน บัฟเฟอร์จะหมดและกล้องหยุดส่งภาพ
- ลองเอามือบังเลนส์ — ขนาด JPEG ลดลงมาก เพราะภาพดำสนิทบีบอัดได้เยอะ · ภาพที่มีรายละเอียดมากไฟล์ใหญ่กว่า

## รหัสรุ่นเซนเซอร์ (PID)

ไดรเวอร์อ่านรหัสจากชิปกล้องโดยตรง: `0x3660` = OV3660 · `0x0026` = OV2640 · `0x5640` = OV5640',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}]', '{"type": "value", "question": "บรรทัด ''เซนเซอร์ PID'' ของบอร์ดคุณแสดงค่าใด (แบบ 0x....)", "placeholder": "เช่น 0x1234", "accept": ["0x3660", "3660", "0x0026", "0x26", "0x5640"]}', 20, 3, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 1), 5, 'level-1-boss', 'ภารกิจบอส: กล้องกดถ่ายลง microSD', 'กดปุ่ม BOOT แล้วถ่ายภาพความละเอียดสูง บันทึกเป็นไฟล์เรียงหมายเลขในการ์ด',
'สร้างกล้องดิจิทัลของตัวเองโดยไม่ต้องต่ออุปกรณ์เพิ่ม — ใช้ปุ่ม **BOOT** (GPIO0) บนบอร์ดเป็นปุ่มชัตเตอร์

- กดปุ่ม → ไฟ RGB กะพริบขาว → ถ่ายภาพ UXGA (1600×1200) → บันทึกเป็น `/photo_001.jpg`, `/photo_002.jpg`, …
- เลขไฟล์ต่อจากเดิมแม้ปิดเครื่อง (นับจากไฟล์ที่มีอยู่ในการ์ด)

## เตรียมการ์ด

microSD ขนาดไม่เกิน 32 GB ฟอร์แมตเป็น **FAT32** (การ์ด 64 GB ส่วนใหญ่มาเป็น exFAT ต้องฟอร์แมตใหม่) แล้วเสียบลงช่องบนบอร์ด

## โค้ด (มีแท็บ cam.h จากภารกิจก่อน)

```cpp
#include "cam.h"
#include "FS.h"
#include "SD_MMC.h"

const int BTN = 0, RGB_PIN = 48;
int photoNo = 0;

int nextNumber() {                              // หาเลขไฟล์สูงสุดที่มีอยู่แล้ว
  int maxNo = 0;
  File root = SD_MMC.open("/");
  for (File f = root.openNextFile(); f; f = root.openNextFile()) {
    int n;
    if (sscanf(f.name(), "photo_%d.jpg", &n) == 1 && n > maxNo) maxNo = n;
  }
  return maxNo + 1;
}

void setup() {
  Serial.begin(115200);
  pinMode(BTN, INPUT_PULLUP);
  if (!cameraBegin(PIXFORMAT_JPEG, FRAMESIZE_UXGA, 10)) while (true) delay(1000);
  SD_MMC.setPins(39, 38, 40);                    // CLK, CMD, DATA0
  if (!SD_MMC.begin("/sdcard", true)) {          // true = โหมด 1 บิต (บอร์ดนี้ต่อสายข้อมูลเส้นเดียว)
    Serial.println("ไม่พบ microSD — ตรวจการ์ดและฟอร์แมต FAT32");
    while (true) delay(1000);
  }
  photoNo = nextNumber();
  Serial.printf("พร้อม — กดปุ่ม BOOT เพื่อถ่ายภาพที่ %d\n", photoNo);
}

void loop() {
  if (digitalRead(BTN) == LOW) {
    rgbLedWrite(RGB_PIN, 30, 30, 30);
    camera_fb_t *fb = esp_camera_fb_get();
    rgbLedWrite(RGB_PIN, 0, 0, 0);
    if (fb) {
      char path[32];
      snprintf(path, sizeof path, "/photo_%03d.jpg", photoNo);
      File f = SD_MMC.open(path, FILE_WRITE);
      size_t written = f ? f.write(fb->buf, fb->len) : 0;
      f.close();
      Serial.printf("%s %u bytes %s\n", path, (unsigned)fb->len, written == fb->len ? "บันทึกแล้ว" : "บันทึกไม่สำเร็จ");
      esp_camera_fb_return(fb);
      if (written) photoNo++;
    }
    while (digitalRead(BTN) == LOW) delay(10);   // รอปล่อยปุ่ม
    delay(200);
  }
}
```

## ทดสอบให้ผ่าน

1. กดปุ่ม BOOT 3 ครั้ง — Serial Monitor แสดงชื่อไฟล์และขนาด
2. ถอดการ์ดไปเปิดในคอมพิวเตอร์ — เห็นภาพ 3 ภาพความละเอียด 1600×1200
3. เสียบการ์ดกลับ กด RST แล้วถ่ายต่อ — ไฟล์ใหม่ต้องเริ่มที่ `photo_004.jpg`

> กล้องเพิ่งเปิดมักได้ภาพเฟรมแรก ๆ สีเพี้ยนหรือมืด เพราะระบบปรับแสงอัตโนมัติยังไม่เข้าที่ — งานที่ต้องการภาพสวยควรทิ้ง 2–3 เฟรมแรก',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}]', '{"type": "choice", "question": "ทำไมโค้ดเรียก SD_MMC.begin(\"/sdcard\", true)", "options": ["เพื่อฟอร์แมตการ์ดทุกครั้ง", "เพื่อใช้โหมด 1 บิต เพราะบอร์ดต่อสายข้อมูลการ์ดเส้นเดียว", "เพื่อเปิดการเข้ารหัสไฟล์", "เพื่อให้การ์ดอ่านอย่างเดียว"], "answer": 1}', 30, 5, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 2), 1, 'sensor-settings', 'ปรับค่ากล้องด้วยโค้ด', 'ความละเอียด คุณภาพ JPEG ความสว่าง และเอฟเฟกต์ — กับผลต่อขนาดไฟล์และความเร็ว',
'ทุกปุ่มในหน้า CameraWebServer เรียกฟังก์ชันของ `sensor_t` — เราเรียกเองจากโค้ดได้ ภารกิจนี้วัดว่าความละเอียดแต่ละระดับให้ไฟล์ใหญ่แค่ไหนและถ่ายได้กี่ภาพต่อวินาที

## โค้ด (แท็บ cam.h เหมือนเดิม)

```cpp
#include "cam.h"

struct Mode { framesize_t size; const char *name; };
Mode modes[] = {
  {FRAMESIZE_QVGA, "QVGA 320x240"}, {FRAMESIZE_VGA, "VGA 640x480"},
  {FRAMESIZE_HD, "HD 1280x720"}, {FRAMESIZE_UXGA, "UXGA 1600x1200"}, {FRAMESIZE_QXGA, "QXGA 2048x1536"},
};

void setup() {
  Serial.begin(115200);
  delay(1000);
  if (!cameraBegin(PIXFORMAT_JPEG, FRAMESIZE_QXGA, 12)) return;   // เริ่มที่ขนาดใหญ่สุด เพื่อจองบัฟเฟอร์พอ
  sensor_t *s = esp_camera_sensor_get();
  for (Mode &m : modes) {
    s->set_framesize(s, m.size);
    delay(300);
    for (int i = 0; i < 2; i++) esp_camera_fb_return(esp_camera_fb_get());   // ทิ้งเฟรมเก่า
    unsigned long t0 = millis();
    size_t bytes = 0;
    for (int i = 0; i < 10; i++) {
      camera_fb_t *fb = esp_camera_fb_get();
      if (fb) { bytes += fb->len; esp_camera_fb_return(fb); }
    }
    float fps = 10000.0 / (millis() - t0);
    Serial.printf("%-16s เฉลี่ย %6u bytes  %.1f FPS\n", m.name, (unsigned)(bytes / 10), fps);
  }
}

void loop() {}
```

## ฟังก์ชันที่ใช้บ่อย

| ฟังก์ชัน | ช่วงค่า | ผล |
|---|---|---|
| `set_framesize(s, FRAMESIZE_...)` | QQVGA – QXGA | ความละเอียด |
| `set_quality(s, n)` | 4–63 | คุณภาพ JPEG (น้อย = คมชัด) |
| `set_brightness(s, n)` | −2 ถึง 2 | ความสว่าง |
| `set_contrast(s, n)` | −2 ถึง 2 | ความต่างแสง |
| `set_special_effect(s, n)` | 0–6 | 0 ปกติ · 2 ขาวดำ · 6 ซีเปีย |
| `set_vflip(s, 1)` / `set_hmirror(s, 1)` | 0/1 | กลับภาพแนวตั้ง / แนวนอน |
| `set_whitebal(s, 1)` | 0/1 | ปรับสมดุลแสงขาวอัตโนมัติ |

## สังเกตผล

- ความละเอียดเพิ่มขึ้น → ไฟล์ใหญ่ขึ้น และ FPS ลดลง
- งานสตรีมหรือ AI ใช้ภาพเล็ก (QVGA–VGA) เพื่อความเร็ว · งานถ่ายเก็บหลักฐานใช้ภาพใหญ่ (UXGA–QXGA)
- OV3660 ทำได้สูงสุด **QXGA 2048×1536** (ราว 3 ล้านพิกเซล)',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}]', '{"type": "choice", "question": "ความละเอียดสูงสุดของกล้อง OV3660 คือขนาดใด", "options": ["640x480 (VGA)", "1600x1200 (UXGA)", "2048x1536 (QXGA)", "3840x2160 (4K)"], "answer": 2}', 20, 5, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 2), 2, 'snapshot-web', 'เว็บถ่ายภาพของเราเอง', 'WebServer ส่งภาพ JPEG ที่ /capture พร้อมหน้าเว็บกดถ่ายและ mDNS',
'เขียนเว็บกล้องที่เล็กและเข้าใจง่ายกว่า CameraWebServer — กดปุ่มบนมือถือแล้วได้ภาพสด

- `GET /` — หน้าเว็บมีปุ่มถ่ายภาพ
- `GET /capture` — ภาพ JPEG ล่าสุด
- เปิดด้วยชื่อ `http://s3cam.local`

## แท็บ secrets.h

```cpp
#define WIFI_SSID "ชื่อ Wi-Fi ของคุณ"
#define WIFI_PASS "รหัสผ่าน Wi-Fi"
```

## โค้ดหลัก (แท็บ cam.h และ secrets.h)

```cpp
#include <WiFi.h>
#include <WebServer.h>
#include <ESPmDNS.h>
#include "cam.h"
#include "secrets.h"

WebServer server(80);

const char PAGE[] PROGMEM = R"HTML(<!doctype html><meta charset="utf-8">
<meta name="viewport" content="width=device-width">
<style>body{font-family:sans-serif;text-align:center;margin:1em}img{max-width:100%;border-radius:12px}
button{font-size:1.2em;padding:.6em 1.4em;margin:1em}</style>
<h2>S3 CAM</h2><img id="p" src="/capture"><br>
<button onclick="p.src=''/capture?t=''+Date.now()">ถ่ายภาพ</button>)HTML";

void handleCapture() {
  camera_fb_t *fb = esp_camera_fb_get();
  if (!fb) {
    server.send(503, "text/plain", "camera busy");
    return;
  }
  server.sendHeader("Cache-Control", "no-store");
  server.send_P(200, "image/jpeg", (const char *)fb->buf, fb->len);
  esp_camera_fb_return(fb);
}

void setup() {
  Serial.begin(115200);
  if (!cameraBegin(PIXFORMAT_JPEG, FRAMESIZE_VGA, 12)) while (true) delay(1000);
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  while (WiFi.status() != WL_CONNECTED) delay(500);
  MDNS.begin("s3cam");
  server.on("/", []() { server.send_P(200, "text/html; charset=utf-8", PAGE); });
  server.on("/capture", handleCapture);
  server.begin();
  Serial.printf("เปิด http://s3cam.local หรือ http://%s\n", WiFi.localIP().toString().c_str());
}

void loop() {
  server.handleClient();
}
```

## เข้าใจโค้ด

- `send_P(200, "image/jpeg", buf, len)` — ส่งข้อมูลไบนารีของภาพตรง ๆ เบราว์เซอร์แสดงเป็นรูปได้เลย
- `?t=` + เวลา ต่อท้าย URL — กันเบราว์เซอร์ใช้ภาพเก่าจากแคช
- `Cache-Control: no-store` — บอกเบราว์เซอร์ว่าอย่าเก็บภาพนี้ไว้

> Android บางรุ่นเปิดชื่อ `.local` ไม่ได้ ให้ใช้ IP ที่พิมพ์ใน Serial Monitor แทน',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}]', '{"type": "value", "question": "ในโค้ดนี้ ต้องเปิดเส้นทาง (path) ใดเพื่อได้ภาพ JPEG ตรง ๆ", "placeholder": "เช่น /photo", "accept": ["/capture", "capture"]}', 20, 6, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 2), 3, 'motion-detect', 'ตรวจจับการเคลื่อนไหวบนบอร์ด', 'ถอดรหัส JPEG เป็นภาพเล็ก 80×60 แล้วเทียบเฟรมต่อเฟรม — ไม่ต้องใช้เซนเซอร์ PIR',
'กล้องตรวจจับความเคลื่อนไหวได้เองโดยเทียบภาพสองเฟรมติดกัน — ถ้าพิกเซลจำนวนมากเปลี่ยนไป แปลว่ามีอะไรขยับ ภารกิจนี้ประมวลผลทั้งหมด **บน ESP32-S3** ไม่ต้องส่งภาพไปไหน

เคล็ดลับความเร็ว: ถอดรหัส JPEG แบบย่อ **1/8** (640×480 → 80×60) เหลือแค่ 4,800 พิกเซลให้เทียบ ซึ่งพอสำหรับดูการเคลื่อนไหว

## โค้ด (แท็บ cam.h)

```cpp
#include "cam.h"
#include "img_converters.h"

const int W = 80, H = 60, RGB_PIN = 48;
uint8_t *small, *prevGray;
bool first = true;

void setup() {
  Serial.begin(115200);
  if (!cameraBegin(PIXFORMAT_JPEG, FRAMESIZE_VGA, 12)) while (true) delay(1000);
  small = (uint8_t *)ps_malloc(W * H * 2);       // RGB565 = 2 ไบต์ต่อพิกเซล
  prevGray = (uint8_t *)ps_malloc(W * H);
}

void loop() {
  camera_fb_t *fb = esp_camera_fb_get();
  if (!fb) return;
  bool ok = jpg2rgb565(fb->buf, fb->len, small, JPG_SCALE_8X);   // ถอดรหัสแบบย่อ 1/8
  esp_camera_fb_return(fb);
  if (!ok) return;

  int changed = 0;
  for (int i = 0; i < W * H; i++) {
    uint8_t g = (small[2 * i] + small[2 * i + 1]) / 2;   // ความสว่างโดยประมาณของพิกเซล
    if (!first && abs(g - prevGray[i]) > 20) changed++;
    prevGray[i] = g;
  }
  first = false;

  float pct = changed * 100.0 / (W * H);
  bool motion = pct > 3.0;
  rgbLedWrite(RGB_PIN, motion ? 40 : 0, motion ? 0 : 8, 0);
  if (motion) Serial.printf("เคลื่อนไหว %.1f%% ของภาพ\n", pct);
  delay(100);
}
```

## ปรับให้เหมาะกับสถานที่

| ค่า | หน้าที่ | ถ้าแจ้งเตือนบ่อยเกินไป |
|---|---|---|
| `20` (ผลต่างต่อพิกเซล) | ตัดสัญญาณรบกวนของกล้อง | เพิ่มค่า |
| `3.0` (เปอร์เซ็นต์ของภาพ) | ขนาดการเคลื่อนไหวขั้นต่ำ | เพิ่มค่า |

ใบไม้ไหวหรือแสงแดดผ่านเมฆทำให้แจ้งเตือนผิดได้ — หันกล้องออกจากหน้าต่าง หรือเพิ่มเกณฑ์

> "ความสว่างโดยประมาณ" ในโค้ดเฉลี่ยสองไบต์ของ RGB565 ตรง ๆ ไม่ใช่สูตรความสว่างที่แม่นยำ แต่เพียงพอสำหรับดูว่าพิกเซล **เปลี่ยนไป** หรือไม่ — งานแบบนี้ความเร็วสำคัญกว่าความแม่นยำของสี',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}]', '{"type": "value", "question": "ภาพขนาด 80×60 พิกเซล ถ้าเกณฑ์คือเปลี่ยนเกิน 3% ต้องมีพิกเซลเปลี่ยนมากกว่ากี่พิกเซล (ตอบเป็นตัวเลข)", "placeholder": "ตัวเลข", "accept": ["144"]}', 20, 6, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 2), 4, 'timelapse', 'Time-lapse: ถ่ายภาพตามเวลาลง microSD', 'ตั้งเวลาไทยจาก NTP แล้วถ่ายภาพทุกนาที ตั้งชื่อไฟล์ตามวันเวลา',
'Time-lapse คือการถ่ายภาพห่าง ๆ แล้วนำมาเรียงต่อกันเป็นวิดีโอ — เห็นต้นไม้โต เมฆเคลื่อน หรือความคืบหน้างานก่อสร้างในไม่กี่วินาที

## โค้ด (แท็บ cam.h และ secrets.h)

```cpp
#include <WiFi.h>
#include <time.h>
#include "FS.h"
#include "SD_MMC.h"
#include "cam.h"
#include "secrets.h"

const unsigned long EVERY_MS = 60000;          // ถ่ายทุก 1 นาที
unsigned long last = 0;

void setup() {
  Serial.begin(115200);
  if (!cameraBegin(PIXFORMAT_JPEG, FRAMESIZE_HD, 12)) while (true) delay(1000);
  SD_MMC.setPins(39, 38, 40);
  if (!SD_MMC.begin("/sdcard", true)) { Serial.println("ไม่พบ microSD"); while (true) delay(1000); }
  SD_MMC.mkdir("/timelapse");
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  while (WiFi.status() != WL_CONNECTED) delay(500);
  configTzTime("ICT-7", "pool.ntp.org");        // เวลาไทย UTC+7
  struct tm t;
  while (!getLocalTime(&t)) delay(500);
  Serial.println("ตั้งเวลาแล้ว เริ่มถ่าย");
}

void loop() {
  if (millis() - last < EVERY_MS && last != 0) return;
  last = millis();
  struct tm t;
  getLocalTime(&t);
  for (int i = 0; i < 2; i++) esp_camera_fb_return(esp_camera_fb_get());   // ให้กล้องปรับแสงก่อน
  camera_fb_t *fb = esp_camera_fb_get();
  if (!fb) return;
  char path[48];
  strftime(path, sizeof path, "/timelapse/%Y%m%d_%H%M%S.jpg", &t);
  File f = SD_MMC.open(path, FILE_WRITE);
  if (f) { f.write(fb->buf, fb->len); f.close(); }
  Serial.printf("%s %u bytes\n", path, (unsigned)fb->len);
  esp_camera_fb_return(fb);
}
```

## ทำเป็นวิดีโอ

1. ตั้งกล้องนิ่ง ๆ หันไปที่ต้นไม้หรือท้องฟ้า เปิดทิ้งไว้ครึ่งวัน (ใช้อะแดปเตอร์ ไม่ใช่คอมพิวเตอร์)
2. คัดลอกโฟลเดอร์ `timelapse` จากการ์ดลงคอมพิวเตอร์
3. รวมเป็นวิดีโอ 24 ภาพต่อวินาทีด้วย ffmpeg (หรือแอปตัดต่อวิดีโอที่นำเข้าภาพเป็นลำดับได้)

```bash
ffmpeg -framerate 24 -pattern_type glob -i ''timelapse/*.jpg'' -c:v libx264 -pix_fmt yuv420p timelapse.mp4
```

## คำนวณพื้นที่

ภาพ HD ราว 60–120 KB × 60 ภาพต่อชั่วโมง ≈ 4–7 MB ต่อชั่วโมง — การ์ด 32 GB เก็บได้หลายเดือน

> ชื่อไฟล์แบบ `ปีเดือนวัน_ชั่วโมงนาทีวินาที` เรียงตามตัวอักษรแล้ว **ตรงกับลำดับเวลา** พอดี โปรแกรมรวมวิดีโอจึงเรียงภาพถูกต้องเอง',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}]', '{"type": "value", "question": "ถ่ายภาพทุก 1 นาที แล้วรวมเป็นวิดีโอ 24 ภาพต่อวินาที ภาพที่ถ่าย 2 ชั่วโมงจะได้วิดีโอยาวกี่วินาที (ตอบเป็นตัวเลข)", "placeholder": "ตัวเลข", "accept": ["5", "5.0"]}', 20, 6, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 2), 5, 'level-2-boss', 'ภารกิจบอส: กล้องเฝ้าบ้าน', 'ตรวจจับการเคลื่อนไหว บันทึกภาพพร้อมเวลาลง microSD ไฟจราจรบอกสถานะ และหน้าเว็บดูภาพล่าสุด',
'รวมทุกอย่างในด่านนี้เป็นกล้องเฝ้าบ้านที่ทำงานเองทั้งวัน

- ตรวจจับการเคลื่อนไหวจากภาพย่อ 80×60 (ภารกิจตรวจจับการเคลื่อนไหว)
- พบการเคลื่อนไหว → ไฟ **แดง** 5 วินาที และบันทึกภาพ VGA ลง `/events/` ชื่อไฟล์ตามวันเวลา (ไม่เกิน 1 ภาพต่อ 3 วินาที)
- ปกติไฟ **เขียว** · ไฟ **เหลือง** = การ์ดใกล้เต็ม (เหลือน้อยกว่า 10%)
- เปิด `http://s3cam.local/last` ดูภาพเหตุการณ์ล่าสุด

## ต่อสาย

| โมดูลไฟจราจร | ESP32-S3 CAM |
|---|---|
| R | GPIO21 |
| Y | GPIO47 |
| G | GPIO14 |
| GND | GND |

## โค้ด (แท็บ cam.h และ secrets.h)

```cpp
#include <WiFi.h>
#include <WebServer.h>
#include <ESPmDNS.h>
#include <time.h>
#include "FS.h"
#include "SD_MMC.h"
#include "img_converters.h"
#include "cam.h"
#include "secrets.h"

const int RED = 21, YELLOW = 47, GREEN = 14;
const int W = 80, H = 60;
uint8_t *small, *prevGray;
bool first = true;
unsigned long alertUntil = 0, lastSave = 0;
String lastEvent = "";
WebServer server(80);

bool detectMotion(camera_fb_t *fb) {
  if (!jpg2rgb565(fb->buf, fb->len, small, JPG_SCALE_8X)) return false;
  int changed = 0;
  for (int i = 0; i < W * H; i++) {
    uint8_t g = (small[2 * i] + small[2 * i + 1]) / 2;
    if (!first && abs(g - prevGray[i]) > 20) changed++;
    prevGray[i] = g;
  }
  first = false;
  return changed > W * H * 3 / 100;
}

void saveEvent(camera_fb_t *fb) {
  struct tm t;
  char path[48];
  if (getLocalTime(&t, 10)) strftime(path, sizeof path, "/events/%Y%m%d_%H%M%S.jpg", &t);
  else snprintf(path, sizeof path, "/events/boot_%lu.jpg", millis());
  File f = SD_MMC.open(path, FILE_WRITE);
  if (f) { f.write(fb->buf, fb->len); f.close(); lastEvent = path; }
  Serial.println("บันทึก " + lastEvent);
}

void handleLast() {
  File f = lastEvent.length() ? SD_MMC.open(lastEvent) : File();
  if (!f) { server.send(404, "text/plain", "no event yet"); return; }
  server.streamFile(f, "image/jpeg");
  f.close();
}

void setup() {
  Serial.begin(115200);
  pinMode(RED, OUTPUT); pinMode(YELLOW, OUTPUT); pinMode(GREEN, OUTPUT);
  if (!cameraBegin(PIXFORMAT_JPEG, FRAMESIZE_VGA, 12)) while (true) delay(1000);
  small = (uint8_t *)ps_malloc(W * H * 2);
  prevGray = (uint8_t *)ps_malloc(W * H);
  SD_MMC.setPins(39, 38, 40);
  if (!SD_MMC.begin("/sdcard", true)) { Serial.println("ไม่พบ microSD"); while (true) delay(1000); }
  SD_MMC.mkdir("/events");
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  for (int i = 0; i < 30 && WiFi.status() != WL_CONNECTED; i++) delay(500);   // ไม่มี Wi-Fi ก็ยังบันทึกลงการ์ดได้
  configTzTime("ICT-7", "pool.ntp.org");
  MDNS.begin("s3cam");
  server.on("/last", handleLast);
  server.begin();
}

void loop() {
  server.handleClient();
  camera_fb_t *fb = esp_camera_fb_get();
  if (!fb) return;
  unsigned long now = millis();
  if (detectMotion(fb)) {
    alertUntil = now + 5000;
    if (now - lastSave > 3000) { saveEvent(fb); lastSave = now; }
  }
  esp_camera_fb_return(fb);

  bool alert = now < alertUntil;
  bool nearlyFull = SD_MMC.usedBytes() > SD_MMC.totalBytes() / 10 * 9;
  digitalWrite(RED, alert);
  digitalWrite(YELLOW, !alert && nearlyFull);
  digitalWrite(GREEN, !alert && !nearlyFull);
}
```

## ทดสอบให้ผ่าน

1. เดินผ่านหน้ากล้อง — ไฟแดงติด และ Serial Monitor แสดงชื่อไฟล์ที่บันทึก
2. ยืนนิ่ง ๆ — ภายใน 5 วินาทีไฟกลับเป็นเขียว
3. เปิด `http://s3cam.local/last` บนมือถือ — เห็นภาพเหตุการณ์ล่าสุด
4. ถอดสาย Wi-Fi (ปิดเราเตอร์) แล้วเดินผ่าน — ยังบันทึกลงการ์ดได้ (ชื่อไฟล์อาจขึ้นต้นด้วย `boot_` ถ้ายังไม่เคยได้เวลา)

> ติดกล้องในพื้นที่ส่วนตัวของคุณเท่านั้น และแจ้งให้คนในบ้านทราบ — การบันทึกภาพบุคคลอื่นโดยไม่แจ้งอาจขัดต่อกฎหมายคุ้มครองข้อมูลส่วนบุคคล (PDPA)',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}]', '{"type": "choice", "question": "ถ้ามีคนเดินผ่านกล้องต่อเนื่อง 10 วินาที โค้ดบอสจะบันทึกภาพประมาณกี่ภาพ", "options": ["1 ภาพ", "ประมาณ 3–4 ภาพ", "10 ภาพ", "ทุกเฟรม"], "answer": 1}', 30, 11, 35, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 3), 1, 'mjpeg-stream', 'สตรีมวิดีโอแบบ MJPEG', 'ส่งภาพ JPEG ต่อเนื่องในการเชื่อมต่อเดียว ดูเป็นวิดีโอในเบราว์เซอร์ได้ทันที',
'**MJPEG** คือการส่งภาพ JPEG ต่อกันไปเรื่อย ๆ ในการตอบกลับ HTTP ครั้งเดียว คั่นแต่ละภาพด้วยเส้นแบ่ง (boundary) — เบราว์เซอร์ทุกตัวแสดงเป็นวิดีโอได้ผ่านแท็ก `<img>` ธรรมดา

## โค้ด (แท็บ cam.h และ secrets.h)

```cpp
#include <WiFi.h>
#include <ESPmDNS.h>
#include "cam.h"
#include "secrets.h"

WiFiServer server(80);

void streamTo(WiFiClient &client) {
  client.print("HTTP/1.1 200 OK\r\nContent-Type: multipart/x-mixed-replace; boundary=frame\r\n\r\n");
  int frames = 0;
  unsigned long t0 = millis();
  while (client.connected()) {
    camera_fb_t *fb = esp_camera_fb_get();
    if (!fb) continue;
    client.printf("--frame\r\nContent-Type: image/jpeg\r\nContent-Length: %u\r\n\r\n", (unsigned)fb->len);
    client.write(fb->buf, fb->len);
    client.print("\r\n");
    esp_camera_fb_return(fb);
    if (++frames % 50 == 0) Serial.printf("%.1f FPS\n", frames * 1000.0 / (millis() - t0));
  }
}

void setup() {
  Serial.begin(115200);
  if (!cameraBegin(PIXFORMAT_JPEG, FRAMESIZE_VGA, 12)) while (true) delay(1000);
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  while (WiFi.status() != WL_CONNECTED) delay(500);
  WiFi.setSleep(false);                       // ปิดโหมดประหยัดไฟของ Wi-Fi ให้สตรีมลื่น
  MDNS.begin("s3cam");
  server.begin();
  Serial.printf("ดูวิดีโอที่ http://s3cam.local หรือ http://%s\n", WiFi.localIP().toString().c_str());
}

void loop() {
  WiFiClient client = server.accept();
  if (!client) return;
  String req = client.readStringUntil(''\n'');  // บรรทัดแรก เช่น "GET / HTTP/1.1"
  while (client.connected() && client.readStringUntil(''\n'').length() > 1) {}   // อ่าน header ทิ้ง
  streamTo(client);
  client.stop();
}
```

## ทดสอบ

1. เปิด `http://s3cam.local` บนมือถือ — เห็นวิดีโอสด
2. ดู FPS ใน Serial Monitor แล้วลองเปลี่ยน `FRAMESIZE_VGA` เป็น `FRAMESIZE_QVGA` และ `FRAMESIZE_HD` เปรียบเทียบ

## ข้อจำกัด

- โค้ดนี้ส่งให้ **ผู้ชมทีละคน** — ระหว่างสตรีม คนที่สองต้องรอ (CameraWebServer ใช้เว็บเซิร์ฟเวอร์แบบหลายงานพร้อมกันจึงรองรับได้มากกว่า)
- MJPEG ใช้เน็ตมากกว่าวิดีโอแบบ H.264 หลายเท่า เพราะทุกเฟรมเป็นภาพเต็ม — เหมาะกับใช้ในบ้าน ไม่เหมาะส่งข้ามอินเทอร์เน็ตตลอดเวลา',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}]', '{"type": "choice", "question": "เบราว์เซอร์รู้ได้อย่างไรว่าภาพ JPEG แต่ละภาพในสตรีม MJPEG สิ้นสุดตรงไหน", "options": ["จากความยาวคงที่ของทุกภาพ", "จากเส้นแบ่ง (boundary) ที่ประกาศใน Content-Type", "จากการปิดการเชื่อมต่อทุกเฟรม", "เดาจากสีของภาพ"], "answer": 1}', 20, 11, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 3), 2, 'telegram-photo', 'ส่งภาพเข้า Telegram', 'สร้างบอต Telegram แล้วให้กล้องส่งภาพถึงมือถือได้ทุกที่ผ่านอินเทอร์เน็ต',
'เว็บกล้องดูได้แค่ในบ้าน — ถ้าอยากได้ภาพแจ้งเตือนบนมือถือไม่ว่าอยู่ที่ไหน วิธีที่ง่ายที่สุดคือให้กล้องส่งภาพเข้า **Telegram** ผ่าน Bot API (ฟรี ไม่ต้องมีเซิร์ฟเวอร์ของตัวเอง)

## 1. สร้างบอต

1. เปิด Telegram ค้นหา **@BotFather** แล้วพิมพ์ `/newbot`
2. ตั้งชื่อบอต และชื่อผู้ใช้ที่ลงท้ายด้วย `bot` — จะได้ **token** หน้าตาแบบ `123456789:AA...`
3. กดเข้าแชทบอตของคุณ แล้วพิมพ์ข้อความอะไรก็ได้หนึ่งครั้ง
4. เปิดเบราว์เซอร์ที่ `https://api.telegram.org/bot<TOKEN>/getUpdates` (แทน `<TOKEN>` ด้วยของคุณ) หาตัวเลขใน `"chat":{"id":...}` — นี่คือ **chat id**

> token คือกุญแจควบคุมบอต — ห้ามโพสต์ในหน้าผลงานหรือแชร์ให้ใคร ถ้าหลุดให้สั่ง `/revoke` กับ BotFather

## 2. แท็บ secrets.h

```cpp
#define WIFI_SSID "ชื่อ Wi-Fi ของคุณ"
#define WIFI_PASS "รหัสผ่าน Wi-Fi"
#define TG_TOKEN "123456789:AA..."
#define TG_CHAT_ID "987654321"
```

## 3. แท็บ telegram.h

```cpp
// ไฟล์: telegram.h — ส่งภาพเข้า Telegram (ต้องมี TG_TOKEN และ TG_CHAT_ID ใน secrets.h)
#pragma once
#include <WiFiClientSecure.h>
#include "esp_camera.h"
#include "secrets.h"

inline bool sendTelegramPhoto(camera_fb_t *fb, const String &caption) {
  WiFiClientSecure client;
  client.setInsecure();                   // สำหรับเรียนรู้ — งานจริงควรตรวจใบรับรองของเซิร์ฟเวอร์
  if (!client.connect("api.telegram.org", 443)) return false;
  const String b = "bs4uBoundary";
  String head = "--" + b + "\r\nContent-Disposition: form-data; name=\"chat_id\"\r\n\r\n" + String(TG_CHAT_ID) +
                "\r\n--" + b + "\r\nContent-Disposition: form-data; name=\"caption\"\r\n\r\n" + caption +
                "\r\n--" + b + "\r\nContent-Disposition: form-data; name=\"photo\"; filename=\"cam.jpg\"\r\n" +
                "Content-Type: image/jpeg\r\n\r\n";
  String tail = "\r\n--" + b + "--\r\n";
  size_t total = head.length() + fb->len + tail.length();
  client.printf("POST /bot%s/sendPhoto HTTP/1.1\r\nHost: api.telegram.org\r\n"
                "Content-Type: multipart/form-data; boundary=%s\r\nContent-Length: %u\r\nConnection: close\r\n\r\n",
                TG_TOKEN, b.c_str(), (unsigned)total);
  client.print(head);
  for (size_t i = 0; i < fb->len; i += 1024) client.write(fb->buf + i, min((size_t)1024, fb->len - i));
  client.print(tail);
  String status = client.readStringUntil(''\n'');   // เช่น "HTTP/1.1 200 OK"
  client.stop();
  return status.indexOf(" 200 ") > 0;
}
```

## 4. โปรแกรมหลัก: กดปุ่ม BOOT แล้วส่งภาพ

```cpp
#include <WiFi.h>
#include "cam.h"
#include "secrets.h"
#include "telegram.h"

void setup() {
  Serial.begin(115200);
  pinMode(0, INPUT_PULLUP);
  if (!cameraBegin(PIXFORMAT_JPEG, FRAMESIZE_VGA, 12)) while (true) delay(1000);
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  while (WiFi.status() != WL_CONNECTED) delay(500);
  Serial.println("พร้อม — กดปุ่ม BOOT เพื่อส่งภาพ");
}

void loop() {
  if (digitalRead(0) == LOW) {
    camera_fb_t *fb = esp_camera_fb_get();
    if (fb) {
      bool ok = sendTelegramPhoto(fb, "ภาพจาก ESP32-S3 CAM");
      Serial.println(ok ? "ส่งแล้ว" : "ส่งไม่สำเร็จ — ตรวจ token และ chat id");
      esp_camera_fb_return(fb);
    }
    while (digitalRead(0) == LOW) delay(10);
  }
}
```

## เข้าใจโค้ด

- ส่งแบบ **multipart/form-data** — รูปแบบเดียวกับการอัปโหลดไฟล์ผ่านฟอร์มเว็บ แบ่งเป็นส่วน `chat_id`, `caption` และ `photo`
- ส่งภาพทีละ 1 KB (`client.write` ในลูป) เพื่อไม่ต้องจองหน่วยความจำก้อนใหญ่ซ้ำ
- `setInsecure()` ข้ามการตรวจใบรับรอง HTTPS เพื่อให้โค้ดสั้น — ข้อมูลยังถูกเข้ารหัส แต่ไม่ได้ยืนยันว่าคุยกับ Telegram ตัวจริง งานจริงควรใส่ใบรับรองด้วย `client.setCACert()`',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}]', '{"type": "choice", "question": "ข้อใดควรเก็บเป็นความลับ ห้ามโพสต์ในหน้าผลงาน", "options": ["ชื่อบอต", "token ของบอตที่ได้จาก BotFather", "ขนาดภาพ", "ชื่อไฟล์ cam.h"], "answer": 1}', 20, 11, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 3), 3, 'mqtt-events', 'แจ้งเหตุและรับคำสั่งผ่าน MQTT', 'ส่งเหตุการณ์การเคลื่อนไหวเข้า MQTT สถานะออนไลน์ และรับคำสั่ง snap ให้ถ่ายภาพ',
'ภาพใช้ข้อมูลเยอะ แต่ **เหตุการณ์** ("มีการเคลื่อนไหวเวลา 14:05") เล็กมาก — งาน IoT จริงมักส่งเหตุการณ์ผ่าน **MQTT** ให้แดชบอร์ดและระบบอื่นรับรู้ทันที แล้วค่อยส่งภาพเมื่อจำเป็น

## ติดตั้งไลบรารี

Library Manager → **PubSubClient** by Nick O''Leary

## โค้ด (แท็บ cam.h, secrets.h และ telegram.h)

```cpp
#include <WiFi.h>
#include <PubSubClient.h>
#include "img_converters.h"
#include "cam.h"
#include "secrets.h"
#include "telegram.h"

WiFiClient net;
PubSubClient mqtt(net);
String base;
bool snapRequested = false;
const int W = 80, H = 60;
uint8_t *small, *prevGray;
bool first = true;
unsigned long lastEvent = 0;

void onMessage(char *topic, byte *payload, unsigned int len) {
  String cmd;
  for (unsigned int i = 0; i < len; i++) cmd += (char)payload[i];
  cmd.trim();
  if (cmd.equalsIgnoreCase("snap")) snapRequested = true;   // ถ่ายในลูปหลัก ไม่ถ่ายใน callback
}

void connectMqtt() {
  String status = base + "/status";
  if (mqtt.connect(("s3cam-" + base.substring(5)).c_str(), status.c_str(), 0, true, "offline")) {
    mqtt.publish(status.c_str(), "online", true);
    mqtt.subscribe((base + "/cmd").c_str());
  } else {
    delay(3000);
  }
}

int motionPercent(camera_fb_t *fb) {
  if (!jpg2rgb565(fb->buf, fb->len, small, JPG_SCALE_8X)) return 0;
  int changed = 0;
  for (int i = 0; i < W * H; i++) {
    uint8_t g = (small[2 * i] + small[2 * i + 1]) / 2;
    if (!first && abs(g - prevGray[i]) > 20) changed++;
    prevGray[i] = g;
  }
  first = false;
  return changed * 100 / (W * H);
}

void setup() {
  Serial.begin(115200);
  if (!cameraBegin(PIXFORMAT_JPEG, FRAMESIZE_VGA, 12)) while (true) delay(1000);
  small = (uint8_t *)ps_malloc(W * H * 2);
  prevGray = (uint8_t *)ps_malloc(W * H);
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  while (WiFi.status() != WL_CONNECTED) delay(500);
  char chip[13];
  snprintf(chip, sizeof chip, "%012llx", (unsigned long long)ESP.getEfuseMac());
  base = String("bs4u/") + chip;
  Serial.println("topic: " + base + "/#");
  mqtt.setServer("broker.hivemq.com", 1883);
  mqtt.setCallback(onMessage);
}

void loop() {
  if (!mqtt.connected()) connectMqtt();
  mqtt.loop();
  camera_fb_t *fb = esp_camera_fb_get();
  if (!fb) return;
  int pct = motionPercent(fb);
  if (pct > 3 && millis() - lastEvent > 10000) {            // ส่งเหตุการณ์ไม่ถี่กว่าทุก 10 วินาที
    lastEvent = millis();
    char msg[48];
    snprintf(msg, sizeof msg, "{\"motion\":%d}", pct);
    mqtt.publish((base + "/event").c_str(), msg);
  }
  if (snapRequested) {
    snapRequested = false;
    bool ok = sendTelegramPhoto(fb, "ถ่ายตามคำสั่ง snap");
    mqtt.publish((base + "/snap").c_str(), ok ? "sent" : "failed");
  }
  esp_camera_fb_return(fb);
}
```

## ทดสอบ

1. เปิด https://www.hivemq.com/demos/websocket-client/ → Connect → Subscribe `bs4u/<รหัสชิป>/#`
2. เดินผ่านกล้อง — เห็นข้อความ `{"motion":..}` ใน `.../event`
3. Publish ข้อความ `snap` ไปที่ `.../cmd` — ภาพเข้า Telegram และ `.../snap` ตอบ `sent`
4. ถอดสาย USB — ราว 20 วินาทีต่อมา `.../status` เป็น `offline`

> ทำไมไม่ถ่ายภาพใน `onMessage()` เลย: callback ถูกเรียกจากภายใน `mqtt.loop()` ถ้าทำงานนาน (ส่งภาพหลายวินาที) การเชื่อมต่อ MQTT อาจหลุด จึงแค่ตั้งธงไว้ แล้วให้ลูปหลักเป็นคนถ่าย · `broker.hivemq.com` เป็น broker สาธารณะสำหรับเรียนเท่านั้น',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}]', '{"type": "choice", "question": "เมื่อได้รับคำสั่ง snap ทำไมโค้ดแค่ตั้งค่า snapRequested = true แทนการถ่ายและส่งภาพใน onMessage() ทันที", "options": ["เพราะ callback ห้ามใช้ตัวแปร", "งานที่ใช้เวลานานใน callback อาจทำให้การเชื่อมต่อ MQTT หลุด", "เพราะกล้องถ่ายได้เฉพาะใน setup()", "เพื่อประหยัดพื้นที่ microSD"], "answer": 1}', 20, 11, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 3), 4, 'camera-security', 'ความปลอดภัยและความเป็นส่วนตัวของกล้อง', 'ใส่รหัสผ่านให้หน้าเว็บกล้อง และรู้ว่าทำไมไม่ควรเปิดพอร์ตกล้องออกอินเทอร์เน็ต',
'กล้องที่ต่อเน็ตแล้วไม่มีรหัสผ่าน คืออุปกรณ์ที่ถูกแอบดูบ่อยที่สุดในโลก IoT — ก่อนติดตั้งจริงต้องปิดช่องโหว่พื้นฐาน

## 1. ใส่รหัสผ่านให้หน้าเว็บ (HTTP Basic Auth)

```cpp
#include <WiFi.h>
#include <WebServer.h>
#include "cam.h"
#include "secrets.h"

WebServer server(80);
const char *WEB_USER = "admin";
const char *WEB_PASS = "เปลี่ยนเป็นรหัสยาว ๆ";

bool allowed() {
  if (server.authenticate(WEB_USER, WEB_PASS)) return true;
  server.requestAuthentication(BASIC_AUTH, "S3 CAM", "ต้องเข้าสู่ระบบ");
  return false;
}

void handleCapture() {
  if (!allowed()) return;
  camera_fb_t *fb = esp_camera_fb_get();
  if (!fb) { server.send(503, "text/plain", "camera busy"); return; }
  server.send_P(200, "image/jpeg", (const char *)fb->buf, fb->len);
  esp_camera_fb_return(fb);
}

void setup() {
  Serial.begin(115200);
  if (!cameraBegin(PIXFORMAT_JPEG, FRAMESIZE_VGA, 12)) while (true) delay(1000);
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  while (WiFi.status() != WL_CONNECTED) delay(500);
  server.on("/capture", handleCapture);
  server.begin();
  Serial.printf("http://%s/capture\n", WiFi.localIP().toString().c_str());
}

void loop() {
  server.handleClient();
}
```

เปิด `/capture` แล้วเบราว์เซอร์จะถามชื่อผู้ใช้และรหัสผ่านก่อนแสดงภาพ

## 2. ข้อจำกัดของ Basic Auth

รหัสผ่านถูกส่งแบบ **ไม่เข้ารหัส** ผ่าน HTTP — คนที่ดักฟังใน Wi-Fi เดียวกันอ่านได้ จึงใช้กันคนในบ้านเปิดเล่นได้ แต่ **ไม่พอ** สำหรับเปิดออกอินเทอร์เน็ต

## 3. กฎทองของกล้อง IoT

| ควรทำ | ไม่ควรทำ |
|---|---|
| ใช้ในวง Wi-Fi บ้าน ดูจากนอกบ้านผ่าน Telegram หรือ MQTT (กล้องเชื่อมต่อออกไปเอง) | เปิด port forwarding ที่เราเตอร์ให้คนนอกเข้าถึงกล้องตรง ๆ |
| ตั้งรหัสผ่านยาวและไม่ซ้ำกับที่อื่น | ใช้รหัสเริ่มต้น เช่น admin/admin |
| เก็บ token และรหัสใน `secrets.h` แยกจากโค้ดที่แชร์ | โพสต์โค้ดที่มี token ในหน้าผลงาน |
| ติดป้ายแจ้งว่ามีกล้อง และหันกล้องเฉพาะพื้นที่ของตัวเอง | หันกล้องเข้าบ้านเพื่อนบ้านหรือที่สาธารณะ |

> ภาพใบหน้าและทะเบียนรถเป็น **ข้อมูลส่วนบุคคล** ตาม พ.ร.บ.คุ้มครองข้อมูลส่วนบุคคล (PDPA) — ถ้าติดกล้องในร้านหรือที่ทำงาน ต้องแจ้งผู้ที่ถูกบันทึกและเก็บภาพเท่าที่จำเป็น',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}]', '{"type": "choice", "question": "วิธีใดปลอดภัยที่สุดสำหรับดูภาพกล้องจากนอกบ้าน", "options": ["เปิด port forwarding ที่เราเตอร์ไปยังกล้อง", "ให้กล้องส่งภาพออกไปเอง เช่น ผ่าน Telegram หรือ MQTT", "ปิดรหัสผ่าน Wi-Fi บ้าน", "ใช้ Basic Auth ผ่าน HTTP ข้ามอินเทอร์เน็ต"], "answer": 1}', 20, 12, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 3), 5, 'level-3-boss', 'ภารกิจบอส: กล้องกริ่งประตู', 'กดกริ่งแล้วถ่ายภาพส่ง Telegram แจ้ง MQTT ไฟจราจรบอกสถานะ และต่อเน็ตใหม่เองเมื่อหลุด',
'สร้างกริ่งประตูอัจฉริยะ — แขกกดปุ่ม เจ้าของบ้านได้ภาพหน้าประตูบนมือถือทันทีไม่ว่าอยู่ที่ไหน

- กดสวิตช์ (กริ่ง) → ไฟ **เหลือง** ระหว่างส่ง → ภาพเข้า Telegram พร้อมเวลา → ไฟ **เขียว** กะพริบ 3 ครั้ง (ส่งสำเร็จ) หรือ **แดง** (ไม่สำเร็จ)
- ส่งเหตุการณ์ `ring` เข้า MQTT `.../event` · สถานะ online/offline ด้วย Last Will
- กันกดรัว: ส่งได้ไม่ถี่กว่าทุก 10 วินาที
- Wi-Fi หรือ MQTT หลุด → ต่อใหม่เองโดยไม่ค้าง (ไฟแดงค้างระหว่างไม่มีเน็ต)

## ต่อสาย

ไฟจราจร R → GPIO21 · Y → GPIO47 · G → GPIO14 · GND → GND
สวิตช์ชน (KS0021) S → **GPIO42** · V → 3V3 · G → GND

## โค้ด (แท็บ cam.h, secrets.h และ telegram.h)

```cpp
#include <WiFi.h>
#include <PubSubClient.h>
#include <time.h>
#include "cam.h"
#include "secrets.h"
#include "telegram.h"

const int RED = 21, YELLOW = 47, GREEN = 14, BELL = 42;
WiFiClient net;
PubSubClient mqtt(net);
String base;
unsigned long lastRing = 0, lastTry = 0;

void lights(bool r, bool y, bool g) {
  digitalWrite(RED, r); digitalWrite(YELLOW, y); digitalWrite(GREEN, g);
}

void keepConnected() {                           // ไม่บล็อก — ลองใหม่ทุก 5 วินาที
  if (millis() - lastTry < 5000) return;
  lastTry = millis();
  if (WiFi.status() != WL_CONNECTED) { WiFi.reconnect(); return; }
  if (!mqtt.connected()) {
    String status = base + "/status";
    if (mqtt.connect(("bell-" + base.substring(5)).c_str(), status.c_str(), 0, true, "offline"))
      mqtt.publish(status.c_str(), "online", true);
  }
}

void ring() {
  lights(0, 1, 0);
  for (int i = 0; i < 2; i++) esp_camera_fb_return(esp_camera_fb_get());   // ทิ้งเฟรมเก่า ได้ภาพ ณ ตอนกด
  camera_fb_t *fb = esp_camera_fb_get();
  bool ok = false;
  if (fb) {
    struct tm t;
    char when[32] = "";
    if (getLocalTime(&t, 10)) strftime(when, sizeof when, " เวลา %H:%M:%S", &t);
    ok = WiFi.status() == WL_CONNECTED && sendTelegramPhoto(fb, String("มีคนกดกริ่ง") + when);
    esp_camera_fb_return(fb);
  }
  if (mqtt.connected()) mqtt.publish((base + "/event").c_str(), ok ? "ring" : "ring-failed");
  for (int i = 0; i < 3; i++) {
    lights(!ok, 0, ok); delay(200);
    lights(0, 0, 0); delay(200);
  }
}

void setup() {
  Serial.begin(115200);
  pinMode(RED, OUTPUT); pinMode(YELLOW, OUTPUT); pinMode(GREEN, OUTPUT);
  pinMode(BELL, INPUT_PULLUP);
  if (!cameraBegin(PIXFORMAT_JPEG, FRAMESIZE_VGA, 10)) while (true) delay(1000);
  char chip[13];
  snprintf(chip, sizeof chip, "%012llx", (unsigned long long)ESP.getEfuseMac());
  base = String("bs4u/") + chip;
  WiFi.mode(WIFI_STA);
  WiFi.setAutoReconnect(true);
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  configTzTime("ICT-7", "pool.ntp.org");
  mqtt.setServer("broker.hivemq.com", 1883);
}

void loop() {
  keepConnected();
  if (mqtt.connected()) mqtt.loop();
  bool online = WiFi.status() == WL_CONNECTED;
  if (digitalRead(BELL) == LOW && millis() - lastRing > 10000) {
    lastRing = millis();
    ring();
  }
  lights(!online, 0, online);                    // ปกติ: เขียว = พร้อม · แดง = ไม่มีเน็ต
  delay(20);
}
```

## ทดสอบให้ผ่าน

1. กดสวิตช์ — ภายในไม่กี่วินาทีภาพหน้ากล้องพร้อมเวลาเข้า Telegram และไฟเขียวกะพริบ
2. กดรัว ๆ — ส่งแค่ครั้งแรก จนกว่าจะครบ 10 วินาที
3. ปิดเราเตอร์ — ไฟแดงค้าง · เปิดใหม่ — กลับเป็นเขียวเองและกดกริ่งได้ตามปกติ

> ถ้ากดแล้วไม่มีอะไรเกิดขึ้น ให้พิมพ์ `digitalRead(BELL)` ใน Serial Monitor — โมดูลบางล็อตให้สัญญาณกลับด้าน (กด = HIGH) ให้เปลี่ยน `LOW` เป็น `HIGH` ในเงื่อนไข',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}, {"name": "Keyestudio Collision Sensor Module (KS0021)", "slug": "keyestudio-ks0021"}]', '{"type": "choice", "question": "ถ้าแขกกดกริ่ง 5 ครั้งภายใน 3 วินาที เจ้าของบ้านจะได้ภาพใน Telegram กี่ภาพ", "options": ["1 ภาพ", "3 ภาพ", "5 ภาพ", "ไม่ได้เลย"], "answer": 0}', 30, 23, 35, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 4), 1, 'color-tracking', 'ติดตามวัตถุด้วยสี', 'หาพิกเซลสีเป้าหมาย คำนวณจุดศูนย์กลาง แล้วบอกว่าวัตถุอยู่ซ้าย กลาง หรือขวา',
'ก่อนใช้โมเดล AI ลองงาน Computer Vision แบบคลาสสิกที่เร็วและเข้าใจง่าย: **ติดตามวัตถุด้วยสี** — ใช้ในหุ่นยนต์เก็บลูกบอล เครื่องคัดแยกผลไม้ หรือกล้องหันตามวัตถุ

## หลักการ

1. ถอดรหัสภาพแบบย่อเป็น 80×60 (เหมือนภารกิจตรวจจับการเคลื่อนไหว)
2. ทุกพิกเซลแยกค่า **แดง เขียว น้ำเงิน**
3. นับพิกเซลที่ "แดงเด่น" (แดงมากกว่าเขียวและน้ำเงินชัดเจน) และหาตำแหน่งเฉลี่ย = **จุดศูนย์กลางของวัตถุ**
4. จุดศูนย์กลางอยู่ช่วงซ้าย/กลาง/ขวาของภาพ → สั่งไฟจราจรดวงที่ตรงกัน

## โค้ด (แท็บ cam.h)

```cpp
#include "cam.h"
#include "img_converters.h"

const int RED = 21, YELLOW = 47, GREEN = 14;     // ไฟแดง = ซ้าย, เหลือง = กลาง, เขียว = ขวา
const int W = 80, H = 60;
bool SWAP_BYTES = true;                          // ถ้าสีออกมาเพี้ยน (แดงกลายเป็นน้ำเงิน) ให้เปลี่ยนเป็น false
uint8_t *small;

void rgbAt(int i, int &r, int &g, int &b) {      // แยกสีจาก RGB565 (5 บิตแดง 6 บิตเขียว 5 บิตน้ำเงิน)
  uint16_t p = SWAP_BYTES ? (small[2 * i] << 8) | small[2 * i + 1] : (small[2 * i + 1] << 8) | small[2 * i];
  r = ((p >> 11) & 0x1F) << 3;
  g = ((p >> 5) & 0x3F) << 2;
  b = (p & 0x1F) << 3;
}

void setup() {
  Serial.begin(115200);
  pinMode(RED, OUTPUT); pinMode(YELLOW, OUTPUT); pinMode(GREEN, OUTPUT);
  if (!cameraBegin(PIXFORMAT_JPEG, FRAMESIZE_VGA, 12)) while (true) delay(1000);
  small = (uint8_t *)ps_malloc(W * H * 2);
}

void loop() {
  camera_fb_t *fb = esp_camera_fb_get();
  if (!fb) return;
  bool ok = jpg2rgb565(fb->buf, fb->len, small, JPG_SCALE_8X);
  esp_camera_fb_return(fb);
  if (!ok) return;

  long sumX = 0, sumY = 0;
  int count = 0;
  for (int y = 0; y < H; y++) {
    for (int x = 0; x < W; x++) {
      int r, g, b;
      rgbAt(y * W + x, r, g, b);
      if (r > 120 && r > g + 50 && r > b + 50) { sumX += x; sumY += y; count++; }
    }
  }
  int cr, cg, cb;
  rgbAt((H / 2) * W + W / 2, cr, cg, cb);         // สีพิกเซลกลางภาพ ใช้ตรวจการตั้งค่า SWAP_BYTES
  if (count > 40) {                               // อย่างน้อย 40 พิกเซล (ราว 1% ของภาพ) จึงนับว่าเจอ
    int cx = sumX / count;
    digitalWrite(RED, cx < W / 3);
    digitalWrite(YELLOW, cx >= W / 3 && cx < W * 2 / 3);
    digitalWrite(GREEN, cx >= W * 2 / 3);
    Serial.printf("เจอวัตถุสีแดง %d พิกเซล ศูนย์กลาง (%d, %d)  | กลางภาพ RGB=%d,%d,%d\n", count, cx, (int)(sumY / count), cr, cg, cb);
  } else {
    digitalWrite(RED, LOW); digitalWrite(YELLOW, LOW); digitalWrite(GREEN, LOW);
    Serial.printf("ไม่เจอ  | กลางภาพ RGB=%d,%d,%d\n", cr, cg, cb);
  }
  delay(100);
}
```

## ปรับเทียบก่อนใช้

1. ถือวัตถุสีแดงสด (ฝาขวด ลูกบอล) ไว้ **กลางภาพ** แล้วดูค่า `กลางภาพ RGB` — ตัวเลขแรก (แดง) ควรสูงที่สุด
2. ถ้าตัวเลขสุดท้าย (น้ำเงิน) สูงแทน แปลว่าลำดับไบต์กลับกัน → เปลี่ยน `SWAP_BYTES` เป็น `false` แล้วอัปโหลดใหม่
3. เลื่อนวัตถุไปซ้าย กลาง ขวา — ไฟเปลี่ยนตาม (ภาพจากกล้องอาจกลับซ้ายขวาเหมือนกระจก ใช้ `set_hmirror` ปรับได้)

## ข้อจำกัด

สีเปลี่ยนตามแสง — ใต้หลอดไฟสีส้มหรือที่มืด เกณฑ์ `120` และ `50` อาจต้องปรับ · วิธีที่ทนทานกว่าคือแปลงเป็นระบบสี **HSV** แล้วเลือกช่วงค่า Hue หรือใช้โมเดล AI ที่เรียนรู้รูปร่างวัตถุ (ภารกิจถัดไป)',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}]', '{"type": "value", "question": "ภาพกว้าง 80 พิกเซล ถ้าจุดศูนย์กลางวัตถุอยู่ที่ x = 60 ไฟดวงใดติด (ตอบ แดง / เหลือง / เขียว)", "placeholder": "สีของไฟ", "accept": ["เขียว", "green", "ไฟเขียว"]}', 20, 27, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 4), 2, 'dataset-collect', 'เก็บชุดข้อมูลภาพสำหรับฝึก AI', 'หน้าเว็บกดถ่ายพร้อมป้ายกำกับ บันทึกภาพแยกโฟลเดอร์ลง microSD',
'โมเดล AI เรียนรู้จาก **ตัวอย่าง** — ถ้าอยากให้กล้องแยก "แอปเปิล" กับ "ส้ม" ต้องมีภาพแต่ละชนิดหลายสิบถึงหลายร้อยภาพ ถ่ายจาก **กล้องตัวเดียวกับที่จะใช้งานจริง** (แสง มุม และคุณภาพภาพเหมือนกัน โมเดลจึงแม่นที่สุด)

ภารกิจนี้ทำหน้าเว็บที่กดปุ่มป้ายกำกับแล้วบันทึกภาพลงโฟลเดอร์ตามชื่อป้าย

## โค้ด (แท็บ cam.h และ secrets.h)

```cpp
#include <WiFi.h>
#include <WebServer.h>
#include <ESPmDNS.h>
#include "FS.h"
#include "SD_MMC.h"
#include "cam.h"
#include "secrets.h"

WebServer server(80);
const char *LABELS[] = {"apple", "orange", "background"};   // แก้เป็นชนิดวัตถุของคุณ
const int NLABEL = 3;
int counts[NLABEL];

int countFiles(const char *dir) {
  int n = 0;
  File d = SD_MMC.open(dir);
  for (File f = d.openNextFile(); f; f = d.openNextFile()) n++;
  return n;
}

void handleIndex() {
  String html = "<!doctype html><meta charset=''utf-8''><meta name=''viewport'' content=''width=device-width''>"
                "<style>body{font-family:sans-serif;text-align:center}img{max-width:100%;border-radius:10px}"
                "a{display:inline-block;margin:.4em;padding:.8em 1.2em;background:#2563eb;color:#fff;"
                "border-radius:10px;text-decoration:none}</style><h2>เก็บชุดข้อมูล</h2>"
                "<img src=''/preview?t=" + String(millis()) + "''><p>";
  for (int i = 0; i < NLABEL; i++)
    html += "<a href=''/shot?l=" + String(i) + "''>" + LABELS[i] + " (" + counts[i] + ")</a>";
  server.send(200, "text/html; charset=utf-8", html + "</p>");
}

void handlePreview() {
  camera_fb_t *fb = esp_camera_fb_get();
  if (!fb) { server.send(503); return; }
  server.send_P(200, "image/jpeg", (const char *)fb->buf, fb->len);
  esp_camera_fb_return(fb);
}

void handleShot() {
  int l = server.arg("l").toInt();
  if (l >= 0 && l < NLABEL) {
    camera_fb_t *fb = esp_camera_fb_get();
    if (fb) {
      char path[48];
      snprintf(path, sizeof path, "/dataset/%s/%s_%04d.jpg", LABELS[l], LABELS[l], counts[l] + 1);
      File f = SD_MMC.open(path, FILE_WRITE);
      if (f) { f.write(fb->buf, fb->len); f.close(); counts[l]++; }
      esp_camera_fb_return(fb);
    }
  }
  server.sendHeader("Location", "/");
  server.send(303);
}

void setup() {
  Serial.begin(115200);
  if (!cameraBegin(PIXFORMAT_JPEG, FRAMESIZE_QVGA, 10)) while (true) delay(1000);   // 320x240 เหมาะกับฝึกโมเดล
  SD_MMC.setPins(39, 38, 40);
  if (!SD_MMC.begin("/sdcard", true)) { Serial.println("ไม่พบ microSD"); while (true) delay(1000); }
  SD_MMC.mkdir("/dataset");
  for (int i = 0; i < NLABEL; i++) {
    String dir = String("/dataset/") + LABELS[i];
    SD_MMC.mkdir(dir);
    counts[i] = countFiles(dir.c_str());
  }
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  while (WiFi.status() != WL_CONNECTED) delay(500);
  MDNS.begin("s3cam");
  server.on("/", handleIndex);
  server.on("/preview", handlePreview);
  server.on("/shot", handleShot);
  server.begin();
  Serial.printf("เปิด http://s3cam.local หรือ http://%s\n", WiFi.localIP().toString().c_str());
}

void loop() {
  server.handleClient();
}
```

## วิธีเก็บข้อมูลให้ได้โมเดลที่ดี

- อย่างน้อย **50 ภาพต่อป้าย** (ยิ่งมากยิ่งดี) และจำนวนแต่ละป้ายใกล้เคียงกัน
- เปลี่ยนมุม ระยะ ตำแหน่งในภาพ และพื้นหลังบ้าง — ถ้าถ่ายแอปเปิลบนโต๊ะขาวอย่างเดียว โมเดลอาจจำ "โต๊ะขาว" แทนแอปเปิล
- เก็บป้าย **background** (ไม่มีวัตถุ) ด้วย โมเดลจะได้ตอบว่า "ไม่มีอะไร" ได้
- ถ่ายในสภาพแสงเดียวกับที่จะใช้งานจริง

เมื่อเก็บครบ ถอดการ์ดไปคัดลอกโฟลเดอร์ `dataset` ลงคอมพิวเตอร์ — ใช้ในภารกิจถัดไป',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}]', '{"type": "choice", "question": "ทำไมควรเก็บภาพป้าย background (ไม่มีวัตถุ) ไว้ในชุดข้อมูลด้วย", "options": ["เพื่อให้ไฟล์ครบจำนวน", "เพื่อให้โมเดลเรียนรู้ที่จะตอบว่าไม่มีวัตถุในภาพ", "เพราะ Edge Impulse บังคับ", "เพื่อทดสอบการ์ด microSD"], "answer": 1}', 20, 27, 30, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 4), 3, 'edge-impulse', 'ฝึกโมเดล AI ด้วย Edge Impulse แล้วรันบนบอร์ด', 'อัปโหลดชุดข้อมูล ฝึกโมเดลจำแนกภาพขนาดเล็ก ส่งออกเป็นไลบรารี Arduino และรันบน ESP32-S3',
'**Edge Impulse** เป็นบริการฝึกโมเดล AI สำหรับอุปกรณ์ขนาดเล็ก (บัญชีส่วนตัวใช้ฟรี) — อัปโหลดภาพ ฝึกบนคลาวด์ แล้วได้ไลบรารี Arduino ที่ **รันบน ESP32-S3 เองโดยไม่ต้องต่อเน็ต** คำสั่งเวกเตอร์ของ ESP32-S3 และ PSRAM 8 MB ช่วยให้รันได้เร็วพอใช้งาน

> หน้าเว็บของ Edge Impulse ปรับเปลี่ยนบ่อย ชื่อเมนูอาจต่างจากที่เขียนเล็กน้อย แต่ขั้นตอนหลักเหมือนเดิม

## 1. สร้างโปรเจกต์และอัปโหลดข้อมูล

1. สมัครที่ https://studio.edgeimpulse.com แล้วสร้างโปรเจกต์ใหม่ เลือกประเภท **Images** → **Classify a single object** (จำแนกภาพ)
2. เมนู **Data acquisition** → **Upload data** → เลือกไฟล์ทั้งหมดในโฟลเดอร์ `dataset/apple` ตั้ง label เป็น `apple` → ทำซ้ำกับป้ายอื่น
3. ให้ระบบแบ่งข้อมูลเป็น **Training / Test** อัตโนมัติ (ราว 80/20)

## 2. ออกแบบและฝึกโมเดล

1. **Impulse design** → ขนาดภาพ **96×96** · Processing block: **Image** · Learning block: **Transfer Learning (Images)**
2. หน้า **Image** → Color depth **RGB** → Generate features
3. หน้า **Transfer learning** → เลือกโมเดลเล็กสุดตระกูล **MobileNetV2 96x96 0.35** → **Start training**
4. ดู **Accuracy** และ **Confusion matrix** — ถ้าแยกบางป้ายสับสนกันมาก ให้กลับไปเก็บภาพเพิ่ม

## 3. ทดสอบกับข้อมูลที่โมเดลไม่เคยเห็น

เมนู **Model testing** → Classify all — ความแม่นยำบนชุดทดสอบคือตัวเลขที่ใกล้เคียงการใช้งานจริงที่สุด

## 4. ส่งออกและรันบนบอร์ด

1. **Deployment** → เลือก **Arduino library** → Build → ได้ไฟล์ `.zip`
2. Arduino IDE → **Sketch → Include Library → Add .ZIP Library…** เลือกไฟล์นั้น
3. **File → Examples → <ชื่อโปรเจกต์>_inferencing → esp32 → esp32_camera**
4. ตัวอย่างนั้นตั้งขากล้องไว้สำหรับบอร์ดอื่น — แก้การตั้งค่าขาให้ตรงกับ MB0184 ตามนี้ (ค่าเดียวกับ `cam.h`)

| ขา | GPIO | | ขา | GPIO |
|---|---|---|---|---|
| PWDN | −1 | | Y9 / D7 | 16 |
| RESET | −1 | | Y8 / D6 | 17 |
| XCLK | 15 | | Y7 / D5 | 18 |
| SIOD (SDA) | 4 | | Y6 / D4 | 12 |
| SIOC (SCL) | 5 | | Y5 / D3 | 10 |
| VSYNC | 6 | | Y4 / D2 | 8 |
| HREF | 7 | | Y3 / D1 | 9 |
| PCLK | 13 | | Y2 / D0 | 11 |

5. ตั้งเมนู Tools แบบเดิม (OPI PSRAM, 16MB) แล้วอัปโหลด — Serial Monitor จะแสดงความน่าจะเป็นของแต่ละป้ายทุกครั้งที่จำแนก เช่น `apple: 0.92  orange: 0.05  background: 0.03`

## เข้าใจตัวเลข

- ค่าแต่ละป้ายคือ **ความมั่นใจ** (รวมกันได้ 1.0) — งานจริงมักตั้งเกณฑ์ เช่น ต้องมั่นใจเกิน 0.8 จึงสั่งงาน
- **Transfer learning** = นำโมเดลที่เรียนรู้ภาพทั่วไปมาแล้วล้านภาพ มาสอนต่อเฉพาะป้ายของเรา จึงใช้ข้อมูลไม่กี่ร้อยภาพก็แม่นได้
- โมเดลรู้จัก **เฉพาะป้ายที่สอน** — ถ้ายื่นกล้วยให้ดู มันจะตอบป้ายที่ใกล้เคียงที่สุดเสมอ จึงต้องมีป้าย background และเกณฑ์ความมั่นใจ',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}]', '{"type": "choice", "question": "Transfer learning ช่วยให้ฝึกโมเดลด้วยภาพไม่กี่ร้อยภาพได้อย่างไร", "options": ["ดาวน์โหลดภาพจากอินเทอร์เน็ตให้เพิ่มเอง", "เริ่มจากโมเดลที่เรียนรู้ภาพทั่วไปมาแล้ว แล้วสอนต่อเฉพาะป้ายของเรา", "ลดความละเอียดภาพให้เหลือ 1 พิกเซล", "ไม่ต้องฝึกเลย"], "answer": 1}', 20, 27, 45, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'esp32-s3-cam') AND order_index = 4), 4, 'smart-sorter-boss', 'ภารกิจบอส: กล้องคัดแยกอัจฉริยะ', 'ตรวจจับวัตถุสีเป้าหมาย นับจำนวน บันทึกภาพ ส่งสรุปเข้า MQTT และแจ้ง Telegram — พร้อมจุดต่อโมเดล AI',
'ภารกิจสุดท้าย — สร้างสถานีกล้องที่ใช้ในสายพานคัดแยกหรือจุดตรวจสินค้าได้จริง

- ตรวจจับวัตถุเป้าหมายในกรอบภาพ (เริ่มจากสีแดงด้วยวิธีภารกิจติดตามสี)
- **นับ** เมื่อวัตถุใหม่เข้ามา (เจอ → หายไป → เจอใหม่ = นับเพิ่ม 1) ไฟเหลืองติดขณะเห็นวัตถุ
- ทุกชิ้นที่นับ: บันทึกภาพลง `/sorted/` และส่งยอดสะสมเข้า MQTT `.../count` (retain)
- ครบทุก 10 ชิ้น: ส่งภาพล่าสุดพร้อมยอดเข้า Telegram
- ไฟเขียว = ออนไลน์ · ไฟแดง = ไม่มีเน็ต (ยังนับและบันทึกลงการ์ดต่อได้)
- มีฟังก์ชัน `isTarget()` จุดเดียวสำหรับเปลี่ยนไปใช้ผลจากโมเดล Edge Impulse

## ต่อสาย

ไฟจราจร R → GPIO21 · Y → GPIO47 · G → GPIO14 · GND → GND · ใส่ microSD

## โค้ด (แท็บ cam.h, secrets.h และ telegram.h)

```cpp
#include <WiFi.h>
#include <PubSubClient.h>
#include "FS.h"
#include "SD_MMC.h"
#include "img_converters.h"
#include "cam.h"
#include "secrets.h"
#include "telegram.h"

const int RED = 21, YELLOW = 47, GREEN = 14;
const int W = 80, H = 60;
bool SWAP_BYTES = true;                          // ค่าที่ปรับเทียบไว้ในภารกิจติดตามสี
uint8_t *small;
WiFiClient net;
PubSubClient mqtt(net);
String base;
int total = 0, seenFrames = 0, goneFrames = 0;
bool present = false;
unsigned long lastTry = 0;

bool isTarget(camera_fb_t *fb) {                 // ← เปลี่ยนเป็นผลจากโมเดล AI ได้ที่นี่ (เช่น ความมั่นใจ > 0.8)
  if (!jpg2rgb565(fb->buf, fb->len, small, JPG_SCALE_8X)) return false;
  int count = 0;
  for (int i = 0; i < W * H; i++) {
    uint16_t p = SWAP_BYTES ? (small[2 * i] << 8) | small[2 * i + 1] : (small[2 * i + 1] << 8) | small[2 * i];
    int r = ((p >> 11) & 0x1F) << 3, g = ((p >> 5) & 0x3F) << 2, b = (p & 0x1F) << 3;
    if (r > 120 && r > g + 50 && r > b + 50) count++;
  }
  return count > W * H * 3 / 100;                // วัตถุกินพื้นที่เกิน 3% ของภาพ
}

void keepConnected() {
  if (millis() - lastTry < 5000) return;
  lastTry = millis();
  if (WiFi.status() != WL_CONNECTED) { WiFi.reconnect(); return; }
  if (!mqtt.connected()) {
    String status = base + "/status";
    if (mqtt.connect(("sorter-" + base.substring(5)).c_str(), status.c_str(), 0, true, "offline"))
      mqtt.publish(status.c_str(), "online", true);
  }
}

void onNewItem(camera_fb_t *fb) {
  total++;
  char path[40];
  snprintf(path, sizeof path, "/sorted/item_%05d.jpg", total);
  File f = SD_MMC.open(path, FILE_WRITE);
  if (f) { f.write(fb->buf, fb->len); f.close(); }
  Serial.printf("นับได้ %d ชิ้น (%s)\n", total, path);
  if (mqtt.connected()) mqtt.publish((base + "/count").c_str(), String(total).c_str(), true);
  if (total % 10 == 0 && WiFi.status() == WL_CONNECTED)
    sendTelegramPhoto(fb, "คัดแยกครบ " + String(total) + " ชิ้นแล้ว");
}

void setup() {
  Serial.begin(115200);
  pinMode(RED, OUTPUT); pinMode(YELLOW, OUTPUT); pinMode(GREEN, OUTPUT);
  if (!cameraBegin(PIXFORMAT_JPEG, FRAMESIZE_VGA, 12)) while (true) delay(1000);
  small = (uint8_t *)ps_malloc(W * H * 2);
  SD_MMC.setPins(39, 38, 40);
  if (SD_MMC.begin("/sdcard", true)) SD_MMC.mkdir("/sorted");
  else Serial.println("ไม่พบ microSD — นับต่อได้แต่ไม่บันทึกภาพ");
  char chip[13];
  snprintf(chip, sizeof chip, "%012llx", (unsigned long long)ESP.getEfuseMac());
  base = String("bs4u/") + chip;
  Serial.println("topic: " + base + "/#");
  WiFi.mode(WIFI_STA);
  WiFi.setAutoReconnect(true);
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  mqtt.setServer("broker.hivemq.com", 1883);
}

void loop() {
  keepConnected();
  if (mqtt.connected()) mqtt.loop();
  camera_fb_t *fb = esp_camera_fb_get();
  if (!fb) return;
  bool seen = isTarget(fb);
  // ต้องเห็นติดกัน 2 เฟรมจึงนับว่าเข้ามา และหายไป 3 เฟรมจึงนับว่าออกไป — กันนับซ้ำจากภาพกระพริบ
  seenFrames = seen ? seenFrames + 1 : 0;
  goneFrames = seen ? 0 : goneFrames + 1;
  if (!present && seenFrames >= 2) { present = true; onNewItem(fb); }
  if (present && goneFrames >= 3) present = false;
  esp_camera_fb_return(fb);

  bool online = mqtt.connected();
  digitalWrite(YELLOW, present);
  digitalWrite(GREEN, online && !present);
  digitalWrite(RED, !online && !present);
}
```

## ทดสอบให้ผ่าน

1. ส่งวัตถุสีแดงผ่านหน้ากล้องทีละชิ้น 3 ชิ้น — Serial Monitor นับ 1, 2, 3 และ `.../count` บน MQTT ตรงกัน
2. ถือวัตถุค้างไว้หน้ากล้อง — ต้อง **ไม่นับเพิ่ม** จนกว่าจะนำออกแล้วส่งเข้ามาใหม่
3. นับครบ 10 ชิ้น — ได้ภาพพร้อมยอดใน Telegram
4. (ท้าทาย) นำโมเดลจากภารกิจ Edge Impulse มาแทนเนื้อในฟังก์ชัน `isTarget()` ให้นับเฉพาะชนิดวัตถุที่ต้องการ

## ทำไมต้องนับ "เข้ามาใหม่"

ถ้านับทุกเฟรมที่เห็นวัตถุ ชิ้นเดียวที่ค้างหน้ากล้อง 2 วินาทีจะนับได้หลายสิบครั้ง — การจำสถานะ **มี/ไม่มี** และนับเฉพาะตอนเปลี่ยนจากไม่มีเป็นมี เป็นหลักเดียวกับเซนเซอร์นับคนเข้าออกประตูทั่วไป

ผ่านภารกิจนี้แล้วคุณพิชิตแล็บ ESP32-S3 CAM 🎉 รับโบนัสพิชิตแล็บ — ถ่ายคลิปสถานีคัดแยกของคุณ แล้วโพสต์ในหน้าผลงานได้เลย',
   '[{"name": "Keyestudio ESP32-S3 CAM WROOM-1-N16R8 (MB0184)", "slug": "keyestudio-mb0184"}, {"name": "Keyestudio LED Traffic Light Module (KS6008)", "slug": "keyestudio-ks6008"}]', '{"type": "choice", "question": "ถ้าวัตถุชิ้นเดียวค้างอยู่หน้ากล้อง 5 วินาที โค้ดบอสจะนับเพิ่มกี่ชิ้น", "options": ["0 ชิ้น", "1 ชิ้น", "ประมาณ 50 ชิ้น", "นับทุกเฟรม"], "answer": 1}', 40, 55, 45, 'published');
