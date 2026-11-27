# phase-f-spoke-integration.md — เชื่อม Spoke เข้ากับ Stories submit API ของ Hub

ใช้คู่กับ `claude.md` (Phase F) และ `context.md` — เอกสารนี้สำหรับรันใน **repo ของ Spoke** (terra./iris./grow./ftia./synthlab.) ไม่ใช่ repo นี้ (`www.`) เพราะ Phase F ต้องแก้โค้ดฝั่ง Spoke ซึ่งอยู่คนละ repo ทำทีละ Spoke ได้ ไม่ต้องรอทำพร้อมกันหมด

---

## 1. บริบท (Context) — แนบไปพร้อม prompt ทุกครั้ง

### สถานะปัจจุบันของ Hub (www.bs4u-tech.com)

Hub มี endpoint สำหรับรับ story จาก Spoke แล้ว (deploy แล้ว, เป็น production):

```
POST https://www.bs4u-tech.com/api/stories/submit
Authorization: Bearer <SPOKE_SHARED_TOKEN>
Content-Type: application/json

{
  "project_slug": "terra",
  "title": "ชื่อเรื่องสั้น ๆ",
  "summary": "สรุปโจทย์ → วิธีที่ทำ (สั้น) → ผลลัพธ์วัดได้ ใน 200-300 คำ",
  "metrics": { "battery_days": 30, "cost_reduction_pct": 40 },
  "source_url": "https://terra.bs4u-tech.com/blog/rust/ep04-http-server"
}
```

`project_slug` ต้องเป็นค่าที่มีอยู่แล้วในทะเบียนของ Hub เท่านั้น: `terra`, `iris`, `grow`, `ftia`, `synthlab`, `pwd`, `lpr-aicam` (ยังไม่มี subdomain จริง สถานะ `planned`)

`metrics` เป็น object อิสระ (key อะไรก็ได้) — เก็บเป็น JSON ดิบ ไม่ validate schema ฝั่ง Hub, ใช้แสดงผลตรง ๆ บนหน้า `/stories` เป็น `"key: value"`

**Response:**
- `201 { "id": 3, "status": "pending" }` — สำเร็จ, เข้าคิวรออนุมัติ (ยังไม่ขึ้นหน้า public จนกว่า admin จะกด approve ที่ `/admin/stories/` ของ Hub)
- `401 { "error": "Unauthorized" }` — token ผิด/ไม่ได้ส่ง header
- `400 { "error": "..." }` — ขาด field ที่จำเป็น (`project_slug`, `title`, `summary`, `source_url` — บังคับทั้ง 4)
- `404 { "error": "Unknown project_slug: ..." }` — `project_slug` ไม่ตรงกับที่ลงทะเบียนไว้ (พิมพ์ผิด หรือ Hub ยังไม่ได้เพิ่ม)

### กฎว่าเมื่อไหร่ควร submit (จาก context.md ข้อ 4 + prompt.md Stories template)

- ส่งเฉพาะ Build Log ที่ **มีผลลัพธ์วัดได้จริง** (ตัวเลข/เปรียบเทียบก่อน-หลัง) เท่านั้น — ถ้ายังไม่มีตัวเลขจริง **ห้าม submit**
- `source_url` ต้องลิงก์กลับไปหน้า Build Log เต็มที่ subdomain ของ Spoke เอง (ไม่ใช่ลิงก์ไปหน้าอื่น) และต้องเป็น URL เต็มแบบ `https://` เท่านั้น (อย่างอื่นได้ `400`) — `title`/`summary` ต้องเป็นข้อความ, `metrics` ต้องเป็น object
- Hub เป็นคน**อนุมัติ**ก่อนถึงจะ public — ฝั่ง Spoke ไม่ต้องกังวลเรื่อง spam/คุณภาพเกินไป แต่ควร submit เฉพาะที่คิดว่าคุ้มค่าจริง ๆ เพื่อไม่ให้ Hub ต้องคัดทิ้งเยอะ

### Secret ที่ต้องมีก่อน integration นี้จะทำงานได้

`SPOKE_SHARED_TOKEN` เป็น shared secret ตัวเดียวกันทั้งฝั่ง Hub และทุก Spoke (ไม่ใช่คนละค่าต่อ Spoke ในตอนนี้ — solo-operator scale ตาม claude.md) **เจ้าของโปรเจกต์เป็นคนตั้งค่าเอง** ทั้งสองฝั่ง (ไม่ควรให้ session ที่ไม่เห็นทั้งสอง repo พร้อมกันสร้างค่าเอง):

```bash
# ฝั่ง Hub (repo www.) — ทำไปแล้วหรือยังต้องทำ ดู README.md ของ repo นั้น
npx wrangler pages secret put SPOKE_SHARED_TOKEN --project-name=bs4u-tech

# ฝั่ง Spoke (repo นี้) — ชื่อ command อาจต่างกันถ้า Spoke ไม่ได้ deploy ด้วย Pages
npx wrangler secret put SPOKE_SHARED_TOKEN
```

ถ้า session ที่ทำ integration นี้ไม่รู้ค่า token จริง ให้ถามเจ้าของโปรเจกต์ตรง ๆ แทนที่จะเดา/สร้างเอง

### สิ่งที่ Hub **ไม่รู้** เกี่ยวกับ Spoke — session ที่ implement ต้องสำรวจเอง

