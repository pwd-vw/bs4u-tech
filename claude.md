# CLAUDE.md — www.bs4u-tech.com: Static → CMS Migration Brief
Handoff document สำหรับ Claude Code — อ่านคู่กับ `context.md` และ `prompt.md` (v2) ในโฟลเดอร์เดียวกัน เพื่อเข้าใจ content strategy ก่อนแตะโค้ด

---

## 1. เป้าหมาย

แปลง `www.bs4u-tech.com` จาก**เนื้อหาตายตัว (static)** ให้เป็น **CMS-driven** โดย:
- เก็บเนื้อหาใน **Cloudflare D1** (ไม่ hardcode ในไฟล์ .astro/.md/.tsx อีกต่อไป)
- เก็บรูปภาพ/สื่อใน **Cloudflare R2 bucket ชื่อ `pwd-bucket`** (บัคเก็ตเดียวกันที่ใช้ร่วมกับ subdomain อื่นในเครือ — TERRA/IRIS/GROW/FTIA/SynthLab)
- สามารถ list รูปภาพ สื่อได้ทั้งหมดใน bucket จัดหมวดหมู่ตาม subdomain แต่ตอน upload ให้เลือกอัพโหลดตาม subdomain ได้
- รองรับโครงสร้าง **หลายวิชา (multi-subject)** ไม่ผูกกับ Computer Vision อย่างเดียว
- www. ทำหน้าที่เป็น **Hub** ที่รวบรวม "Stories" (สารบัญไฮไลต์) จาก Spoke subdomain ทั้งหมด

**สำคัญ:** งานนี้แก้เฉพาะ `www.bs4u-tech.com` เท่านั้น — ไม่ต้องแตะโครงสร้างของ terra./iris./grow./ftia./synthlab. (มีระบบ Workers+D1+R2 ของตัวเองอยู่แล้วตาม pattern ของ GROW Architecture doc) ยกเว้นจุดที่ระบุไว้ในข้อ 6 (API สำหรับส่ง Story เข้า Hub)

---

## 2. สถานะปัจจุบัน (Static)

เว็บมี 5 ส่วน เป็นหน้า static ทั้งหมด:
- `/learn/` — 8 บทเรียน Computer Vision เรียงลำดับ ต้องเปลี่ยนชื่อ path เป็น `/foundations/computer-vision/`
- `/tutorials/` — คู่มือฮาร์ดแวร์ (Pi 5, Radxa DRAGON Q6A) — ย้ายเข้า D1 แล้ว (ดู Phase E ด้านล่าง)
- `/tools/` — cheatsheet (ปัจจุบันมี 1 รายการ) → ย้ายเป็น `/tools/computer-vision/`
- `/blog/` — 8 บทความ
- `/stories/` — 1 เคส (ต้องกลายเป็นสารบัญรวมจากทุก Spoke)

---

## 3. สถาปัตยกรรมเป้าหมาย

```
Cloudflare Pages (www.bs4u-tech.com — frontend)
        │
Cloudflare Workers (API layer)
   ├── GET  /api/subjects
   ├── GET  /api/foundations/:subject
   ├── GET  /api/foundations/:subject/:slug
   ├── GET  /api/tools/:subject
   ├── GET  /api/blog
   ├── GET  /api/blog/:slug
   ├── GET  /api/stories                    ← รวมจากทุก Spoke
   ├── POST /api/stories/submit             ← Spoke เรียกมาส่ง highlight (auth token)
   └── POST /api/admin/*                    ← เขียน/แก้ไขเนื้อหา (password-gated, ตาม pattern GROW Phase 1)
        │
   ┌────┴─────┐
   D1 (content)      R2 bucket: pwd-bucket
                      /www/{slug}/{filename}      ← รูปของ www. เอง
                      /terra/{slug}/{filename}    ← ใช้ prefix แยกตาม Spoke กันชนกัน
                      /iris/... /grow/... /ftia/... /synthlab/...
```

---

## 4. D1 Schema — เสนอ

