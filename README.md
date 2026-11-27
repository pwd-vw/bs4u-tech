# BS4U Tech — Hub (www.bs4u-tech.com)

www. คือ **Hub** ของระบบนิเวศ BS4U Tech: พื้นฐานความรู้ (multi-subject, เริ่มจาก Computer Vision), เครื่องมือ/cheatsheet, บล็อก และสารบัญรวม Stories จากทุก Spoke (terra./iris./grow./ftia./synthlab.) ดูรายละเอียด content strategy ใน `context.md` และแผน migration ใน `claude.md`.

## โครงสร้าง

- **Frontend**: Astro (SSR) บน Cloudflare Pages ผ่าน `@astrojs/cloudflare` — build ออกมาเป็น `dist/_worker.js` เดียว
- **Content**: Cloudflare **D1** (`bs4u-tech-cms`) — ตาราง `subjects`, `foundation_articles`, `tools`, `blog_posts`, `projects`, `stories` (schema เต็มใน `migrations/0001_init.sql`) เข้าถึงผ่าน `src/lib/content.ts`
- **Media**: Cloudflare **R2** bucket `pwd-bucket` (ใช้ร่วมกับ Spoke อื่น แยก path ด้วย prefix `{track}/{slug}/{filename}`)
- **API**: `src/pages/api/**` (Astro endpoints) — public reads (`/api/subjects`, `/api/foundations/:subject[/:slug]`, `/api/tools/:subject`, `/api/blog[/:slug]`, `/api/stories`), Spoke submission (`POST /api/stories/submit`), admin CRUD (`/api/admin/*`, Bearer `ADMIN_TOKEN`)
- **`/tutorials/`**: ยังเป็น Astro content collection (`src/content/tutorials/*.md`, prerendered) — ไม่ได้ย้ายเข้า D1 ตามที่ระบุใน `claude.md` (priority ต่ำกว่า)
- **Admin**: `/admin/content/` (CRUD subjects/foundations/tools/blog), `/admin/stories/` (approve/reject), `/admin/media/` (อัพโหลดรูปเข้า R2) — token-gated, ไม่อยู่ใน public nav, กัน index ผ่าน `robots.txt`

## ความต้องการของระบบ

- **Node.js 20** ขึ้นไป (`.node-version` / `.nvmrc`)

```bash
npm install
npm run dev
```

`npm run dev` (`astro dev`) ไม่มี D1/R2 binding จริง — endpoint ที่ต้องใช้ DB จะ error ตอน dev ปกติ ให้ทดสอบผ่าน `wrangler pages dev` แทน (ดูหัวข้อถัดไป)

## ทดสอบ local แบบเต็ม (พร้อม D1 + R2)

```bash
npm run build
npx wrangler pages dev dist
```

ต้องมีไฟล์ `.dev.vars` (ไม่ commit เข้า git) เก็บ secret สำหรับทดสอบ:

```
ADMIN_TOKEN=your-local-test-token
SPOKE_SHARED_TOKEN=your-local-test-token
```

`wrangler pages dev` จะอ่าน D1/R2 binding จาก `wrangler.toml` เอง (D1 local state เก็บใน `.wrangler/state/v3/d1` — ต้อง apply migration ด้วย `--local` ก่อนถึงจะมีตาราง):

```bash
npx wrangler d1 execute bs4u-tech-cms --local --file=migrations/0001_init.sql
npx wrangler d1 execute bs4u-tech-cms --local --file=migrations/0002_seed_projects.sql
npx wrangler d1 execute bs4u-tech-cms --local --file=migrations/0003_seed_content.sql
```

`migrations/0003_seed_content.sql` ถูก generate จาก `scripts/build-seed-sql.mjs` (อ่านจาก markdown เดิมที่เคยอยู่ใน `src/content/learn` และ `src/content/blog` ก่อนย้ายเข้า D1) — รันสคริปต์นี้ใหม่ได้ถ้าต้องการ regenerate จาก source เดิม แต่ตามปกติไม่ต้องรันซ้ำเพราะเนื้อหาแก้ผ่าน `/admin/content/` แล้ว

## Deploy ไป Cloudflare Pages

```bash
npm run deploy
```

(เทียบเท่า `npm run build && wrangler pages deploy dist --project-name=bs4u-tech`)

### Secrets ที่ต้องตั้งก่อนใช้งานได้เต็มรูปแบบ

```bash
npx wrangler pages secret put ADMIN_TOKEN --project-name=bs4u-tech
npx wrangler pages secret put SPOKE_SHARED_TOKEN --project-name=bs4u-tech
```

- `ADMIN_TOKEN` — ใช้ล็อกอินหน้า `/admin/*` ทั้งหมด (เก็บไว้ตั้งแต่ก่อน migration นี้)
- `SPOKE_SHARED_TOKEN` — ใช้โดยแต่ละ Spoke (terra./iris./grow./ftia./synthlab.) เวลาเรียก `POST /api/stories/submit` ต้องตั้งค่าเดียวกันไว้ที่ฝั่ง Spoke ด้วย (คนละ repo — ไม่ได้อยู่ใน repo นี้ — ดู contract เต็ม + prompt สำหรับไปทำที่ repo ของแต่ละ Spoke ใน [`phase-f-spoke-integration.md`](phase-f-spoke-integration.md))

### Apply migration บน D1 จริง (remote) หลังแก้ schema

```bash
npx wrangler d1 execute bs4u-tech-cms --remote --file=migrations/000X_xxx.sql
```

## หลัง Deploy

- **AdSense**: หลังอนุมัติ site ให้ uncomment และใส่ `ca-pub-XXXXXXXXXX` ใน `src/layouts/BaseLayout.astro`
- **301 redirects**: `/learn/*` → `/foundations/computer-vision/*`, `/tools/image-filter` → `/tools/computer-vision/image-filter` (คงไว้เพื่อรักษา SEO เดิม — อย่าลบ)

## Pipeline เนื้อหาอัตโนมัติ

ดูคำอธิบายและตัวอย่างในโฟลเดอร์ `pipeline/` สำหรับการตั้งค่า Google Cloud Workflows + Cloud Function (Gemini + Blogger API + อัปเดต www ผ่าน Git push หรือ Pages API) — pipeline นี้ยังอ้างอิงโครงสร้างเดิมก่อน migration เป็น D1 อาจต้องปรับ endpoint ให้เขียนเข้า `/api/admin/*` แทนการ commit ไฟล์ .md

## Security tests

```bash
npm run test:security
```

ตรวจ XSS และลิงก์อันตรายในหน้า admin, หน้าสาธารณะ, Markdown, การรับ story/เนื้อหาจากภายนอก และการอัปโหลดสื่อ
รันในเครื่องด้วย D1/R2 ชั่วคราว (ไม่แตะ `.wrangler/state` และไม่ต่อ production) ต้องมี Google Chrome และ `sqlite3`
รันก่อน deploy ทุกครั้งที่แก้ `src/lib/`, หน้า admin หรือ API ที่รับข้อมูลจากภายนอก · ใช้พอร์ต 8797 (เปลี่ยนด้วย `PORT=`)