repo นี้ (Hub) ไม่มีสิทธิ์เข้าถึง repo ของ Spoke ใด ๆ ดังนั้นเอกสารนี้ไม่สามารถระบุ path ไฟล์ที่ต้องแก้ในฝั่ง Spoke ได้ — session ที่ทำงานใน repo ของ Spoke ต้องสำรวจก่อนว่า:
1. Build Log entries เก็บอยู่ที่ไหน (D1 ของ Spoke เอง ตาม GROW Architecture pattern, หรือรูปแบบอื่น)
2. มีหน้า admin สำหรับ mark ว่า entry ไหน "มีผลลัพธ์เด่น" อยู่แล้วหรือยัง
3. ควร submit อัตโนมัติตอน publish entry ที่ mark ไว้ หรือทำเป็นปุ่ม manual ในหน้า admin (แนะนำ **manual button** มากกว่า auto — เพราะกฎข้อ "ต้องมีผลลัพธ์จริง" ควรให้คนตัดสินใจ ไม่ auto-detect)
4. ต้องกัน submit ซ้ำอย่างไร (เช่น เก็บ flag `submitted_to_hub_at` ไว้ที่ entry เดิมของ Spoke เอง แล้วซ่อนปุ่มถ้า submit ไปแล้ว)

---

## 2. Prompt Template — ใช้ตอนเริ่ม session ใน repo ของ Spoke

แทนที่ `{{SPOKE_NAME}}` และ `{{SPOKE_DOMAIN}}` แล้ววางในเซสชันที่เปิดอยู่ใน repo ของ Spoke นั้น (แนบไฟล์นี้ทั้งไฟล์ไปด้วย):

```
คุณกำลังทำงานใน repo ของ {{SPOKE_NAME}} ({{SPOKE_DOMAIN}}) ซึ่งเป็นหนึ่งใน Spoke
ของระบบนิเวศ BS4U Tech งานนี้คือ Phase F ของแผน migration ที่ทำใน repo ของ www.
(Hub) ไปแล้ว — อ่านบริบทเต็มในไฟล์ phase-f-spoke-integration.md ที่แนบมา (ส่วนที่ 1)
ก่อนเริ่ม

เป้าหมาย: เพิ่มการเชื่อมต่อจาก {{SPOKE_NAME}} ไปยัง Hub's Stories submit API
(POST https://www.bs4u-tech.com/api/stories/submit) เพื่อให้ Build Log ที่มีผล
ลัพธ์เด่นของโปรเจกต์นี้ถูกส่งเข้าสารบัญรวมที่ www.bs4u-tech.com/stories/ ได้

ให้คุณ:
1. สำรวจ repo นี้ก่อนว่า Build Log entries เก็บอยู่ที่ไหน (D1/Worker/อื่น ๆ) และ
   มีหน้า admin สำหรับจัดการเนื้อหาอยู่แล้วหรือไม่ (ตาม pattern GROW Architecture
   Phase 1 — password-gated admin form)
2. ออกแบบวิธีเชื่อมต่อที่เหมาะกับโครงสร้างที่มีอยู่จริง — แนะนำให้เป็น "ปุ่ม manual"
   ในหน้า admin ของ Spoke เอง (เช่น "ส่งเข้า Stories ของ Hub") มากกว่า auto-submit
   ตอน publish เพราะต้องมีคนตัดสินใจว่า entry นั้น "มีผลลัพธ์วัดได้จริง" ตามกฎใน
   context.md ข้อ 4 ก่อน ไม่ใช่ทุก entry ควร submit
3. เรียก API ตาม contract ที่ระบุไว้ในส่วนที่ 1 ของ phase-f-spoke-integration.md
   ให้ตรงเป๊ะ (field names, auth header, error handling ทั้ง 400/401/404)
4. ป้องกันการ submit ซ้ำสำหรับ entry เดียวกัน (เก็บ state ไว้ฝั่ง Spoke เอง)
5. ใช้ secret ชื่อ SPOKE_SHARED_TOKEN (ตั้งค่าด้วย `wrangler secret put
   SPOKE_SHARED_TOKEN` หรือคำสั่งที่ตรงกับ deploy tooling ของ repo นี้) — ถ้ายังไม่มี
   ค่าจริง ให้ถามเจ้าของโปรเจกต์ อย่าสร้าง/เดาเอง เพราะต้องตรงกับค่าฝั่ง Hub
6. ทดสอบเรียก endpoint จริงด้วย token ทดสอบก่อน (ควรได้ 401 ถ้า token ผิด, 201
   ถ้าถูกต้อง) แล้วรายงานผลกลับมาว่า integration ทำงานจริง ไม่ใช่แค่ compile ผ่าน

Non-goals: ห้ามแก้โครงสร้าง D1/R2/Workers อื่นของ {{SPOKE_NAME}} นอกเหนือจากที่
จำเป็นสำหรับ integration นี้ และห้ามเปลี่ยน URL/routing เดิมของ Build Log ที่มีอยู่
```

---

## 3. Checklist ก่อนถือว่า Phase F เสร็จสำหรับ Spoke หนึ่ง ๆ

- [ ] `SPOKE_SHARED_TOKEN` ตั้งค่าตรงกันทั้งฝั่ง Hub และ Spoke นี้แล้ว
- [ ] มีวิธี (ปุ่ม/คำสั่ง) ส่ง Build Log entry เข้า Hub ได้จริงจากใน repo ของ Spoke
- [ ] ทดสอบ submit จริงอย่างน้อย 1 ครั้ง แล้วเห็น entry ขึ้นสถานะ pending ที่
      `/admin/stories/` ของ Hub
- [ ] Admin ของ Hub กด approve แล้วเห็น entry ขึ้นที่ `www.bs4u-tech.com/stories/` จริง
- [ ] มีกลไกกันการ submit entry เดียวกันซ้ำ
