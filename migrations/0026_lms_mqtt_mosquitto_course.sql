-- LMS — แล็บ MQTT & Mosquitto: สื่อสารระหว่างบอร์ดกับคอมพิวเตอร์ → TERRA (slug mqtt-mosquitto) · 19 ภารกิจ · เหรียญ 300 · XP 420
-- เล่นฟรีทุกด่าน (is_free = 1 ทุกด่าน, products_json ว่าง) แต่ kind = 'product' จึงได้ทั้งเหรียญและ XP ตามที่เจ้าของสั่ง 13 ธ.ค. 2569
-- ใช้บอร์ด Wi-Fi รุ่นใดก็ได้ในร้าน (MicroPython / Arduino / Python) · บอสสุดท้ายส่งข้อมูลขึ้น terra.bs4u-tech.com (POST /api/ingest, X-API-Key, ≤20 ครั้ง/นาที)
-- สร้างจาก scratchpad gen_0026.py · apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0026_lms_mqtt_mosquitto_course.sql

INSERT INTO lms_courses (slug, title, board, summary, products_json, completion_coins, completion_xp, sort_order, status, kind, experiment_coin_rate) VALUES
  ('mqtt-mosquitto', 'MQTT & Mosquitto — บอร์ดคุยกับคอมพิวเตอร์ สู่แดชบอร์ด TERRA', 'บอร์ด Wi-Fi รุ่นใดก็ได้ในร้าน',
   'ติดตั้ง Mosquitto บนคอมพิวเตอร์ ให้บอร์ดส่งข้อมูลและรับคำสั่งผ่าน MQTT เขียน bridge ส่งต่อขึ้นแดชบอร์ด TERRA — เล่นฟรีทุกด่าน ได้ทั้ง XP และเหรียญ',
   '[]', 45, 200, 7, 'published', 'product', 0.2);

INSERT INTO lms_levels (course_id, order_index, title, summary, is_free) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), 1, 'ด่าน 1 — MQTT และ Mosquitto บนคอมพิวเตอร์', 'เข้าใจ publish/subscribe ติดตั้ง Mosquitto ทดลอง topic, QoS, retain, Last Will และเปิด broker ให้อุปกรณ์ในวง Wi-Fi ใช้ได้อย่างปลอดภัย', 1),
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), 2, 'ด่าน 2 — บอร์ดคุยกับคอมพิวเตอร์', 'ให้บอร์ดใดก็ได้ในร้านส่งค่าขึ้น Mosquitto รับคำสั่งกลับ และเขียนโปรแกรมฝั่งคอมพิวเตอร์ด้วย Python', 1),
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), 3, 'ด่าน 3 — สะพานสู่คลาวด์ TERRA', 'สร้างอุปกรณ์บน terra.bs4u-tech.com ส่งข้อมูลทดสอบ เขียน bridge ส่งต่อจาก Mosquitto ขึ้น TERRA ให้ทนเน็ตหลุด และตั้งแจ้งเตือน', 1),
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), 4, 'ด่าน 4 — โปรเจกต์จริง: ระบบ IoT ครบวงจร', 'ล็อก broker ด้วยรหัสผ่านและ ACL รองรับหลายบอร์ด ออกแบบข้อมูลให้กราฟสวย และพิสูจน์ระบบด้วยแดชบอร์ดบน TERRA', 1);

INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 1), 1, 'what-is-mqtt', 'MQTT คืออะไร ทำไมงาน IoT ถึงใช้', 'Broker, Topic, Publish/Subscribe และเทียบกับ HTTP',
'**MQTT** (Message Queuing Telemetry Transport) คือโปรโตคอลส่งข้อความขนาดเล็กที่ออกแบบมาสำหรับอุปกรณ์ที่ทรัพยากรน้อยและเครือข่ายไม่เสถียร — ใช้ในบ้านอัจฉริยะ โรงงาน รถยนต์ ไปจนถึงแอปแชต

## แนวคิด Publish / Subscribe

```
บอร์ด A ──publish──▶ bs4u/board1/telemetry ─┐
บอร์ด B ──publish──▶ bs4u/board2/telemetry ─┤
มือถือ  ──publish──▶ bs4u/board1/cmd ───────┤
                                            ▼
                                 ┌────────────────────┐
                                 │ Broker (Mosquitto) │
                                 └────────────────────┘
                                            │ ส่งต่อให้ผู้ที่ subscribe
            ┌───────────────────────────────┼──────────────────────┐
            ▼                               ▼                      ▼
   คอมพิวเตอร์ (bs4u/#)        มือถือ (bs4u/board1/#)     บอร์ด A (bs4u/board1/cmd)
```

| คำ | ความหมาย |
|---|---|
| **Broker** | เซิร์ฟเวอร์กลางรับ-ส่งต่อข้อความ — แล็บนี้ใช้ **Mosquitto** ติดตั้งบนคอมพิวเตอร์ของคุณ |
| **Client** | ทุกอุปกรณ์ที่ต่อ broker (บอร์ด คอมพิวเตอร์ มือถือ) |
| **Topic** | ชื่อช่องข้อความแบบลำดับชั้น เช่น `bs4u/board1/telemetry` |
| **Publish** | ส่งข้อความเข้า topic |
| **Subscribe** | ขอรับข้อความของ topic |

ผู้ส่งไม่ต้องรู้ว่าใครรับ และผู้รับไม่ต้องรู้ IP ของผู้ส่ง — ทุกคนคุยผ่าน broker จึงเพิ่มอุปกรณ์ได้เรื่อย ๆ โดยไม่ต้องแก้ของเดิม

## เทียบกับ HTTP

| | HTTP | MQTT |
|---|---|---|
| รูปแบบ | ถาม-ตอบ (client ถาม server ตอบ) | ส่งออกไปให้ใครก็ได้ที่สนใจ |
| การเชื่อมต่อ | เปิด-ปิดทุกคำขอ | ค้างไว้ตลอด ส่งข้อความเล็กมาก |
| ส่งข้อมูลกลับไปหาอุปกรณ์ | ยาก (อุปกรณ์ต้องเป็นเซิร์ฟเวอร์เอง) | ง่าย — อุปกรณ์ subscribe topic คำสั่ง |
| เหมาะกับ | เว็บ, API, อัปโหลดข้อมูลเป็นครั้งคราว | เซนเซอร์ส่งถี่ ๆ, สั่งงานแบบเรียลไทม์ |

## เส้นทางของแล็บนี้

1. **ด่าน 1** ติดตั้ง Mosquitto บนคอมพิวเตอร์และทดลองด้วยคำสั่ง
2. **ด่าน 2** ให้บอร์ดของคุณ (บอร์ด Wi-Fi รุ่นใดก็ได้ในร้าน) คุยกับคอมพิวเตอร์ผ่าน Mosquitto
3. **ด่าน 3** เขียน **bridge** ส่งข้อมูลต่อขึ้นแดชบอร์ดคลาวด์ **TERRA** (terra.bs4u-tech.com)
4. **ด่าน 4** ทำให้ปลอดภัยและพร้อมใช้งานจริง แล้วโพสต์ภาพแดชบอร์ดเป็นผลงาน

> ทุกด่านเล่นฟรี ได้ทั้ง XP และเหรียญ — ด่าน 1 ใช้แค่คอมพิวเตอร์ ยังไม่ต้องมีบอร์ด',
   '[]', '{"type": "choice", "question": "ในระบบ MQTT อุปกรณ์ที่ส่งข้อความ (publisher) ต้องรู้อะไรเกี่ยวกับผู้รับ", "options": ["IP ของผู้รับทุกตัว", "ไม่ต้องรู้เลย — ส่งเข้า topic ผ่าน broker", "รหัสผ่านของผู้รับ", "จำนวนผู้รับที่แน่นอน"], "answer": 1}', 10, 3, 10, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 1), 2, 'install-mosquitto', 'ติดตั้ง Mosquitto และส่งข้อความแรก', 'ติดตั้ง broker บน Windows / macOS / Linux แล้วทดสอบด้วย mosquitto_pub และ mosquitto_sub',
'**Eclipse Mosquitto** คือ MQTT broker แบบโอเพนซอร์สที่เบาและนิยมที่สุด ติดตั้งบนคอมพิวเตอร์ทั่วไปหรือ Raspberry Pi ได้

## ติดตั้ง

| ระบบ | วิธี |
|---|---|
| **Windows** | ดาวน์โหลดตัวติดตั้งจาก https://mosquitto.org/download/ ติดตั้งแบบ Service · คำสั่งอยู่ที่ `C:\Program Files\mosquitto\` (เปิด PowerShell แล้ว `cd` ไปที่โฟลเดอร์นี้) |
| **macOS** | `brew install mosquitto` แล้ว `brew services start mosquitto` |
| **Ubuntu / Raspberry Pi OS** | `sudo apt install -y mosquitto mosquitto-clients` (เริ่มทำงานเองเป็น service) |

## ทดสอบ: เปิด 2 หน้าต่าง Terminal

หน้าต่างที่ 1 — **subscribe** รอรับข้อความ

```bash
mosquitto_sub -h localhost -t "bs4u/test" -v
```

หน้าต่างที่ 2 — **publish** ส่งข้อความ

```bash
mosquitto_pub -h localhost -t "bs4u/test" -m "สวัสดี MQTT"
```

หน้าต่างที่ 1 จะแสดง `bs4u/test สวัสดี MQTT` ทันที

| ตัวเลือก | ความหมาย |
|---|---|
| `-h` | ที่อยู่ broker (`localhost` = เครื่องนี้) |
| `-t` | topic |
| `-m` | ข้อความ |
| `-v` | แสดงชื่อ topic หน้าข้อความด้วย |
| `-p` | พอร์ต (ค่าเริ่มต้น **1883**) |

## ตรวจว่า broker ทำงาน

- Windows: เปิด **Services** หา **Mosquitto Broker** สถานะต้องเป็น Running
- macOS / Linux: `brew services list` หรือ `systemctl status mosquitto`

> ถ้า `mosquitto_sub` ขึ้น `Connection refused` แปลว่า broker ยังไม่ทำงาน ให้เริ่ม service ก่อน',
   '[]', '{"type": "value", "question": "พอร์ตเริ่มต้นของ MQTT (ไม่เข้ารหัส) คือหมายเลขใด", "placeholder": "ตัวเลข", "accept": ["1883"]}', 20, 3, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 1), 3, 'topics-wildcards', 'ออกแบบ Topic และ Wildcard', 'ตั้งชื่อ topic เป็นลำดับชั้น และ subscribe หลาย topic พร้อมกันด้วย + และ #',
'## ตั้งชื่อ topic ให้ขยายได้