```sql
-- วิชา (ขยายได้ไม่จำกัด ไม่ผูก Computer Vision)
CREATE TABLE subjects (
  id INTEGER PRIMARY KEY,
  slug TEXT UNIQUE NOT NULL,        -- 'computer-vision', 'machine-learning'
  name_th TEXT NOT NULL,
  name_en TEXT NOT NULL,
  description TEXT,
  sort_order INTEGER DEFAULT 0,
  status TEXT DEFAULT 'active'      -- active | coming_soon
);

-- บทความพื้นฐาน (เดิมคือ /learn)
CREATE TABLE foundation_articles (
  id INTEGER PRIMARY KEY,
  subject_id INTEGER REFERENCES subjects(id),
  slug TEXT NOT NULL,
  title TEXT NOT NULL,
  summary TEXT,
  body_md TEXT NOT NULL,
  order_index INTEGER,
  colab_url TEXT,
  github_url TEXT,
  seo_title TEXT,
  seo_description TEXT,
  faq_json TEXT,                    -- [{q, a}, ...] สำหรับ GEO/FAQ schema
  status TEXT DEFAULT 'draft',       -- draft | published
  created_at TEXT, updated_at TEXT,
  UNIQUE(subject_id, slug)
);

-- เครื่องมือ/cheatsheet
CREATE TABLE tools (
  id INTEGER PRIMARY KEY,
  subject_id INTEGER REFERENCES subjects(id),
  related_foundation_id INTEGER REFERENCES foundation_articles(id),
  slug TEXT NOT NULL,
  title TEXT NOT NULL,
  formula_snippet TEXT,
  code_snippet TEXT,
  colab_url TEXT,
  status TEXT DEFAULT 'draft'
);

-- บล็อก (มุมมองประยุกต์ใช้ทั่วไป — ไม่เจาะจงโปรเจกต์)
CREATE TABLE blog_posts (
  id INTEGER PRIMARY KEY,
  related_foundation_id INTEGER REFERENCES foundation_articles(id),
  slug TEXT NOT NULL,
  title TEXT NOT NULL,
  hook TEXT,
  body_md TEXT NOT NULL,
  dedup_criteria TEXT,               -- ระบุว่าเข้าเกณฑ์ข้อไหนใน context.md ข้อ 5
  seo_title TEXT, seo_description TEXT,
  status TEXT DEFAULT 'draft',
  published_at TEXT
);

-- คู่มือฮาร์ดแวร์ (เดิมคือ /tutorials — content collection, ย้ายเข้า D1 ใน 0005_tutorials.sql)
CREATE TABLE tutorials (
  id INTEGER PRIMARY KEY,
  slug TEXT UNIQUE NOT NULL,
  title TEXT NOT NULL,
  device TEXT NOT NULL,             -- raspberry-pi5 | radxa-dragon-q6a | edge-generic
  level TEXT DEFAULT 'beginner',    -- beginner | intermediate | advanced
  order_index INTEGER,
  description TEXT,
  github_path TEXT,
  body_md TEXT NOT NULL,
  seo_title TEXT,
  seo_description TEXT,
  faq_json TEXT,
  tags TEXT,
  status TEXT DEFAULT 'draft',
  created_at TEXT, updated_at TEXT
);

-- ทะเบียนโปรเจกต์ในเครือ (Spoke registry)
CREATE TABLE projects (
  id INTEGER PRIMARY KEY,
  slug TEXT UNIQUE NOT NULL,         -- 'terra', 'iris', 'grow', 'ftia', 'synthlab', 'lpr'
  name TEXT NOT NULL,
  subdomain_url TEXT NOT NULL,
  description TEXT,
  status TEXT DEFAULT 'active'       -- active | scaffold | planned
);

-- Stories: สารบัญรวม (Spoke ส่งเข้ามาผ่าน API)
CREATE TABLE stories (
  id INTEGER PRIMARY KEY,
  project_id INTEGER REFERENCES projects(id),
  title TEXT NOT NULL,
  summary TEXT NOT NULL,
  metrics_json TEXT,                 -- {"key": "value"} ตัวเลขผลลัพธ์
  source_url TEXT NOT NULL,          -- ลิงก์กลับ Build Log เต็มที่ Spoke
  is_featured INTEGER DEFAULT 0,
  submitted_at TEXT,
  status TEXT DEFAULT 'pending'      -- pending | approved | published
);
```

---

## 5. R2 bucket convention

**ใช้บัคเก็ตเดียว `pwd-bucket` ร่วมกับทุก Spoke** (ไม่สร้างบัคเก็ตใหม่แยกสำหรับ www.) แบ่งด้วย path prefix:

