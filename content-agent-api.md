# content-agent-api.md — Content-Agent Submit API (www.bs4u-tech.com)

เอกสารสำหรับ **AI Agent session ภายนอก** (คนละ session/repo กับ session ที่ดูแล Hub นี้) ที่ต้องการโพสต์เนื้อหาฉบับร่างเข้า CMS ของ `www.bs4u-tech.com` — ครอบคลุม 4 ประเภทเนื้อหา: foundation articles, tools, blog posts, tutorials

**ไม่ใช่** สำหรับ Spoke→Hub story submission (`POST /api/stories/submit`, token คนละตัว) — ดู `phase-f-spoke-integration.md` สำหรับ Stories

---

## 1. หลักการออกแบบ (อ่านก่อนเริ่ม)

- เข้าถึงเนื้อหาผ่าน **API เท่านั้น** ห้ามให้ agent เข้าถึง D1 binding, wrangler API token, connection string หรือรันคำสั่ง SQL ตรง ๆ เด็ดขาด — ทุก endpoint ด้านล่าง validate field และบังคับ business rule (เช่น สถานะ draft) ในระดับ application ซึ่งการต่อ DB ตรงจะข้ามการป้องกันนี้ไปหมด
- ทุก endpoint เหล่านี้ **สร้างได้อย่างเดียว (create-only)** — ส่ง `id` มาก็ถูกเพิกเฉย ไม่มีทาง update/overwrite แถวเดิม และไม่มี endpoint สำหรับ delete บน token นี้
- ทุกแถวที่สร้างจะถูก**บังคับเป็น `status: "draft"`** เสมอ ไม่ว่าใน body จะส่ง `status` มาเป็นอะไร — เนื้อหาจะยังไม่ขึ้นหน้า public จนกว่า admin ตัวจริงจะเข้าไปกด publish ที่ `/admin/content/`
- Token (`CONTENT_AGENT_TOKEN`) เป็นคนละค่ากับ `ADMIN_TOKEN`/`JWT_SECRET`/`SPOKE_SHARED_TOKEN` — scope แคบสุดเท่าที่จำเป็น (สร้าง draft เท่านั้น) เพื่อให้ revoke/rotate ได้อิสระโดยไม่กระทบระบบอื่น

---

## 2. Endpoints

Base URL: `https://www.bs4u-tech.com`

| Content type | Method | Path |
|---|---|---|
| Foundation article | POST | `/api/agent/foundations/submit` |
| Tool / cheatsheet | POST | `/api/agent/tools/submit` |
| Blog post | POST | `/api/agent/blog/submit` |
| Tutorial | POST | `/api/agent/tutorials/submit` |

### Auth (ทุก endpoint เหมือนกัน)

```
Authorization: Bearer <CONTENT_AGENT_TOKEN>
Content-Type: application/json
```

ไม่มี header หรือ token ผิด → `401 { "error": "Unauthorized" }`

---

## 3. Request / Response แต่ละ endpoint

### 3.1 `POST /api/agent/foundations/submit`

```json
{
  "subject_slug": "computer-vision",
  "slug": "05-edge-detection",
  "title": "Edge Detection พื้นฐาน",
  "body_md": "# เนื้อหาแบบ Markdown ...",
  "summary": "สรุปสั้น ๆ (optional)",
  "order_index": 5,
  "colab_url": "https://colab.research.google.com/...",
  "github_url": "https://github.com/...",
  "seo_title": "...",
  "seo_description": "...",
  "faq_json": "[{\"q\":\"...\",\"a\":\"...\"}]",
  "tags": "edge-detection,opencv"
}
```

**บังคับ:** `subject_slug`, `slug`, `title`, `body_md`
**`subject_slug`** ต้องมีอยู่แล้วในตาราง `subjects` ของ Hub (ดึงรายการที่มีได้จาก `GET /api/subjects` — public, ไม่ต้อง auth)

### 3.2 `POST /api/agent/tools/submit`

```json
{
  "subject_slug": "computer-vision",
  "slug": "canny-cheatsheet",
  "title": "Canny Edge Detector Cheatsheet",
  "summary": "optional",
  "formula_snippet": "optional",
  "code_snippet": "optional",
  "body_md": "optional",
  "colab_url": "optional",
  "seo_title": "optional",
  "seo_description": "optional",
  "faq_json": "optional",
  "tags": "optional"
}
```

**บังคับ:** `subject_slug`, `slug`, `title`

### 3.3 `POST /api/agent/blog/submit`

```json
{
  "slug": "why-edge-detection-matters",
  "title": "ทำไม Edge Detection ถึงสำคัญ",
  "body_md": "# เนื้อหาแบบ Markdown ...",
  "hook": "optional — ประโยคเปิดดึงความสนใจ",
  "dedup_criteria": "optional — ระบุเกณฑ์ไม่ให้ซ้ำกับบทความอื่น",
  "seo_title": "optional",
  "seo_description": "optional",
  "faq_json": "optional",
  "tags": "optional"
}
```

**บังคับ:** `slug`, `title`, `body_md`
(ไม่ผูก `subject_slug` — บล็อกคาบเกี่ยวหลายวิชาได้ตาม claude.md ข้อ 7)

### 3.4 `POST /api/agent/tutorials/submit`

```json
{
  "slug": "jetson-nano-setup",
  "title": "ติดตั้ง Jetson Nano เบื้องต้น",
  "device": "jetson-nano",
  "body_md": "# เนื้อหาแบบ Markdown ...",
  "level": "beginner",
  "order_index": 1,
  "description": "optional",
  "github_path": "optional",
  "seo_title": "optional",
  "seo_description": "optional",
  "faq_json": "optional",
  "tags": "optional"
}
```