แนะนำรูปแบบ `โครงการ/อุปกรณ์/ชนิดข้อมูล` — แล็บนี้ใช้

| topic | ใช้ทำอะไร |
|---|---|
| `bs4u/<อุปกรณ์>/telemetry` | ค่าที่วัดได้ (JSON) |
| `bs4u/<อุปกรณ์>/status` | `online` / `offline` |
| `bs4u/<อุปกรณ์>/cmd` | คำสั่งที่ส่งไปหาอุปกรณ์ |

หลีกเลี่ยงช่องว่างและภาษาไทยในชื่อ topic · ตัวพิมพ์เล็ก-ใหญ่ถือว่าต่างกัน (`Board1` ≠ `board1`)

## Wildcard ตอน subscribe

| รูปแบบ | ได้รับ |
|---|---|
| `bs4u/board1/telemetry` | topic เดียว |
| `bs4u/+/telemetry` | `+` แทน **1 ระดับ** — telemetry ของทุกอุปกรณ์ |
| `bs4u/board1/#` | `#` แทน **ทุกระดับที่เหลือ** — ทุกข้อความของ board1 |
| `bs4u/#` | ทุกข้อความในโครงการ |

## ทดลอง

หน้าต่างที่ 1

```bash
mosquitto_sub -h localhost -t "bs4u/+/telemetry" -v
```

หน้าต่างที่ 2 — ส่งหลายแบบแล้วดูว่าอันไหนถูกรับ

```bash
mosquitto_pub -h localhost -t "bs4u/board1/telemetry" -m ''{"temp": 30.5}''
mosquitto_pub -h localhost -t "bs4u/board2/telemetry" -m ''{"temp": 28.1}''
mosquitto_pub -h localhost -t "bs4u/board1/status" -m "online"
```

ข้อความ `status` จะ **ไม่** ถูกรับ เพราะไม่ตรงรูปแบบ `bs4u/+/telemetry`

## ดูสถานะภายใน broker

Mosquitto รายงานตัวเองผ่าน topic พิเศษที่ขึ้นต้นด้วย `$SYS`

```bash
mosquitto_sub -h localhost -t ''$SYS/broker/clients/connected'' -v
```

> Windows PowerShell ใช้เครื่องหมายคำพูดเดี่ยวกับ JSON ได้ แต่ถ้าใช้ Command Prompt (cmd) ให้เปลี่ยนเป็น `-m "{\"temp\": 30.5}"`',
   '[]', '{"type": "choice", "question": "subscribe ''bs4u/+/telemetry'' จะได้รับข้อความจาก topic ใด", "options": ["bs4u/board1/status", "bs4u/board7/telemetry", "bs4u/board1/telemetry/raw", "home/board1/telemetry"], "answer": 1}', 20, 3, 15, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 1), 4, 'qos-retain-lwt', 'QoS, Retain และ Last Will', 'รับประกันการส่ง จำข้อความล่าสุด และประกาศเมื่ออุปกรณ์หลุด',
'## QoS — ระดับการรับประกันการส่ง

| QoS | ความหมาย | ใช้เมื่อ |
|---|---|---|
| **0** | ส่งครั้งเดียว ไม่ยืนยัน (อาจหาย) | ค่าเซนเซอร์ที่ส่งถี่ ๆ หายบ้างไม่เป็นไร |
| **1** | ส่งจนกว่าจะได้รับการยืนยัน (อาจได้ซ้ำ) | คำสั่งหรือเหตุการณ์ที่ห้ามหาย |
| **2** | ได้รับครั้งเดียวแน่นอน (ช้าที่สุด) | งานที่ซ้ำไม่ได้ เช่น ตัดเงิน |

```bash
mosquitto_pub -h localhost -t "bs4u/board1/cmd" -m "on" -q 1
```

## Retain — broker จำข้อความล่าสุด

ส่งด้วย `-r` แล้ว broker เก็บข้อความล่าสุดของ topic นั้นไว้ ใครเพิ่ง subscribe จะได้ทันที

```bash
mosquitto_pub -h localhost -t "bs4u/board1/status" -m "online" -r
mosquitto_sub -h localhost -t "bs4u/board1/status" -v      # เปิดทีหลังก็ยังได้ "online"
```

ลบข้อความที่จำไว้ด้วยการส่งข้อความว่างแบบ retain: `mosquitto_pub -h localhost -t "bs4u/board1/status" -r -n`

## Last Will — ข้อความสั่งเสีย

client ฝากข้อความไว้กับ broker ตอนเชื่อมต่อ ถ้าหลุดโดยไม่บอกลา (ไฟดับ เน็ตหาย) broker จะส่งข้อความนี้แทน

หน้าต่างที่ 1

```bash
mosquitto_sub -h localhost -t "bs4u/#" -v
```

หน้าต่างที่ 2 — จำลองอุปกรณ์ที่ฝาก Last Will (keepalive 5 วินาที)

```bash
mosquitto_sub -h localhost -t "bs4u/fake/cmd" -k 5 --will-topic "bs4u/fake/status" --will-payload "offline" --will-retain
```

ปิดหน้าต่างที่ 2 ทิ้งเลย (ไม่กด Ctrl+C) — ภายในราว 8 วินาที หน้าต่างที่ 1 จะเห็น `bs4u/fake/status offline`

> การกด Ctrl+C คือการ "บอกลา" อย่างถูกต้อง broker จึงไม่ส่ง Last Will — ต้องปิดหน้าต่างหรือตัดเน็ตเพื่อจำลองการหลุด',
   '[]', '{"type": "choice", "question": "ค่าเซนเซอร์อุณหภูมิที่ส่งทุก 5 วินาที ควรใช้ QoS ระดับใด", "options": ["QoS 0 — หายบ้างไม่เป็นไร เพราะค่าใหม่มาเร็ว", "QoS 2 เสมอ", "ไม่ต้องใช้ QoS", "QoS 3"], "answer": 0}', 20, 3, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 1), 5, 'level-1-boss', 'ภารกิจบอส: เปิด Mosquitto ให้บอร์ดในวง Wi-Fi ใช้ได้อย่างปลอดภัย', 'ตั้งค่า listener, รหัสผ่าน และไฟร์วอลล์ แล้วทดสอบจากมือถือ',
'Mosquitto รุ่น 2 ขึ้นไป **ค่าเริ่มต้นรับการเชื่อมต่อจากเครื่องตัวเองเท่านั้น** (localhost) เพื่อความปลอดภัย — บอร์ดในวง Wi-Fi จะต่อไม่ได้จนกว่าเราจะเปิด listener และตั้งรหัสผ่าน

## 1. สร้างผู้ใช้และรหัสผ่าน

```bash
mosquitto_passwd -c passwd board1     # -c = สร้างไฟล์ใหม่ (ใช้ครั้งแรกเท่านั้น)
mosquitto_passwd passwd bridge        # เพิ่มผู้ใช้คนถัดไป (ไม่ใส่ -c)
mosquitto_passwd passwd me
```

คำสั่งจะถามรหัสผ่านทีละผู้ใช้ แล้วเก็บแบบเข้ารหัสในไฟล์ `passwd`

## 2. แก้ไฟล์ตั้งค่า

| ระบบ | ไฟล์ตั้งค่า | ย้ายไฟล์ passwd ไปไว้ที่ |
|---|---|---|
| Windows | `C:\Program Files\mosquitto\mosquitto.conf` | `C:\Program Files\mosquitto\passwd` |
| macOS (Homebrew) | `$(brew --prefix)/etc/mosquitto/mosquitto.conf` | โฟลเดอร์เดียวกัน |
| Linux | สร้างไฟล์ใหม่ `/etc/mosquitto/conf.d/lan.conf` | `/etc/mosquitto/passwd` |

เพิ่มบรรทัดเหล่านี้ (แก้ path ให้ตรงระบบของคุณ)

```ini
listener 1883 0.0.0.0
allow_anonymous false
password_file /etc/mosquitto/passwd
```

- `listener 1883 0.0.0.0` — รับการเชื่อมต่อจากทุกเครือข่ายของเครื่อง ที่พอร์ต 1883
- `allow_anonymous false` — ต้องมีชื่อผู้ใช้และรหัสผ่านเสมอ

แล้วเริ่ม Mosquitto ใหม่ (Windows: Services → Restart · macOS: `brew services restart mosquitto` · Linux: `sudo systemctl restart mosquitto`) — บน Linux ให้ตั้งสิทธิ์ไฟล์ด้วย `sudo chown mosquitto: /etc/mosquitto/passwd && sudo chmod 640 /etc/mosquitto/passwd`

## 3. เปิดไฟร์วอลล์และหา IP ของคอมพิวเตอร์

- Windows: ครั้งแรกที่ Mosquitto เปิดพอร์ต ให้กด **Allow** บน Private network · ดู IP ด้วย `ipconfig`
- macOS: System Settings → Network ดู IP · Linux: `hostname -I` (ถ้าใช้ ufw: `sudo ufw allow 1883/tcp`)

## 4. ทดสอบจากอุปกรณ์อื่น

ติดตั้งแอป **MQTT Explorer** (คอมพิวเตอร์อีกเครื่อง) หรือ **IoT MQTT Panel** (มือถือ) ต่อไปที่ IP ของคอมพิวเตอร์ พอร์ต 1883 ด้วยผู้ใช้ `me` แล้ว subscribe `bs4u/#` — จากนั้นบนคอมพิวเตอร์

```bash
mosquitto_pub -h localhost -u me -P "รหัสของ me" -t "bs4u/test" -m "จากคอมพิวเตอร์"
```

ข้อความต้องขึ้นบนมือถือ · ลองต่อโดย **ไม่ใส่รหัสผ่าน** — ต้องถูกปฏิเสธ (`not authorised`)

> **ห้าม** เปิด port forwarding พอร์ต 1883 ที่เราเตอร์ — broker นี้สำหรับวง Wi-Fi ในบ้านเท่านั้น การส่งข้อมูลออกนอกบ้านทำผ่าน bridge ในด่าน 3',
   '[]', '{"type": "choice", "question": "ทำไมบอร์ดในวง Wi-Fi ต่อ Mosquitto รุ่น 2 ที่เพิ่งติดตั้งไม่ได้ ทั้งที่ทดสอบบนเครื่องเดียวกันได้", "options": ["ต้องซื้อไลเซนส์ก่อน", "ค่าเริ่มต้นรับเฉพาะ localhost จนกว่าจะเพิ่ม listener และตั้งการยืนยันตัวตน", "บอร์ดรองรับเฉพาะ HTTP", "พอร์ต 1883 ใช้ได้เฉพาะ Linux"], "answer": 1}', 30, 5, 30, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 2), 1, 'board-publish', 'บอร์ดส่งข้อมูลขึ้น Mosquitto', 'เลือกโค้ดตามบอร์ดของคุณ ส่งอุณหภูมิชิปและความแรงสัญญาณเป็น JSON ทุก 5 วินาที',