```
pwd-bucket/
  www/foundations/{subject}/{slug}/...
  www/blog/{slug}/...
  terra/...   iris/...   grow/...   ftia/...   synthlab/...
```

ให้ใช้ `pwd-bucket` ที่ถูกสร้างไว้แล้ว  — **ห้ามสร้างบัคเก็ตใหม่ซ้ำ**

---

## 6. การรวม Stories ข้าม Subdomain (สำคัญที่สุดของงานนี้)

แต่ละ Spoke (terra./iris./grow./ftia./synthlab.) เมื่อมี Build Log ที่มีผลลัพธ์น่าสนใจ จะเรียก:

```
POST https://www.bs4u-tech.com/api/stories/submit
Headers: Authorization: Bearer {SPOKE_SHARED_TOKEN}
Body: { project_slug, title, summary, metrics, source_url }
```

- Token ตรวจสอบง่ายๆ (shared secret เดียวกันทุก Spoke พอสำหรับ solo-operator scale — ไม่ต้องทำ OAuth เต็มรูปแบบ)
- Story ที่ส่งเข้ามาสถานะเริ่มต้น `pending` — ต้องมี admin approve ก่อนขึ้น `/stories` จริง (กันสแปม/เนื้อหาไม่พร้อม)
- หน้า `/stories` ของ www. query จาก DB นี้โดยตรง ไม่ต้อง fetch ข้าม subdomain แบบ real-time (เร็วกว่า เสถียรกว่า)

---

## 7. Routing เปลี่ยนแปลง

| เดิม | ใหม่ | หมายเหตุ |
|---|---|---|
| `/learn/` | `/foundations/` (index วิชา) | เปลี่ยนคำ "หลักสูตร"→"พื้นฐาน" ในทุก UI label |
| `/learn/03-filters/` | `/foundations/computer-vision/03-filters/` | เพิ่ม subject slug |
| `/tools/image-filter/` | `/tools/computer-vision/image-filter/` | เพิ่ม subject slug |
| `/blog/...` | คงเดิม | ไม่ผูก subject โดยตรง (บล็อกคาบเกี่ยวหลายวิชาได้) |
| `/stories/` | คงเดิม แต่ backend เปลี่ยนเป็น query จาก `stories` table | เพิ่ม filter ตาม `project_id` ได้ในอนาคต |

**สำคัญ:** ต้องทำ 301 redirect จาก URL เก่า (`/learn/...`) ไปหา URL ใหม่ (`/foundations/computer-vision/...`) ทุกเส้นทาง เพื่อไม่เสีย SEO ที่มีอยู่แล้ว

---

## 8. Admin / CMS เข้าเนื้อหา

ใช้ pattern เดียวกับที่ GROW วางไว้แล้ว (Phase 1 ของ GROW Architecture): **ฟอร์ม admin แบบ password-gated ธรรมดา** ไม่ต้องมีระบบ user management เต็มรูปแบบ (solo-operator scale) — ฟอร์มสำหรับ:
- เพิ่ม/แก้ subject, foundation article, tool, blog post
- Approve/reject stories ที่ Spoke ส่งเข้ามา
- โครงสร้างของฟอร์ม CMS ต้องสอดคล้องเหมาะสมกับ SEO/GEO อย่างมีประสิทธิภาพ มี Alt Text สำหรับรูปภาพอย่างเหมาะสม
---

## 9. ขั้นตอนแนะนำ (Phased)