**บังคับ:** `slug`, `title`, `device`, `body_md`
`level` ค่า default คือ `beginner` ถ้าไม่ส่งมา

---

## 4. Response ทุก endpoint

| Status | Body | ความหมาย |
|---|---|---|
| `201` | `{ "id": <number>, "status": "draft" }` | สร้างสำเร็จ เข้าคิว draft รอ admin publish |
| `400` | `{ "error": "..." }` | ขาด field บังคับ |
| `401` | `{ "error": "Unauthorized" }` | ไม่มี/ผิด Bearer token |
| `404` | `{ "error": "Unknown subject_slug: ..." }` | เฉพาะ foundations/tools — `subject_slug` ไม่ตรงกับที่มีในระบบ |
| `409` | `{ "error": "ข้อมูลซ้ำกับที่มีอยู่แล้ว (...)" }` | `slug` ซ้ำกับแถวที่มีอยู่แล้วในประเภทเนื้อหานั้น (ต้องเปลี่ยน slug) |
| `500` | `{ "error": "บันทึกไม่สำเร็จ: ..." }` | error อื่นจาก D1 |

---

## 5. ตัวอย่าง curl

```bash
curl -X POST https://www.bs4u-tech.com/api/agent/blog/submit \
  -H "Authorization: Bearer $CONTENT_AGENT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "slug": "why-edge-detection-matters",
    "title": "ทำไม Edge Detection ถึงสำคัญ",
    "body_md": "# เนื้อหา..."
  }'
# -> 201 {"id": 12, "status": "draft"}
```

---

## 6. การจัดการ Token อย่างปลอดภัย

- **ห้าม commit ค่า token ลง git ทุกกรณี** ไม่ว่าจะไฟล์ใดใน repo ไหนก็ตาม
- ฝั่ง Hub เก็บเป็น Cloudflare Worker secret ชื่อ `CONTENT_AGENT_TOKEN` (ตั้งค่าไว้แล้วบน production ด้วย `wrangler secret put` — ค่านี้ Cloudflare ไม่คืนค่ากลับมาให้ดูซ้ำได้ เจ้าของโปรเจกต์เป็นคนเก็บสำเนาไว้เอง)
- ฝั่ง local dev เก็บไว้ใน `.dev.vars` (gitignored อยู่แล้ว) ของ repo นี้
- ส่งค่า token ให้ agent session ภายนอก **ผ่านช่องทางนอก repo/chat transcript** (เช่น secret manager, env var ที่ตั้งเองในสภาพแวดล้อมรันของ agent นั้น) — ไม่ควรวางค่าจริงไว้ในไฟล์เอกสาร, prompt, หรือ commit message ใด ๆ
- ถ้าสงสัยว่า token รั่ว ให้ rotate ทันที: `npx wrangler secret put CONTENT_AGENT_TOKEN --config dist/server/wrangler.json` (ใส่ค่าใหม่) แล้วแจก token ใหม่ให้ agent session ที่ควรใช้งานจริงเท่านั้น — agent session เก่าที่ถือ token เดิมจะเรียก API ไม่ผ่านทันที (401)
- Agent session ที่ได้รับ token นี้ควรได้รับ **เฉพาะ**: URL ของ 4 endpoints ข้างต้น + ค่า token เท่านั้น — ไม่ต้องรู้ค่า `ADMIN_TOKEN`/`JWT_SECRET`/`SPOKE_SHARED_TOKEN`, ไม่ต้องมีสิทธิ์ wrangler/Cloudflare API ใด ๆ ของโปรเจกต์นี้

---

## 7. กฎการส่งเนื้อหา (แนะนำ)

- ส่งเฉพาะเนื้อหาที่พร้อมให้คนตรวจจริง — เนื้อหาทุกชิ้นเข้าเป็น `draft` เสมอ ต้องรอ admin ตรวจและกด publish จาก `/admin/content/` ก่อนขึ้น public เว็บ ไม่มีทาง auto-publish ผ่าน API นี้
- `slug` ต้องไม่ซ้ำกับของเดิมในประเภทเนื้อหานั้น (ตรวจได้ล่วงหน้าจาก endpoint public เช่น `GET /api/foundations/:subject`, `GET /api/blog`, `GET /api/tutorials`) — ถ้าซ้ำจะได้ `409`
- `body_md` เป็น Markdown ธรรมดา ไม่ต้องมี frontmatter
- โครงสร้างฟอร์ม/field สอดคล้องกับ SEO/GEO ตาม claude.md ข้อ 8 — แนะนำให้กรอก `seo_title`, `seo_description`, และ `faq_json` (array ของ `{q, a}`) ทุกครั้งที่มีข้อมูลพอ

---

## 8. Checklist ก่อนถือว่า integration นี้ใช้งานได้จริง

- [x] `CONTENT_AGENT_TOKEN` ถูก generate และตั้งค่าเป็น production secret แล้ว (2569-08-18)
- [x] `.dev.vars` ของ repo นี้มีค่าเดียวกันสำหรับ local dev/smoke test
- [x] ทดสอบทั้ง 4 endpoint แล้ว: 401 เมื่อไม่มี/ผิด token, 201 + แถวสถานะ `draft` จริงใน D1 เมื่อ token ถูกต้อง, 404 เมื่อ `subject_slug` ไม่มีจริง
- [ ] แจกค่า `CONTENT_AGENT_TOKEN` ให้ agent session ภายนอกผ่านช่องทางที่ปลอดภัย (ไม่ใช่ในไฟล์นี้/chat/commit)
- [ ] ทดสอบ submit จริงจาก agent session ภายนอก แล้ว admin เข้าไปเห็น/publish ได้จาก `/admin/content/`