'ด่านนี้ใช้ **บอร์ดที่ต่อ Wi-Fi ได้รุ่นใดก็ได้ในร้าน** — เลือกโค้ดตามบอร์ดของคุณ ทุกแบบส่งข้อมูลรูปแบบเดียวกัน ไม่ต้องต่อเซนเซอร์ (ใช้อุณหภูมิในชิป)

| บอร์ด | ภาษา | ไลบรารี MQTT |
|---|---|---|
| Raspberry Pi Pico 2 W · ESP32 KS5019 / KS0413 | MicroPython | `umqtt.simple` (ติดตั้ง: `import mip; mip.install("umqtt.simple")` ขณะต่อเน็ต) |
| ESP32 KS5019 / KS0413 · ESP32-S3 MD0750 / MB0184 | Arduino | **PubSubClient** (Library Manager) |
| Raspberry Pi 5 · Radxa DRAGON Q6A | Python 3 | `pip install paho-mqtt` (ใน venv) |

ก่อนเริ่ม: แก้ `BROKER` เป็น **IP ของคอมพิวเตอร์** จากภารกิจบอสด่าน 1 และใช้ชื่อผู้ใช้ `board1` ที่สร้างไว้

## แบบ A — MicroPython

```python
# main.py — MicroPython (Pico 2 W / ESP32 KS5019 / KS0413)
import json
import time
import network
import machine
import ubinascii
from umqtt.simple import MQTTClient

WIFI_SSID, WIFI_PASS = "ชื่อ Wi-Fi", "รหัส Wi-Fi"
BROKER = "192.168.1.50"                 # IP ของคอมพิวเตอร์ที่รัน Mosquitto
MQTT_USER, MQTT_PASS = "board1", "รหัส MQTT ของบอร์ด"
DEVICE = "board1"                       # ชื่ออุปกรณ์ ใช้เป็นส่วนหนึ่งของ topic
BASE = "bs4u/" + DEVICE

def chip_temp():                        # อุณหภูมิในชิป — ไม่ต้องต่อเซนเซอร์
    try:
        import esp32
        if hasattr(esp32, "mcu_temperature"):
            return esp32.mcu_temperature()
        return (esp32.raw_temperature() - 32) / 1.8      # ESP32 รุ่นคลาสสิกคืนค่าเป็น °F
    except ImportError:
        v = machine.ADC(4).read_u16() * 3.3 / 65535      # Pico 2 W
        return 27 - (v - 0.706) / 0.001721

wlan = network.WLAN(network.STA_IF)
wlan.active(True)
wlan.connect(WIFI_SSID, WIFI_PASS)
while not wlan.isconnected():
    time.sleep(0.5)
print("Wi-Fi IP", wlan.ifconfig()[0])

cid = DEVICE + "-" + ubinascii.hexlify(machine.unique_id()).decode()
client = MQTTClient(cid, BROKER, user=MQTT_USER, password=MQTT_PASS, keepalive=60)
client.set_last_will(BASE + "/status", "offline", retain=True)
client.connect()
client.publish(BASE + "/status", "online", retain=True)

while True:
    data = {"temp": round(chip_temp(), 1), "rssi": wlan.status("rssi"), "uptime": time.ticks_ms() // 1000}
    client.publish(BASE + "/telemetry", json.dumps(data))
    print("ส่ง", data)
    time.sleep(5)
```

## แบบ B — Arduino

```cpp
// MQTT_Board.ino — Arduino (ESP32 KS5019 / KS0413 / ESP32-S3 MD0750 / MB0184) · ไลบรารี PubSubClient
#include <WiFi.h>
#include <PubSubClient.h>

const char *WIFI_SSID = "ชื่อ Wi-Fi", *WIFI_PASS = "รหัส Wi-Fi";
const char *BROKER = "192.168.1.50";              // IP ของคอมพิวเตอร์ที่รัน Mosquitto
const char *MQTT_USER = "board1", *MQTT_PASS = "รหัส MQTT ของบอร์ด";
const String BASE = "bs4u/board1";                // bs4u/<ชื่ออุปกรณ์>

WiFiClient net;
PubSubClient mqtt(net);
unsigned long last = 0;

void connectMqtt() {
  while (!mqtt.connected()) {
    String status = BASE + "/status";
    if (mqtt.connect("board1-esp32", MQTT_USER, MQTT_PASS, status.c_str(), 0, true, "offline")) {
      mqtt.publish(status.c_str(), "online", true);
    } else {
      Serial.printf("MQTT ไม่สำเร็จ rc=%d\n", mqtt.state());   // 5 = รหัสผ่านผิด / ไม่ได้รับอนุญาต
      delay(3000);
    }
  }
}

void setup() {
  Serial.begin(115200);
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  while (WiFi.status() != WL_CONNECTED) delay(500);
  Serial.println("Wi-Fi IP " + WiFi.localIP().toString());
  mqtt.setServer(BROKER, 1883);
}

void loop() {
  if (!mqtt.connected()) connectMqtt();
  mqtt.loop();
  if (millis() - last >= 5000) {
    last = millis();
    char msg[96];
#if SOC_TEMP_SENSOR_SUPPORTED
    snprintf(msg, sizeof msg, "{\"temp\":%.1f,\"rssi\":%d,\"uptime\":%lu}", temperatureRead(), WiFi.RSSI(), millis() / 1000);
#else
    snprintf(msg, sizeof msg, "{\"rssi\":%d,\"uptime\":%lu}", WiFi.RSSI(), millis() / 1000);   // ESP32 คลาสสิกไม่มีเซนเซอร์อุณหภูมิที่ใช้ได้
#endif
    mqtt.publish((BASE + "/telemetry").c_str(), msg);
    Serial.println(msg);
  }
}
```

## แบบ C — Raspberry Pi 5 / Radxa

```python
# board_mqtt.py — Raspberry Pi 5 / Radxa DRAGON Q6A (Python 3 + paho-mqtt)
import json
import time
import paho.mqtt.client as mqtt

BROKER = "192.168.1.50"                 # IP ของคอมพิวเตอร์ที่รัน Mosquitto
MQTT_USER, MQTT_PASS = "board1", "รหัส MQTT ของบอร์ด"
BASE = "bs4u/board1"

def chip_temp():
    with open("/sys/class/thermal/thermal_zone0/temp") as f:
        return int(f.read()) / 1000

client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2, client_id="board1-sbc")
client.username_pw_set(MQTT_USER, MQTT_PASS)
client.will_set(BASE + "/status", "offline", retain=True)
client.connect(BROKER, 1883, keepalive=60)
client.loop_start()
client.publish(BASE + "/status", "online", retain=True)

start = time.time()
while True:
    data = {"temp": round(chip_temp(), 1), "uptime": int(time.time() - start)}
    client.publish(BASE + "/telemetry", json.dumps(data))
    print("ส่ง", data)
    time.sleep(5)
```

## ดูข้อมูลบนคอมพิวเตอร์

```bash
mosquitto_sub -h localhost -u me -P "รหัสของ me" -t "bs4u/#" -v
```

ต้องเห็น `bs4u/board1/status online` และ `bs4u/board1/telemetry {"temp": ..}` ทุก 5 วินาที

## ต่อไม่ได้?

| อาการ | สาเหตุที่พบบ่อย |
|---|---|
| ต่อ Wi-Fi ไม่ได้ | บอร์ดรองรับเฉพาะ 2.4 GHz |
| `OSError` / `rc=-2` (ต่อ broker ไม่ได้) | IP ผิด · ไฟร์วอลล์บล็อก · ลืม `listener 1883 0.0.0.0` |
| `rc=5` / `not authorised` | ชื่อผู้ใช้หรือรหัสผ่านผิด |',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}, {"name": "Keyestudio KS5019 ESP32 (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}, {"name": "Keyestudio ESP32-S3 N16R8 (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio ESP32-S3 CAM (MB0184)", "slug": "keyestudio-mb0184"}, {"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "Radxa Dragon Q6A (8GB)", "slug": "sbc-rx-rdx-q6a-8g"}]', '{"type": "choice", "question": "บอร์ดต่อ broker ไม่ได้และขึ้น rc=5 (not authorised) ควรตรวจอะไรก่อน", "options": ["สาย USB", "ชื่อผู้ใช้และรหัสผ่าน MQTT ของบอร์ด", "ความแรง Wi-Fi", "เวอร์ชัน Python บนคอมพิวเตอร์"], "answer": 1}', 20, 5, 30, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 2), 2, 'board-commands', 'บอร์ดรับคำสั่งจากคอมพิวเตอร์', 'subscribe topic คำสั่ง แล้วปรับรอบการส่งข้อมูลและสั่งไฟจากคอมพิวเตอร์',
'คราวนี้ให้บอร์ด **subscribe** topic `bs4u/board1/cmd` แล้วทำตามคำสั่ง

| คำสั่ง | ผล |
|---|---|
| `fast` | ส่งข้อมูลทุก 2 วินาที |
| `slow` | ส่งข้อมูลทุก 10 วินาที |
| `ping` | ตอบกลับ `pong` ที่ `bs4u/board1/reply` |

## แบบ A — MicroPython (เพิ่มต่อจากโค้ดภารกิจก่อน)

แทนที่ลูป `while True` เดิมด้วยโค้ดนี้

```python
interval = 5

def on_cmd(topic, msg):
    global interval
    cmd = msg.decode().strip().lower()
    print("คำสั่ง", cmd)
    if cmd == "fast":
        interval = 2
    elif cmd == "slow":
        interval = 10
    elif cmd == "ping":
        client.publish(BASE + "/reply", "pong")

client.set_callback(on_cmd)
client.subscribe(BASE + "/cmd")
last = 0
while True:
    client.check_msg()                     # รับคำสั่งที่รออยู่ (ไม่หยุดรอ)
    if time.time() - last >= interval:
        last = time.time()
        data = {"temp": round(chip_temp(), 1), "rssi": wlan.status("rssi"), "interval": interval}
        client.publish(BASE + "/telemetry", json.dumps(data))
    time.sleep(0.1)
```

## แบบ B — Arduino (เพิ่มในโค้ดภารกิจก่อน)

```cpp
unsigned long interval = 5000;

void onCmd(char *topic, byte *payload, unsigned int len) {
  String cmd;
  for (unsigned int i = 0; i < len; i++) cmd += (char)payload[i];
  cmd.trim();
  cmd.toLowerCase();
  if (cmd == "fast") interval = 2000;
  else if (cmd == "slow") interval = 10000;
  else if (cmd == "ping") mqtt.publish((BASE + "/reply").c_str(), "pong");
}
// ใน setup(): mqtt.setCallback(onCmd);
// ใน connectMqtt() หลัง connect สำเร็จ: mqtt.subscribe((BASE + "/cmd").c_str());
// ใน loop(): เปลี่ยน 5000 เป็น interval
```