- [x] **Phase A:** สร้าง D1 schema (`migrations/0001_init.sql`) + seed ข้อมูลเดิมทั้งหมด (8 บทพื้นฐาน CV, 1 tool, 8 blog, 1 story, 8 projects) เข้า DB `bs4u-tech-cms` — เสร็จ 2569-07-22
- [x] **Phase B:** แปลง Astro เป็น SSR (`@astrojs/cloudflare`) แล้วเปลี่ยนหน้า frontend ให้ query จาก D1 ผ่าน `src/lib/content.ts` + `/api/*` endpoints (Astro endpoints แทน Workers แยก — deploy เป็น Worker เดียวกับ Pages) — `/foundations`, `/tools`, `/blog`, `/stories` ทำครบแล้ว — เสร็จ 2569-07-22
- [x] **Phase C:** ทำ 301 redirect จาก `/learn/*` → `/foundations/computer-vision/*` และ `/tools/image-filter` → `/tools/computer-vision/image-filter` — เสร็จ 2569-07-22
- [x] **Phase D:** สร้าง `POST /api/stories/submit` (Bearer `SPOKE_SHARED_TOKEN`) + admin approve/reject queue ที่ `/admin/stories/` — เสร็จ 2569-07-22 (ยังไม่ได้ตั้งค่า `SPOKE_SHARED_TOKEN` secret จริงบน production — ต้องตั้งก่อน Spoke จะเรียกได้)
- [x] **Phase E:** ทำฟอร์ม admin เขียน/แก้เนื้อหาที่ `/admin/content/` (password-gated ด้วย `ADMIN_TOKEN` เดิม) — CRUD ครบ subjects/foundations/tools/blog — เสร็จ 2569-07-22
- [x] **Phase E.1:** ย้าย `/tutorials/` จาก astro:content (markdown ไฟล์) เข้า D1 (`migrations/0005_tutorials.sql`) + เพิ่ม CRUD tab ที่ `/admin/content/` (`/api/admin/tutorials`) — เดิมถูกเลื่อนไว้ใน Phase A/B เพราะ priority ต่ำกว่า ตอนนี้ตามระบบ CMS เดียวกับ foundations/tools/blog ครบแล้ว — เสร็จ 2569-08-10 (**ต้อง apply migration บน remote/production ก่อนใช้งานจริง**: `npx wrangler d1 migrations apply bs4u-tech-cms --remote`)
- [ ] **Phase F:** ประสานแต่ละ Spoke ให้เรียก submit API เมื่อมี Build Log ที่มีผลลัพธ์เด่น (งานนี้ทำทีละ Spoke ไม่ต้องรอทำพร้อมกันหมด) — **ทำจาก repo นี้ไม่ได้** เพราะต้องแก้โค้ดฝั่ง terra./iris./grow./ftia./synthlab. เอง (คนละ repo) ดู contract เต็ม + prompt template พร้อมใช้ใน [`phase-f-spoke-integration.md`](phase-f-spoke-integration.md) (แนบไฟล์นั้นไปพร้อม prompt ตอนเปิด session ใน repo ของแต่ละ Spoke)

---

## 10. Non-goals (อย่าทำในงานนี้)

- ไม่แตะโครงสร้าง Workers/D1/R2 ของ terra./iris./grow./ftia./synthlab. โดยตรง (ยกเว้นเพิ่ม call ไปยัง submit API ตาม Phase F)
- ไม่ต้องทำระบบสมาชิก/login เต็มรูปแบบ (ยังไม่ถึงเวลา — ตาม WIP/focus ปัจจุบันของธุรกิจ)
- ไม่ต้องรองรับหลายภาษา (i18n) ในรอบนี้

## 11. คำถามที่ควรถามเจ้าของโปรเจกต์ก่อนเริ่ม (ถ้ายังไม่ชัด) — ตอบแล้วระหว่าง migration นี้

1. ~~`pwd-bucket` มีอยู่แล้วจริงหรือยัง~~ — มีอยู่แล้ว ผูก binding `MEDIA_BUCKET` ไว้ตั้งแต่ก่อน migration นี้ (ใช้ร่วมกับ admin media library)
2. ~~Framework ปัจจุบันของ www.~~ — Astro, เดิม static เปลี่ยนเป็น **SSR** (`@astrojs/cloudflare`) ระหว่าง migration นี้ เพราะต้องการให้ admin แก้เนื้อหาแล้วเห็นผลทันทีไม่ต้อง rebuild (ตัดสินใจร่วมกับเจ้าของโปรเจกต์ — เคยพิจารณาเปลี่ยนไปใช้ Vue+Vite SPA แบบ Spoke อื่นด้วย แต่ไม่เลือกเพราะ www. เป็น SEO/GEO-critical Hub ที่ SSR ให้ meta/canonical ถูกต้องทุกหน้าโดยไม่ต้องเขียน SEO-injection function แยกรายหน้า)
3. Shared token สำหรับ Spoke→Hub submit API — ใช้ pattern เดียวกับ `ADMIN_TOKEN` เดิม (Bearer secret ผ่าน `wrangler pages secret put SPOKE_SHARED_TOKEN`) แต่**ยังไม่ได้ตั้งค่าจริงบน production** และยังไม่ได้แจกให้แต่ละ Spoke — ต้องทำก่อน Phase F จะใช้งานได้จริง