## แบบ C — Raspberry Pi 5 / Radxa (เพิ่มก่อน `client.connect`)

```python
interval = 5

def on_message(client, userdata, msg):
    global interval
    cmd = msg.payload.decode().strip().lower()
    if cmd == "fast":
        interval = 2
    elif cmd == "slow":
        interval = 10
    elif cmd == "ping":
        client.publish(BASE + "/reply", "pong")

def on_connect(client, userdata, flags, reason_code, properties):
    client.subscribe(BASE + "/cmd")       # subscribe ใหม่ทุกครั้งที่ต่อได้ (รวมตอนต่อใหม่หลังหลุด)

client.on_message = on_message
client.on_connect = on_connect
# แล้วเปลี่ยน time.sleep(5) ในลูปเป็น time.sleep(interval)
```

## ทดสอบจากคอมพิวเตอร์

```bash
mosquitto_pub -h localhost -u me -P "รหัสของ me" -t "bs4u/board1/cmd" -m "fast"
mosquitto_pub -h localhost -u me -P "รหัสของ me" -t "bs4u/board1/cmd" -m "ping"
```

ดูหน้าต่าง `mosquitto_sub` — ข้อมูลถี่ขึ้นทันที และมี `bs4u/board1/reply pong`

> ทำไม subscribe ใน `on_connect`: ถ้าเน็ตหลุดแล้วต่อใหม่ broker จะลืมการ subscribe เดิม (เมื่อใช้ clean session) การ subscribe ใน callback นี้ทำให้กลับมารับคำสั่งได้เอง',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}, {"name": "Keyestudio KS5019 ESP32 (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}, {"name": "Keyestudio ESP32-S3 N16R8 (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio ESP32-S3 CAM (MB0184)", "slug": "keyestudio-mb0184"}, {"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "Radxa Dragon Q6A (8GB)", "slug": "sbc-rx-rdx-q6a-8g"}]', '{"type": "choice", "question": "ทำไมโค้ด Python ฝั่งบอร์ด subscribe ภายใน on_connect แทนการเรียกครั้งเดียวตอนเริ่มโปรแกรม", "options": ["เพราะ subscribe ได้วันละครั้ง", "เพื่อให้ subscribe ใหม่อัตโนมัติทุกครั้งที่ต่อ broker ได้อีกหลังเน็ตหลุด", "เพื่อให้ส่งข้อมูลเร็วขึ้น", "เพราะ on_connect ทำงานบน broker"], "answer": 1}', 20, 6, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 2), 3, 'python-subscriber', 'โปรแกรม Python ฝั่งคอมพิวเตอร์', 'subscribe ข้อมูลจากบอร์ด บันทึก CSV และคำนวณค่าเฉลี่ยแบบเรียลไทม์ด้วย paho-mqtt',
'`mosquitto_sub` ดีสำหรับดูข้อความ แต่ถ้าจะ **ประมวลผล** (บันทึกไฟล์ คำนวณ ตัดสินใจ) ต้องเขียนโปรแกรม — ภารกิจนี้ใช้ Python บนคอมพิวเตอร์

## ติดตั้ง

```bash
python -m venv mqtt-env
# Windows: mqtt-env\Scripts\activate   ·   macOS/Linux: source mqtt-env/bin/activate
pip install paho-mqtt requests
```

## โค้ด (`logger.py`)

```python
import csv
import json
from collections import deque
from datetime import datetime
import paho.mqtt.client as mqtt

MQTT_USER, MQTT_PASS = "me", "รหัสของ me"
recent = {}                                   # อุปกรณ์ → อุณหภูมิ 12 ค่าล่าสุด

def on_connect(client, userdata, flags, reason_code, properties):
    print("ต่อ broker แล้ว:", reason_code)
    client.subscribe("bs4u/+/telemetry")
    client.subscribe("bs4u/+/status")

def on_message(client, userdata, msg):
    device, kind = msg.topic.split("/")[1:3]
    text = msg.payload.decode(errors="replace")
    if kind == "status":
        print(f"[{device}] สถานะ: {text}")
        return
    try:
        data = json.loads(text)
    except ValueError:
        return
    now = datetime.now().isoformat(timespec="seconds")
    with open(f"{device}.csv", "a", newline="") as f:
        csv.writer(f).writerow([now, data.get("temp"), data.get("rssi")])
    if isinstance(data.get("temp"), (int, float)):
        q = recent.setdefault(device, deque(maxlen=12))
        q.append(data["temp"])
        print(f"[{device}] {data[''temp'']:.1f} °C  เฉลี่ย 1 นาที {sum(q) / len(q):.1f} °C")

client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2, client_id="pc-logger")
client.username_pw_set(MQTT_USER, MQTT_PASS)
client.on_connect = on_connect
client.on_message = on_message
client.connect("localhost", 1883, keepalive=60)
client.loop_forever()
```

```bash
python logger.py
```

## สิ่งที่ได้

- ไฟล์ `board1.csv` ที่เปิดใน Excel / Google Sheets ทำกราฟได้
- ค่าเฉลี่ยเคลื่อนที่ 12 ค่า (1 นาทีเมื่อส่งทุก 5 วินาที) — ลดผลของค่าที่แกว่ง
- ถอดสายไฟบอร์ด — ภายในราว 90 วินาทีจะเห็น `สถานะ: offline` จาก Last Will

## โครงสร้างโปรแกรม MQTT ทุกภาษา

1. สร้าง client → 2. ตั้งชื่อผู้ใช้/รหัสผ่าน → 3. ผูก callback (`on_connect`, `on_message`) → 4. connect → 5. วนรอบรับข้อความ (`loop_forever` / `loop_start`) — บอร์ดทุกแบบในด่านนี้ก็ใช้โครงเดียวกัน',
   '[]', '{"type": "choice", "question": "deque(maxlen=12) ในโค้ดนี้ทำหน้าที่อะไร", "options": ["เก็บข้อความทั้งหมดตลอดไป", "เก็บอุณหภูมิ 12 ค่าล่าสุดเพื่อหาค่าเฉลี่ยเคลื่อนที่", "จำกัดอุปกรณ์ไม่เกิน 12 ตัว", "ส่งข้อความซ้ำ 12 ครั้ง"], "answer": 1}', 20, 6, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 2), 4, 'mqtt-explorer', 'เครื่องมือดูข้อมูล: MQTT Explorer และแดชบอร์ดมือถือ', 'เห็นโครงสร้าง topic ทั้งหมด ประวัติค่า และสร้างปุ่มสั่งงานบนมือถือ',
'เมื่อมีหลายอุปกรณ์และหลาย topic การอ่านจาก Terminal เริ่มยาก — เครื่องมือแบบกราฟิกช่วยให้เห็นภาพรวมและแก้ปัญหาได้เร็ว

## MQTT Explorer (Windows / macOS / Linux)

1. ดาวน์โหลดจาก https://mqtt-explorer.com
2. **+ (Connections)** → Host: `localhost` (หรือ IP คอมพิวเตอร์) · Port: `1883` · Username/Password: `me`
3. กด **Connect** — จะเห็นต้นไม้ topic `bs4u → board1 → telemetry / status`
4. คลิก `telemetry` — ดูค่าล่าสุด ประวัติ และกดไอคอนกราฟข้างฟิลด์ตัวเลข (เช่น `temp`) เพื่อดูกราฟสด
5. แผง **Publish** ด้านขวา — ส่ง `fast` ไปที่ `bs4u/board1/cmd` ได้โดยไม่ต้องพิมพ์คำสั่ง

## แดชบอร์ดบนมือถือ (IoT MQTT Panel)

1. ติดตั้งแอป **IoT MQTT Panel** (Android / iOS) — มือถือต้องต่อ Wi-Fi วงเดียวกับคอมพิวเตอร์
2. สร้าง Connection: Broker = IP คอมพิวเตอร์ · Port 1883 · Username/Password = `me`
3. เพิ่ม Panel:

| Panel | Topic | ตั้งค่า |
|---|---|---|
| **LED Indicator** | `bs4u/board1/status` | payload on = `online` |
| **Gauge** | `bs4u/board1/telemetry` | JSON path: `temp` |
| **Button** | `bs4u/board1/cmd` | payload = `ping` |
| **Text Log** | `bs4u/board1/reply` | — |

## ใช้แก้ปัญหา

| ถ้าเห็นใน MQTT Explorer | แปลว่า |
|---|---|
| ไม่มี topic ของบอร์ดเลย | บอร์ดต่อ broker ไม่ได้ (ดู Serial Monitor) |
| มี `status: offline` ค้าง (retain) | บอร์ดเคยหลุด — ข้อความ online ใหม่จะทับเมื่อบอร์ดกลับมา |
| JSON แสดงเป็นข้อความธรรมดา | รูปแบบ JSON ผิด เช่น ใช้ `''` แทน `"` |',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}, {"name": "Keyestudio KS5019 ESP32 (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}, {"name": "Keyestudio ESP32-S3 N16R8 (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio ESP32-S3 CAM (MB0184)", "slug": "keyestudio-mb0184"}, {"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "Radxa Dragon Q6A (8GB)", "slug": "sbc-rx-rdx-q6a-8g"}]', '{"type": "choice", "question": "ใน MQTT Explorer ถ้าไม่เห็น topic ของบอร์ดเลยแม้แต่ตัวเดียว ควรสงสัยอะไรก่อน", "options": ["กราฟพัง", "บอร์ดยังต่อ broker ไม่ได้", "ข้อมูลเยอะเกินไป", "ต้องจ่ายเงินก่อน"], "answer": 1}', 20, 6, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 2), 5, 'level-2-boss', 'ภารกิจบอส: ระบบควบคุมสองทางอัตโนมัติ', 'คอมพิวเตอร์เฝ้าค่าจากบอร์ด เมื่ออุณหภูมิสูงสั่งให้บอร์ดส่งถี่ขึ้น และรายงานสถานะทั้งระบบ',
'รวมทุกอย่างในด่านนี้เป็นระบบอัตโนมัติ — คอมพิวเตอร์ไม่ได้แค่ "ดู" แต่ **ตัดสินใจและสั่งงาน** บอร์ดผ่าน MQTT

- อุณหภูมิเฉลี่ยเกินเกณฑ์ → ส่ง `fast` ให้บอร์ด (เฝ้าใกล้ชิด) และ publish `bs4u/alert` แบบ retain
- กลับมาปกติ (ต่ำกว่าเกณฑ์ − 1 °C เพื่อกันสลับไปมา) → ส่ง `slow` และล้างการแจ้งเตือน
- บอร์ดหลุด (Last Will) → แจ้งเตือนทันที

ใช้บอร์ดที่รับคำสั่ง `fast` / `slow` ได้แล้วจากภารกิจรับคำสั่ง

## โค้ด (`automation.py` บนคอมพิวเตอร์)

```python
import json
from collections import deque
import paho.mqtt.client as mqtt

MQTT_USER, MQTT_PASS = "me", "รหัสของ me"
HIGH = 45.0                                   # เกณฑ์อุณหภูมิชิป (ปรับให้เหมาะกับบอร์ดของคุณ)
state = {}                                    # อุปกรณ์ → {"temps": deque, "hot": bool}

def on_connect(client, userdata, flags, reason_code, properties):
    client.subscribe([("bs4u/+/telemetry", 0), ("bs4u/+/status", 1)])
    print("เฝ้าระบบแล้ว เกณฑ์", HIGH, "°C")

def on_message(client, userdata, msg):
    device, kind = msg.topic.split("/")[1:3]
    if kind == "status":
        if msg.payload == b"offline":
            client.publish("bs4u/alert", f"{device} หลุดการเชื่อมต่อ", qos=1, retain=True)
            print("!!", device, "offline")
        return
    try:
        temp = float(json.loads(msg.payload)["temp"])
    except (ValueError, KeyError, TypeError):
        return
    s = state.setdefault(device, {"temps": deque(maxlen=6), "hot": False})
    s["temps"].append(temp)
    avg = sum(s["temps"]) / len(s["temps"])
    if not s["hot"] and avg > HIGH:
        s["hot"] = True
        client.publish(f"bs4u/{device}/cmd", "fast", qos=1)
        client.publish("bs4u/alert", f"{device} ร้อน {avg:.1f} °C", qos=1, retain=True)
        print(">>", device, "ร้อน — สั่ง fast")
    elif s["hot"] and avg < HIGH - 1:
        s["hot"] = False
        client.publish(f"bs4u/{device}/cmd", "slow", qos=1)
        client.publish("bs4u/alert", "", retain=True)          # ล้างการแจ้งเตือนที่ค้าง
        print("<<", device, "ปกติ — สั่ง slow")

client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2, client_id="pc-automation")
client.username_pw_set(MQTT_USER, MQTT_PASS)
client.on_connect = on_connect
client.on_message = on_message
client.connect("localhost", 1883, keepalive=60)
client.loop_forever()
```

## ทดสอบให้ผ่าน

1. ตั้ง `HIGH` ให้ต่ำกว่าอุณหภูมิชิปปัจจุบันเล็กน้อย — ภายใน 30 วินาทีบอร์ดเปลี่ยนเป็นส่งทุก 2 วินาที
2. ตั้ง `HIGH` กลับสูงขึ้น (หรือเป่าลมให้ชิปเย็น) — บอร์ดกลับไปส่งทุก 10 วินาที
3. ถอดไฟบอร์ด — `bs4u/alert` แสดงว่าบอร์ดหลุด (ดูใน MQTT Explorer หรือแดชบอร์ดมือถือ)

## Hysteresis คืออะไร

ถ้าใช้เกณฑ์เดียว (> 45 ร้อน, ≤ 45 ปกติ) ค่าที่แกว่งรอบ 45 จะทำให้สั่ง fast/slow สลับไปมาไม่หยุด การใช้ **สองเกณฑ์** (ร้อนเมื่อ > 45 · ปกติเมื่อ < 44) เรียกว่า hysteresis — หลักเดียวกับเทอร์โมสตัทแอร์',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}, {"name": "Keyestudio KS5019 ESP32 (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}, {"name": "Keyestudio ESP32-S3 N16R8 (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio ESP32-S3 CAM (MB0184)", "slug": "keyestudio-mb0184"}, {"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "Radxa Dragon Q6A (8GB)", "slug": "sbc-rx-rdx-q6a-8g"}]', '{"type": "choice", "question": "ตั้ง HIGH = 45 ถ้าตอนนี้อยู่สถานะ ''ร้อน'' แล้วค่าเฉลี่ยลดลงเหลือ 44.5 °C ระบบจะทำอะไร", "options": ["สั่ง slow ทันที", "ยังไม่ทำอะไร — ต้องต่ำกว่า 44 °C จึงกลับเป็นปกติ", "สั่ง fast ซ้ำ", "ปิดบอร์ด"], "answer": 1}', 30, 11, 35, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 3), 1, 'terra-device', 'สร้างอุปกรณ์บน TERRA และส่งข้อมูลทดสอบ', 'เข้า terra.bs4u-tech.com ด้วยบัญชีเดียวกับแล็บ สร้างอุปกรณ์ รับ API key และส่งข้อมูลแรกด้วย curl',
'**TERRA** (terra.bs4u-tech.com) คือแพลตฟอร์ม IoT ของ BS4U-TECH ที่รับข้อมูลจากอุปกรณ์ แล้วแสดงเป็นแดชบอร์ด กราฟ ประวัติ และแจ้งเตือน — ใช้งานจริงกับเซนเซอร์ในสวนลำไยที่เชียงใหม่

TERRA รับข้อมูลแบบ **HTTP POST** (JSON) — ด่านนี้เราจะส่งทดสอบตรง ๆ ก่อน แล้วภารกิจถัดไปจึงเชื่อม Mosquitto เข้ากับ TERRA

## 1. เข้าสู่ระบบและสร้างอุปกรณ์

1. เปิด https://terra.bs4u-tech.com แล้วเข้าสู่ระบบ (บัญชี BS4U เดียวกับที่ใช้เล่นแล็บ)
2. ไปที่ **Dashboard** → กด **+ เพิ่มอุปกรณ์**
3. ตั้งชื่อ เช่น `board1` เลือกชนิดให้ตรงบอร์ดของคุณ (ESP32 / Raspberry Pi / Radxa / Generic)
4. เปิดหน้าอุปกรณ์ → คัดลอก **API key** (ขึ้นต้นด้วย `trk_`)

> API key คือกุญแจส่งข้อมูลเข้าอุปกรณ์นี้ — อย่าโพสต์ในหน้าผลงานหรือแชร์ในกลุ่ม ถ้าหลุดให้กด **สร้างคีย์ใหม่** ในหน้าอุปกรณ์

## 2. ส่งข้อมูลทดสอบ

macOS / Linux / Windows PowerShell 7

```bash
curl -X POST https://terra.bs4u-tech.com/api/ingest \
  -H "Content-Type: application/json" \
  -H "X-API-Key: trk_ใส่คีย์ของคุณ" \
  -d ''{"temp": 28.5, "humidity": 65}''
```

ถ้าสำเร็จจะได้ `{"ok":true,"received_at":"..."}` — เปิดหน้าอุปกรณ์บน TERRA จะเห็นค่าล่าสุด และสถานะออนไลน์

## 3. กติกาการส่งของ TERRA

| เรื่อง | รายละเอียด |
|---|---|
| ที่อยู่ | `POST https://terra.bs4u-tech.com/api/ingest` |
| ยืนยันตัวตน | header `X-API-Key: trk_...` |
| ข้อมูล | JSON object ใดก็ได้ — **ฟิลด์ที่เป็นตัวเลข** จะเลือกทำกราฟได้ |
| จำกัดความถี่ | **ไม่เกิน 20 ครั้งต่อนาทีต่ออุปกรณ์** (เกินได้ `429 Rate limit exceeded`) |
| เก็บข้อมูล | ย้อนหลัง 7 วัน |

| รหัสตอบกลับ | ความหมาย |
|---|---|
| 200 | รับแล้ว |
| 400 | JSON ไม่ถูกต้อง |
| 401 | ไม่มี API key หรือคีย์ผิด |
| 429 | ส่งถี่เกินกำหนด |',
   '[]', '{"type": "value", "question": "TERRA ใช้ HTTP header ชื่ออะไรในการส่ง API key ของอุปกรณ์", "placeholder": "ชื่อ header", "accept": ["X-API-Key", "x-api-key"]}', 20, 11, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 3), 2, 'terra-bridge', 'Bridge: ส่งต่อจาก Mosquitto ขึ้น TERRA', 'เขียนโปรแกรมกลางที่ subscribe ข้อมูลทุกบอร์ด แล้ว POST ขึ้น TERRA โดยไม่เกินโควตา',
'บอร์ดส่งข้อมูลด้วย MQTT ภายในบ้าน ส่วน TERRA รับ HTTP บนอินเทอร์เน็ต — เราต่อสองโลกเข้าด้วยกันด้วย **bridge** บนคอมพิวเตอร์ (สถาปัตยกรรมเดียวกับที่ TERRA ใช้จริงในสวน: ESP32 → MQTT → Raspberry Pi gateway → คลาวด์)

```
บอร์ด ──MQTT──▶ Mosquitto ──MQTT──▶ terra_bridge.py ──HTTPS──▶ TERRA
     (ในบ้าน)              (คอมพิวเตอร์)              (คลาวด์)
```

ข้อดี: บอร์ดไม่ต้องรู้ API key และไม่ต้องทำ HTTPS (หนักสำหรับไมโครคอนโทรลเลอร์) · เพิ่มบอร์ดได้โดยแก้ bridge จุดเดียว · คุมความถี่ไม่ให้เกินโควตาได้

## 1. สร้างผู้ใช้ MQTT สำหรับ bridge

ถ้ายังไม่มีผู้ใช้ `bridge` จากด่าน 1: `mosquitto_passwd passwd bridge` แล้วเริ่ม Mosquitto ใหม่

## 2. โค้ด (ใช้ venv จากภารกิจโปรแกรมฝั่งคอมพิวเตอร์)

```python
# terra_bridge.py — รับจาก Mosquitto แล้วส่งต่อขึ้น TERRA (รันบนคอมพิวเตอร์)
import json
import threading
import time
import paho.mqtt.client as mqtt
import requests

BROKER = "localhost"
MQTT_USER, MQTT_PASS = "bridge", "รหัส MQTT ของ bridge"
TERRA_URL = "https://terra.bs4u-tech.com/api/ingest"
DEVICES = {                              # ชื่ออุปกรณ์ใน topic → API key จาก TERRA
    "board1": "trk_ใส่คีย์ของคุณ",
}
MIN_INTERVAL = 10                        # วินาที — TERRA รับได้ไม่เกิน 20 ครั้ง/นาที/อุปกรณ์
latest, last_sent = {}, {}
lock = threading.Lock()

def on_connect(client, userdata, flags, reason_code, properties):
    print("ต่อ Mosquitto แล้ว:", reason_code)
    client.subscribe("bs4u/+/telemetry")  # ทุกอุปกรณ์

def on_message(client, userdata, msg):
    device = msg.topic.split("/")[1]
    if device not in DEVICES:
        print("ข้าม — ไม่มี API key ของ", device)
        return
    try:
        data = json.loads(msg.payload)
    except ValueError:
        print("ข้าม — ไม่ใช่ JSON:", msg.payload[:60])
        return
    with lock:
        latest[device] = data            # เก็บเฉพาะค่าล่าสุดของแต่ละอุปกรณ์

def forward_loop():
    http = requests.Session()
    while True:
        now = time.time()
        with lock:
            due = [(d, v) for d, v in latest.items() if now - last_sent.get(d, 0) >= MIN_INTERVAL]
        for device, data in due:
            try:
                r = http.post(TERRA_URL, json=data, headers={"X-API-Key": DEVICES[device]}, timeout=10)
                print(device, r.status_code, r.text[:80])
                if r.ok or r.status_code == 429:          # 429 = ส่งถี่เกิน รอรอบหน้า
                    last_sent[device] = now
                if r.ok:
                    with lock:
                        if latest.get(device) is data:
                            del latest[device]
            except requests.RequestException as e:
                print("ส่ง TERRA ไม่สำเร็จ:", e)
        time.sleep(1)

client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2, client_id="terra-bridge")
client.username_pw_set(MQTT_USER, MQTT_PASS)
client.on_connect = on_connect
client.on_message = on_message
client.connect(BROKER, 1883, keepalive=60)
threading.Thread(target=forward_loop, daemon=True).start()
client.loop_forever()                    # ต่อ Mosquitto ใหม่ให้เองเมื่อหลุด
```

```bash
python terra_bridge.py
```

## เข้าใจโค้ด

- **subscribe `bs4u/+/telemetry`** — รับทุกบอร์ด แล้วดูชื่ออุปกรณ์จากระดับที่ 2 ของ topic
- **เก็บเฉพาะค่าล่าสุด** — บอร์ดส่งทุก 5 วินาที แต่ bridge ส่งขึ้น TERRA ทุก 10 วินาที (6 ครั้ง/นาที ต่ำกว่าโควตา 20 สบาย ๆ) ค่าระหว่างนั้นถูกแทนที่ด้วยค่าใหม่
- **เธรดแยก** — การส่ง HTTP ใช้เวลา ถ้าทำใน `on_message` จะทำให้การรับ MQTT สะดุด
- **429** — ถ้าโดนจำกัดความถี่ ให้รอรอบถัดไปแทนการส่งซ้ำทันที

## ทดสอบ

เปิดบอร์ดจากด่าน 2 ทิ้งไว้ แล้วรัน bridge — Terminal แสดง `board1 200 {"ok":true,...}` ทุก 10 วินาที และหน้าอุปกรณ์บน TERRA มีข้อมูลใหม่เข้ามา (หน้าเว็บรีเฟรชข้อมูลเองทุก 30 วินาที)',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}, {"name": "Keyestudio KS5019 ESP32 (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}, {"name": "Keyestudio ESP32-S3 N16R8 (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio ESP32-S3 CAM (MB0184)", "slug": "keyestudio-mb0184"}, {"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "Radxa Dragon Q6A (8GB)", "slug": "sbc-rx-rdx-q6a-8g"}]', '{"type": "choice", "question": "ทำไม bridge ส่งข้อมูลขึ้น TERRA ทุก 10 วินาที แม้บอร์ดส่งเข้ามาทุก 5 วินาที", "options": ["เพราะ TERRA จำกัดไม่เกิน 20 ครั้ง/นาที/อุปกรณ์ และค่าล่าสุดก็เพียงพอ", "เพราะ MQTT ช้ากว่า HTTP", "เพราะ Python นับเวลาได้แค่ 10 วินาที", "เพื่อให้ข้อมูลหายครึ่งหนึ่งโดยตั้งใจ"], "answer": 0}', 20, 11, 30, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 3), 3, 'bridge-reliable', 'ทำให้ bridge ทนเน็ตหลุดและเริ่มเองเมื่อเปิดเครื่อง', 'พักข้อมูลลงไฟล์เมื่อส่งไม่ได้ แล้วทยอยส่งย้อนหลัง พร้อมตั้งให้รันอัตโนมัติ',
'bridge จากภารกิจก่อน ถ้าเน็ตหลุด 10 นาที ข้อมูลช่วงนั้นจะหายไป — งานจริงต้อง **พักข้อมูลไว้ก่อน** (buffer) แล้วส่งตามหลังเมื่อเน็ตกลับมา

## เพิ่มคิวลงไฟล์

เพิ่มโค้ดนี้ใน `terra_bridge.py` แล้วแก้ `forward_loop()` ให้ใช้ `send_or_queue()` และเรียก `flush_queue()` ทุกรอบ

```python
import os
from pathlib import Path

QUEUE = Path("terra_queue.jsonl")            # 1 บรรทัดต่อ 1 รายการที่ยังส่งไม่ได้

def send_or_queue(http, device, data):
    try:
        r = http.post(TERRA_URL, json=data, headers={"X-API-Key": DEVICES[device]}, timeout=10)
        if r.status_code == 429:
            return False                     # โควตาเต็ม — ไม่เข้าคิว รอค่าใหม่รอบหน้า
        r.raise_for_status()
        return True
    except requests.RequestException as e:
        print("เน็ตมีปัญหา — พักข้อมูลไว้:", e)
        with QUEUE.open("a", encoding="utf-8") as f:
            f.write(json.dumps({"device": device, "data": data}) + "\n")
        return False

def flush_queue(http, budget=5):
    """ส่งข้อมูลค้างทีละไม่เกิน budget รายการต่อรอบ เพื่อไม่ให้ชนโควตา"""
    if not QUEUE.exists() or QUEUE.stat().st_size == 0:
        return
    lines = QUEUE.read_text(encoding="utf-8").splitlines()
    sent = 0
    while lines and sent < budget:
        item = json.loads(lines[0])
        try:
            r = http.post(TERRA_URL, json=item["data"], headers={"X-API-Key": DEVICES[item["device"]]}, timeout=10)
            if not r.ok:
                break
        except requests.RequestException:
            break                            # เน็ตยังไม่กลับ — ลองใหม่รอบหน้า
        lines.pop(0)
        sent += 1
    tmp = QUEUE.with_suffix(".tmp")
    tmp.write_text("".join(l + "\n" for l in lines), encoding="utf-8")
    os.replace(tmp, QUEUE)                   # เขียนทับแบบปลอดภัย ไฟดับกลางทางไฟล์ไม่เสีย
```

> ข้อมูลที่ส่งย้อนหลังจะถูกบันทึกด้วย **เวลาที่ TERRA ได้รับ** — ถ้าต้องการเวลาจริงของการวัด ให้บอร์ดหรือ bridge ใส่ฟิลด์ `ts` (เวลา Unix) ใน JSON ด้วย

## ให้ bridge เริ่มเองเมื่อเปิดเครื่อง

| ระบบ | วิธี |
|---|---|
| Linux / Raspberry Pi | สร้าง systemd service (แบบเดียวกับแล็บ Pi 5) ชี้ `ExecStart` ไปที่ python ใน venv และ `terra_bridge.py` |
| macOS | ใช้ `launchd` (ไฟล์ .plist ใน `~/Library/LaunchAgents`) หรือรันใน `tmux` / `screen` |
| Windows | **Task Scheduler** → Create Task → Trigger: At log on → Action: `mqtt-env\Scripts\pythonw.exe terra_bridge.py` (pythonw = ไม่มีหน้าต่าง) |

## ทดสอบ

1. รัน bridge แล้ว **ตัดเน็ตคอมพิวเตอร์** (ปิด Wi-Fi แต่ให้บอร์ดยังต่อ Mosquitto ผ่านสาย LAN หรือ hotspot เดียวกันไม่ได้ — วิธีง่ายสุดคือถอดสาย WAN ที่เราเตอร์) 2–3 นาที
2. ดูไฟล์ `terra_queue.jsonl` มีบรรทัดเพิ่มขึ้น
3. ต่อเน็ตกลับ — ไฟล์ค่อย ๆ สั้นลงจนว่าง และ TERRA มีข้อมูลช่วงนั้นครบ',
   '[]', '{"type": "choice", "question": "เมื่อส่งขึ้น TERRA ไม่ได้เพราะเน็ตหลุด bridge ที่ปรับปรุงแล้วทำอะไรกับข้อมูล", "options": ["ทิ้งข้อมูล", "พักไว้ในไฟล์ terra_queue.jsonl แล้วทยอยส่งเมื่อเน็ตกลับมา", "ส่งซ้ำทันทีไม่หยุดจนกว่าจะสำเร็จ", "ปิดโปรแกรม"], "answer": 1}', 20, 11, 30, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 3), 4, 'terra-alert-share', 'แจ้งเตือนและลิงก์แชร์บน TERRA', 'ตั้งกฎแจ้งเตือนเมื่อค่าเกินเกณฑ์ ดูกราฟย้อนหลัง ส่งออก CSV และสร้างลิงก์สาธารณะแบบอ่านอย่างเดียว',
'เมื่อข้อมูลไหลขึ้น TERRA แล้ว มาใช้ความสามารถของแดชบอร์ดให้ครบ

## 1. กราฟและช่วงเวลา

ในหน้าอุปกรณ์ เลือก **ฟิลด์ตัวเลข** ที่ต้องการ (เช่น `temp`) และช่วงเวลา **1h / 6h / 24h / 7d** — ด้านล่างกราฟแสดงค่า min / max / avg และจำนวนข้อมูล

## 2. ตั้งกฎแจ้งเตือน (Alert rule)

1. ในหน้าอุปกรณ์ส่วน **Alert rules** เลือกฟิลด์ เช่น `temp`
2. เลือกเงื่อนไข `>` และใส่เกณฑ์ เช่น `40`
3. บันทึก — เส้นเกณฑ์สีแดงจะปรากฏบนกราฟ และเมื่อค่าล่าสุดเกินเกณฑ์ หน้า Dashboard จะแสดง **ป้ายแจ้งเตือน** ที่อุปกรณ์นั้น

ทดสอบ: ตั้งเกณฑ์ต่ำกว่าค่าปัจจุบัน — ป้ายแจ้งเตือนต้องขึ้นภายในรอบรีเฟรชถัดไป

## 3. ส่งออก CSV

ปุ่ม **Export CSV** ดาวน์โหลดข้อมูลตามช่วงเวลาที่เลือก — นำไปวิเคราะห์ต่อใน Excel / Google Sheets ได้ (TERRA เก็บข้อมูลย้อนหลัง 7 วัน ข้อมูลสำคัญควรส่งออกเก็บไว้)

## 4. ลิงก์แชร์สาธารณะ

กด **สร้างลิงก์แชร์** ในหน้าอุปกรณ์ จะได้ลิงก์ `https://terra.bs4u-tech.com/share/...` ที่ใครก็เปิดดูข้อมูลได้แบบ **อ่านอย่างเดียว** โดยไม่ต้องล็อกอิน — เหมาะสำหรับแชร์ให้เพื่อนหรือแนบในผลงาน ยกเลิกลิงก์ได้ทุกเมื่อ

> ลิงก์แชร์เปิดเผยค่าที่อุปกรณ์ส่งทั้งหมด — อย่าส่งข้อมูลส่วนตัว (เช่น ตำแหน่งบ้าน) ในอุปกรณ์ที่เปิดแชร์',
   '[]', '{"type": "choice", "question": "ลิงก์แชร์สาธารณะของ TERRA ให้ผู้เปิดทำอะไรได้", "options": ["แก้ไขและลบอุปกรณ์", "ดูข้อมูลแบบอ่านอย่างเดียวโดยไม่ต้องล็อกอิน", "ดู API key", "ส่งข้อมูลเข้าอุปกรณ์"], "answer": 1}', 20, 12, 20, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 3), 5, 'level-3-boss', 'ภารกิจบอส: ระบบเฝ้าระวังที่แจ้งเตือนได้จริง', 'บอร์ด → Mosquitto → bridge → TERRA ทำงานต่อเนื่อง 1 ชั่วโมง พร้อมกฎแจ้งเตือนที่ทำงานจริง',
'พิสูจน์ว่าระบบทั้งสายทำงานต่อเนื่อง ไม่ใช่แค่ส่งได้ครั้งเดียว

## เป้าหมาย

- บอร์ดส่งข้อมูลผ่าน Mosquitto → bridge (แบบทนเน็ตหลุด) → TERRA **ต่อเนื่องอย่างน้อย 1 ชั่วโมง**
- มีกฎแจ้งเตือนบน TERRA อย่างน้อย 1 ข้อ และทำให้มันทำงานจริงอย่างน้อย 1 ครั้ง
- ระหว่างทางลอง **ตัดเน็ต 3 นาที** แล้วข้อมูลต้องไม่หายไป (ส่งย้อนหลังจากคิว)

## ขั้นตอน

1. เปิดบอร์ด (โค้ดด่าน 2) และ `terra_bridge.py` (ฉบับมีคิว)
2. บน TERRA ตั้งกฎ เช่น `temp > 50` — แล้วทำให้ชิปร้อนชั่วคราว (ให้บอร์ดทำงานหนัก หรือใช้ไดร์เป่าผมระยะห่างพอสมควร) จนป้ายแจ้งเตือนขึ้น
3. ตัดเน็ตที่เราเตอร์ 3 นาทีแล้วต่อกลับ
4. ปล่อยทิ้งไว้ให้ครบ 1 ชั่วโมง เลือกช่วงเวลา **1h** บนกราฟ

## ตรวจผล

- กราฟ 1 ชั่วโมงต่อเนื่อง จำนวนข้อมูล (readings) ราว **360 จุด** (ทุก 10 วินาที)
- ช่วงที่ตัดเน็ตมีข้อมูลตามมาครบหลังต่อกลับ
- Export CSV เก็บไว้เป็นหลักฐาน

## เกิดปัญหา?

| อาการ | ตรวจที่ |
|---|---|
| กราฟเป็นช่วง ๆ ขาดหาย | bridge หยุดทำงาน หรือคอมพิวเตอร์เข้าโหมด Sleep — ตั้งไม่ให้คอมพิวเตอร์หลับระหว่างทดสอบ |
| ได้ 429 บ่อย | `MIN_INTERVAL` ต่ำเกินไป หรือรัน bridge ซ้ำสองตัวพร้อมกัน |
| ป้ายแจ้งเตือนไม่ขึ้น | ชื่อฟิลด์ในกฎต้องตรงกับใน JSON (ตัวพิมพ์เล็ก-ใหญ่ต้องตรง) |',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}, {"name": "Keyestudio KS5019 ESP32 (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}, {"name": "Keyestudio ESP32-S3 N16R8 (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio ESP32-S3 CAM (MB0184)", "slug": "keyestudio-mb0184"}, {"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "Radxa Dragon Q6A (8GB)", "slug": "sbc-rx-rdx-q6a-8g"}]', '{"type": "range", "question": "ส่งข้อมูลทุก 10 วินาทีต่อเนื่อง 1 ชั่วโมง ควรได้ข้อมูลประมาณกี่จุด", "placeholder": "ตัวเลข", "unit": "จุด", "min": 340, "max": 365}', 30, 23, 75, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 4), 1, 'broker-security', 'ล็อก broker ด้วย ACL', 'จำกัดว่าผู้ใช้แต่ละคน publish / subscribe topic ใดได้ — บอร์ดหนึ่งปลอมเป็นอีกบอร์ดไม่ได้',
'ตอนนี้ทุกผู้ใช้ที่มีรหัสผ่าน publish topic ใดก็ได้ — บอร์ด `board1` ที่ถูกแฮกอาจส่งคำสั่งไปหาบอร์ดอื่น หรือปลอมข้อมูลในนามบอร์ดอื่น **ACL (Access Control List)** กำหนดสิทธิ์ราย topic

## สร้างไฟล์ `acl`

```ini
# ผู้ดูแล (เครื่องมือ MQTT Explorer / โปรแกรมอัตโนมัติ) — ทำได้ทุกอย่างใต้ bs4u/
user me
topic readwrite bs4u/#
topic read $SYS/#

# bridge — อ่านข้อมูลทุกบอร์ดเท่านั้น
user bridge
topic read bs4u/+/telemetry

# บอร์ด — เขียนได้เฉพาะ topic ของตัวเอง และอ่านคำสั่งของตัวเอง
# %u = ชื่อผู้ใช้ที่ล็อกอิน (ตั้งชื่อผู้ใช้ให้ตรงกับชื่ออุปกรณ์)
pattern write bs4u/%u/telemetry
pattern write bs4u/%u/status
pattern write bs4u/%u/reply
pattern read bs4u/%u/cmd
```

## เปิดใช้ใน mosquitto.conf

เพิ่มบรรทัดนี้ใต้ `password_file` (แก้ path ให้ตรงระบบ) แล้วเริ่ม Mosquitto ใหม่

```ini
acl_file /etc/mosquitto/acl
```

## ทดสอบสิทธิ์

```bash
# board1 ส่งคำสั่งให้ board2 — ต้องไม่มีผล (broker ทิ้งข้อความเงียบ ๆ)
mosquitto_pub -h localhost -u board1 -P "รหัส board1" -t "bs4u/board2/cmd" -m "fast"
# bridge พยายามส่งคำสั่ง — ต้องไม่มีผลเช่นกัน
mosquitto_pub -h localhost -u bridge -P "รหัส bridge" -t "bs4u/board1/cmd" -m "fast"
```

เปิด `mosquitto_sub` ด้วยผู้ใช้ `me` ดู `bs4u/#` ไว้ — ข้อความทั้งสองต้อง **ไม่ปรากฏ**

## หลัก Least privilege

ให้สิทธิ์ **น้อยที่สุดเท่าที่งานนั้นต้องใช้** — bridge แค่อ่าน บอร์ดเขียนได้แค่ของตัวเอง ถ้าส่วนใดถูกเจาะ ความเสียหายจำกัดอยู่ที่ส่วนนั้น

> ขั้นต่อไปของความปลอดภัยคือ **TLS** (พอร์ต 8883) เข้ารหัสข้อมูลระหว่างทาง ป้องกันการดักฟังรหัสผ่านใน Wi-Fi — จำเป็นเมื่อ broker อยู่บนอินเทอร์เน็ต',
   '[]', '{"type": "choice", "question": "ตาม ACL นี้ ผู้ใช้ board1 publish ไปที่ topic ใดได้", "options": ["bs4u/board2/cmd", "bs4u/board1/telemetry", "bs4u/#", "$SYS/broker"], "answer": 1}', 20, 27, 30, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 4), 2, 'multi-board', 'หลายบอร์ด หนึ่งระบบ', 'เพิ่มบอร์ดที่สอง (หรือบอร์ดจำลองบนคอมพิวเตอร์) แยก topic แยกอุปกรณ์บน TERRA และเทียบข้อมูลกัน',
'ระบบ IoT จริงมีอุปกรณ์หลายตัว — ภารกิจนี้ขยายเป็นอย่างน้อย **2 อุปกรณ์** ถ้ามีบอร์ดตัวเดียว ใช้บอร์ดจำลองบนคอมพิวเตอร์เป็นตัวที่สองได้

## 1. เตรียมอุปกรณ์ที่สอง

- สร้างผู้ใช้ MQTT: `mosquitto_passwd passwd board2` แล้วเริ่ม Mosquitto ใหม่
- บน TERRA: **+ เพิ่มอุปกรณ์** ชื่อ `board2` คัดลอก API key
- ใน `terra_bridge.py` เพิ่มใน `DEVICES`: `"board2": "trk_คีย์ของ board2",`

## 2a. ถ้ามีบอร์ดตัวที่สอง

ใช้โค้ดด่าน 2 แบบที่ตรงกับบอร์ดนั้น เปลี่ยนชื่อผู้ใช้ รหัสผ่าน และ `board1` → `board2` ทุกจุด (รวม client id — **ห้ามซ้ำกัน** ไม่อย่างนั้น broker จะเตะตัวเก่าออกทุกครั้งที่ตัวใหม่ต่อ)

## 2b. ถ้ามีบอร์ดตัวเดียว — บอร์ดจำลอง (`fake_board.py`)

```python
import json
import math
import random
import time
import paho.mqtt.client as mqtt

BASE = "bs4u/board2"
client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2, client_id="board2-sim")
client.username_pw_set("board2", "รหัส board2")
client.will_set(BASE + "/status", "offline", retain=True)
client.connect("localhost", 1883, keepalive=60)
client.loop_start()
client.publish(BASE + "/status", "online", retain=True)

t0 = time.time()
while True:
    minutes = (time.time() - t0) / 60
    temp = 30 + 3 * math.sin(minutes / 10 * 2 * math.pi) + random.uniform(-0.3, 0.3)   # แกว่งเป็นรอบ 10 นาที
    soil = max(0, 70 - minutes * 0.5 + random.uniform(-1, 1))                           # ดินค่อย ๆ แห้ง
    client.publish(BASE + "/telemetry", json.dumps({"temp": round(temp, 2), "soil": round(soil, 1)}))
    time.sleep(5)
```

## 3. ตรวจผล

- MQTT Explorer เห็น `bs4u/board1` และ `bs4u/board2` แยกกัน
- bridge แสดง `board1 200` และ `board2 200` สลับกัน
- TERRA Dashboard มี 2 การ์ดอุปกรณ์ ต่างคนต่างมีกราฟของตัวเอง

## ข้อควรรู้เมื่อขยายระบบ

| เรื่อง | แนวทาง |
|---|---|
| client id | ต้องไม่ซ้ำกันทั้งระบบ |
| ชื่อผู้ใช้ | หนึ่งอุปกรณ์หนึ่งผู้ใช้ (ใช้กับ ACL `%u` ได้พอดี) |
| โควตา TERRA | นับแยกต่ออุปกรณ์ — หลายบอร์ดไม่ทำให้ชนโควตากัน |',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}, {"name": "Keyestudio KS5019 ESP32 (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}, {"name": "Keyestudio ESP32-S3 N16R8 (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio ESP32-S3 CAM (MB0184)", "slug": "keyestudio-mb0184"}, {"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "Radxa Dragon Q6A (8GB)", "slug": "sbc-rx-rdx-q6a-8g"}]', '{"type": "choice", "question": "ถ้าสองบอร์ดใช้ client id เดียวกันเชื่อมต่อ broker พร้อมกัน จะเกิดอะไรขึ้น", "options": ["ทำงานได้ปกติ", "broker เตะตัวที่ต่ออยู่ก่อนออกทุกครั้งที่อีกตัวต่อเข้ามา ทำให้หลุดสลับกันไปมา", "ข้อมูลรวมกันอัตโนมัติ", "broker ปิดตัว"], "answer": 1}', 20, 27, 30, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 4), 3, 'payload-design', 'ออกแบบข้อมูลให้แดชบอร์ดอ่านง่าย', 'ตั้งชื่อฟิลด์ หน่วย และชนิดข้อมูลให้ TERRA ทำกราฟได้ และไม่เปลืองโควตา',
'แดชบอร์ดสวยหรือไม่ เริ่มจาก **รูปแบบ JSON** ที่บอร์ดส่ง

## TERRA ทำกราฟจากอะไร

TERRA ไล่ดูทุกฟิลด์ใน JSON แล้วให้เลือกทำกราฟเฉพาะฟิลด์ที่เป็น **ตัวเลข** — ข้อความ (string) แสดงในค่าล่าสุดได้ แต่ทำกราฟไม่ได้

| JSON | ผล |
|---|---|
| `{"temp": 30.5}` | ✅ ทำกราฟได้ |
| `{"temp": "30.5"}` | ❌ เป็นข้อความ (มีเครื่องหมายคำพูด) ทำกราฟไม่ได้ |
| `{"temp": "30.5 °C"}` | ❌ มีหน่วยปนในค่า |
| `{"sensor": {"temp": 30.5}}` | ❌ ซ้อนกันหลายชั้น — ฟิลด์ชั้นนอกเป็น object ไม่ใช่ตัวเลข |

## แนวทางตั้งชื่อ

- ตัวพิมพ์เล็ก ไม่มีช่องว่าง: `temp`, `humidity`, `soil`, `battery_v`
- **ใส่หน่วยในชื่อ** เมื่ออาจสับสน: `battery_v`, `distance_cm`, `pressure_hpa`
- ใช้ชื่อเดิมตลอด — เปลี่ยนจาก `temp` เป็น `temperature` กลางทาง กราฟจะแยกเป็นสองเส้น
- สถานะเปิด/ปิด ส่งเป็นตัวเลข `1` / `0` จะทำกราฟได้ (เช่น `pump: 1`)

## ปรับใน bridge ได้ (แปลงก่อนส่ง)

ถ้าบอร์ดส่งแบบซ้อนหรือเป็นข้อความ แก้ที่ bridge จุดเดียวโดยไม่ต้องแก้โค้ดบอร์ดทุกตัว

```python
def flatten(data, prefix=""):
    """{"sensor": {"temp": "30.5"}} → {"sensor_temp": 30.5}"""
    out = {}
    for key, value in data.items():
        name = f"{prefix}{key}"
        if isinstance(value, dict):
            out.update(flatten(value, name + "_"))
        elif isinstance(value, bool):
            out[name] = int(value)
        elif isinstance(value, (int, float)):
            out[name] = value
        else:
            try:
                out[name] = float(value)
            except (TypeError, ValueError):
                out[name] = value            # ข้อความจริง ๆ ส่งไปตามเดิม
    return out

print(flatten({"sensor": {"temp": "30.5", "ok": True}, "fw": "1.2.0"}))
```

แล้วใน `forward_loop()` เปลี่ยน `json=data` เป็น `json=flatten(data)`

## ประหยัดโควตาและพื้นที่

- ปัดทศนิยมให้พอเหมาะ (`round(temp, 1)`) — ความละเอียดเกินเซนเซอร์ไม่มีประโยชน์
- ไม่ต้องส่งฟิลด์ที่ไม่เปลี่ยน (เช่น เวอร์ชันเฟิร์มแวร์) ทุกครั้ง — ส่งตอนเริ่มทำงานผ่าน topic `status` ก็พอ',
   '[]', '{"type": "choice", "question": "JSON แบบใดที่ TERRA นำฟิลด์ temp ไปทำกราฟได้", "options": ["{\"temp\": \"30.5\"}", "{\"temp\": 30.5}", "{\"temp\": \"30.5 °C\"}", "{\"sensor\": {\"temp\": 30.5}}"], "answer": 1}', 20, 27, 25, 'published');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'mqtt-mosquitto') AND order_index = 4), 4, 'terra-dashboard-boss', 'ภารกิจบอส: ข้อมูลจากบอร์ดขึ้นแดชบอร์ด TERRA แล้วโชว์ผลงาน', 'ระบบครบวงจร บอร์ด → Mosquitto (ACL) → bridge → TERRA แสดงกราฟจริง แล้ว capture หน้าจอโพสต์แชร์ผลงาน',
'ภารกิจสุดท้าย — ประกอบทุกชิ้นเป็นระบบ IoT ที่ใช้งานได้จริง แล้วโชว์ผลงานให้เพื่อนเมกเกอร์ดู

```
บอร์ดของคุณ
   │  MQTT (ชื่อผู้ใช้ + ACL)
   ▼
Mosquitto บนคอมพิวเตอร์
   │
   ▼
terra_bridge.py (คิว + flatten + คุมโควตา)
   │  HTTPS + X-API-Key
   ▼
terra.bs4u-tech.com (แดชบอร์ด กราฟ แจ้งเตือน)
```

## เกณฑ์ผ่าน

1. **บอร์ดจริงอย่างน้อย 1 ตัว** (รุ่นใดก็ได้ในร้าน) ส่งข้อมูลผ่าน Mosquitto ที่เปิด `allow_anonymous false` และใช้ ACL
2. ข้อมูลอย่างน้อย **2 ฟิลด์ตัวเลข** (เช่น `temp` กับ `rssi` หรือค่าจากเซนเซอร์จริงที่คุณต่อเพิ่ม)
3. bridge ส่งขึ้น TERRA ต่อเนื่องจน **กราฟช่วง 1h มีข้อมูลต่อเนื่อง**
4. มีกฎแจ้งเตือนบน TERRA อย่างน้อย 1 ข้อ

## เก็บหลักฐานและโพสต์ผลงาน

1. เปิดหน้าอุปกรณ์ของคุณบน TERRA เลือกฟิลด์และช่วงเวลา **1h** ให้เห็นกราฟชัด
2. **Capture หน้าจอ** (Windows: `Win + Shift + S` · macOS: `Cmd + Shift + 4` · มือถือ: ปุ่มถ่ายภาพหน้าจอ)
   - ⚠️ ตรวจว่าในภาพ **ไม่มี API key** (`trk_...`) — ถ้ากด "แสดงคีย์" ไว้ให้ซ่อนก่อน
3. ถ่ายรูปบอร์ดของคุณที่กำลังทำงานอีก 1 ภาพ (ถ้ามี)
4. เลื่อนลงไปที่ฟอร์ม **แชร์ผลการทดลอง** ด้านล่างของหน้านี้ เลือกประเภท "ผลงาน" แนบภาพ แล้วเขียนเล่าสั้น ๆ:
   - ใช้บอร์ดรุ่นอะไร ส่งข้อมูลอะไร
   - ปัญหาที่เจอและวิธีแก้ (ช่วยเพื่อนที่เล่นทีหลังได้มาก)
   - (ไม่บังคับ) แนบ **ลิงก์แชร์สาธารณะ** ของ TERRA ให้คนอื่นเปิดดูกราฟสด

## เช็กลิสต์ก่อนโพสต์

| ✓ | รายการ |
|---|---|
| ☐ | ภาพไม่มี API key, รหัสผ่าน MQTT หรือรหัส Wi-Fi |
| ☐ | กราฟบน TERRA มีข้อมูลต่อเนื่อง |
| ☐ | บอกรุ่นบอร์ดและสิ่งที่วัด |

ผ่านภารกิจนี้แล้วคุณพิชิตแล็บ MQTT & Mosquitto 🎉 รับโบนัสพิชิตแล็บ — ตอนนี้คุณสร้างระบบ IoT แบบเดียวกับที่ใช้ในฟาร์มและโรงงานจริงได้แล้ว: อุปกรณ์ปลายทาง → broker ในพื้นที่ → gateway → คลาวด์',
   '[{"name": "Raspberry Pi Pico 2 W", "slug": "rpi-pico-2-w"}, {"name": "Keyestudio KS5019 ESP32 (USB-C)", "slug": "keyestudio-ks5019"}, {"name": "Keyestudio ESP32 WROOM-32D (KS0413)", "slug": "keyestudio-ks0413"}, {"name": "Keyestudio ESP32-S3 N16R8 (MD0750)", "slug": "keyestudio-md0750"}, {"name": "Keyestudio ESP32-S3 CAM (MB0184)", "slug": "keyestudio-mb0184"}, {"name": "Raspberry Pi 5 (4GB)", "slug": "raspberry-pi-rpi5-4gb-single"}, {"name": "Radxa Dragon Q6A (8GB)", "slug": "sbc-rx-rdx-q6a-8g"}]', '{"type": "choice", "question": "ก่อนโพสต์ภาพหน้าจอแดชบอร์ด TERRA ต้องตรวจว่าภาพไม่มีอะไร", "options": ["กราฟ", "ชื่ออุปกรณ์", "API key (trk_...) และรหัสผ่านต่าง ๆ", "ช่วงเวลา 1h"], "answer": 2}', 40, 55, 60, 'published');
