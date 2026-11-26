# context.md — BS4U Tech Ecosystem Content Context (v2)
ครอบคลุมทุก Subdomain: www. (Hub) + terra. / iris. / grow. / ftia. / synthlab. / lpr.-aicam.(อนาคต) (Spokes)
อัปเดตล่าสุด: กรกฎาคม 2569 — แทนที่ context.md ฉบับก่อนหน้า (ซึ่งมองแค่ www. เดี่ยวๆ)

---

## 1. โมเดล Ecosystem: Hub-and-Spoke

```
                         www. (HUB)
        "พื้นฐานวิชาการที่ใช้ซ้ำได้ทุกโปรเจกต์ — ไม่ผูกกับโปรเจกต์ใดโปรเจกต์หนึ่ง"
        พื้นฐาน (multi-subject) + เครื่องมือ (cheatsheet) + บล็อกประยุกต์ + Stories (สารบัญรวม)
                                │
   ┌────────┬────────┬─────────┼─────────┬───────────┬──────────────┐
 terra.    iris.    grow.     ftia.   synthlab.   lpr./aicam.
(SPOKE)   (SPOKE)  (SPOKE)   (SPOKE)   (SPOKE)     (SPOKE — อนาคต)
  "Build Log เฉพาะโปรเจกต์นี้เท่านั้น — ไม่สอนทฤษฎีซ้ำ อ้างอิงกลับ www. เสมอ"
```

**กฎเหล็ก 1 ข้อที่ทุกคนต้องจำ:**
> ถ้าเนื้อหาสามารถเอาไปใช้กับโปรเจกต์อื่นได้ด้วย → เขียนที่ **www.** เท่านั้น
> ถ้าเนื้อหาเจาะจงเฉพาะโปรเจกต์นี้ (เช่น "เราใช้ Object Detection ตรวจใบลำไยของ TERRA อย่างไร") → เขียนที่ **subdomain ของโปรเจกต์นั้น** และลิงก์กลับ www. สำหรับทฤษฎีพื้นฐาน

---

## 2. www. คือ Hub ที่มี "หลายวิชา" ไม่ใช่แค่ Computer Vision

**เปลี่ยนชื่อ:** "หลักสูตร" → **"พื้นฐาน" (Foundations)** — เพราะไม่ได้เปิดคอร์สมีใบรับรอง แค่เป็นฐานความรู้ให้ต่อยอด

**โครงสร้างขยายได้ (CMS-ready):** พื้นฐานแบ่งเป็น "วิชา" (Subject) ไม่ผูกกับ Computer Vision อย่างเดียว รองรับเพิ่มวิชาใหม่ได้ในอนาคตโดยไม่ต้องแก้โครงสร้าง

| วิชา (Subject) | สถานะ | ตัวอย่างบท |
|---|---|---|
| Computer Vision | ✅ มีอยู่แล้ว (8 บท) | Image Filters, Object Detection, Segmentation |
| Machine Learning | 🔜 วางแผนเพิ่ม | Supervised/Unsupervised, Model Evaluation |
| ทฤษฎีอื่นๆ (Edge Computing, IoT Protocol ฯลฯ) | 🔜 เปิดรับเพิ่มตามความจำเป็นของ Spoke ใหม่ | ตามแต่ละ Spoke ต้องการ |

**หลักการเลือกว่าวิชาไหนควรเพิ่มใน www.:** ถ้ามี Spoke ตั้งแต่ 2 โปรเจกต์ขึ้นไปต้องใช้ความรู้เรื่องเดียวกัน (เช่น TERRA และ FTIA ต่างก็ต้องใช้ความรู้ Edge Computing) → ยกขึ้นมาเป็นวิชาใหม่ใน www. ทันที ไม่ปล่อยให้แต่ละ Spoke เขียนซ้ำกันเอง

---

## 3. หน้าที่แต่ละส่วนใน www. (Hub)

| ส่วน | บ้านหลักของอะไร | ขอบเขต |
|---|---|---|
| **พื้นฐาน** (`/foundations/{subject}/`) | คำอธิบายทฤษฎีแบบเต็ม แยกตามวิชา | ไม่ผูกโปรเจกต์ใดโปรเจกต์หนึ่ง |
| **เครื่องมือ** (`/tools/{subject}/`) | Cheatsheet สั้น อ้างอิงเร็ว แยกตามวิชา | ≤300 คำ ไม่อธิบายยาว |
| **บล็อก** (`/blog/`) | มุมมองประยุกต์ใช้ทั่วไป ไม่เจาะจงโปรเจกต์ | ต้องผ่านเกณฑ์กันซ้ำ (ข้อ 5) |
| **Stories** (`/stories/`) | **สารบัญรวมของทุก Spoke** — ดึง highlight จาก build log ของ TERRA/IRIS/GROW/FTIA/SynthLab/LPR มารวมที่เดียว | ต้องมีผลลัพธ์วัดได้ + ลิงก์กลับไปอ่าน build log เต็มที่ subdomain ต้นทาง |

---

## 4. หน้าที่ของแต่ละ Spoke (terra./iris./grow./ftia./synthlab./lpr.-aicam.)

แต่ละ Spoke มีแค่ **1 ส่วนเนื้อหาหลัก**: **Build Log** — บันทึกขั้นตอนพัฒนาของโปรเจกต์นั้นเท่านั้น

**กฎการตั้งชื่อ (บังคับทุก Spoke ไม่มีข้อยกเว้น):**
> Title/Meta ต้องระบุ **"[ชื่อโปรเจกต์] Build Log"** เสมอ ห้ามใช้คำว่า "บล็อก" หรือ "Blog" ลอยๆ เพราะจะสับสนกับ /blog ของ www. ที่ความหมายต่างกันโดยสิ้นเชิง

ตัวอย่างที่ถูกต้อง (มีอยู่แล้ว): "TERRA Build Log — ESP32+Rust, Raspberry Pi, Cloudflare IoT Tutorials"

**กฎการอ้างอิงทฤษฎี:** เมื่อ Build Log พูดถึงเทคนิค CV/ML ที่มีอยู่แล้วใน www./foundations ให้ **ลิงก์กลับไปเท่านั้น** ห้ามอธิบายซ้ำ — ยกเว้นการประยุกต์ใช้เฉพาะทางที่ www. ไม่มี

**เมื่อ Build Log มีผลลัพธ์ที่น่าสนใจ (มีตัวเลข/เห็นผลชัด):** ให้ส่ง (submit) เข้า `/stories` ของ www. ด้วย เพื่อรวมเป็นสารบัญกลาง (ดูรายละเอียดทางเทคนิคใน CLAUDE.md)

---

## 5. เกณฑ์ "บล็อก www. ต้องมีอย่างน้อย 1 ข้อ" (ป้องกัน thin content) — เดิม ใช้ต่อ

- [ ] เชื่อมสถานการณ์จริง/ผลิตภัณฑ์ที่คนรู้จัก
- [ ] ผลทดลองจริงของทีม PWD ที่ยังไม่เคยเผยแพร่
- [ ] ความเห็น/มุมมองของทีม ไม่ใช่ข้อเท็จจริงกลางๆ
- [ ] ข้อผิดพลาดที่พบบ่อย + วิธีแก้ ที่ไม่มีใน /foundations
- [ ] เปรียบเทียบทางเลือกเชิงเทคนิค

---

## 6. รายการหัวข้อที่ "จองบ้าน" แล้ว — เช็คก่อนเขียนใหม่ทุกครั้ง

### www. — พื้นฐาน (วิชา Computer Vision, 8 บท)
รู้จัก CV | พื้นฐานภาพดิจิทัล | Image Filters | การตรวจจับวัตถุ | Deep Learning สำหรับภาพ | Pose Estimation & AR | Image Segmentation | โปรเจกต์จบ

### www. — เครื่องมือ
Image Filter cheatsheet (วิชา CV)

### www. — บล็อก (8 บทความ)
Colab พื้นฐาน | Instagram Filters | Face ID | Self-driving Cars | อาหารไทย | Snapchat Filters | ตัดพื้นหลัง AI | Deploy Web App

### www. — Stories
Edge Lab: ตรวจจับวัตถุ Raspberry Pi 5

### terra. — Build Log
EP01-04 (ESP32+Rust toolchain, DHT11, WiFi, HTTP server) + Project Log (Cloudflare dashboard, soil calibration, RPi5+MQTT, Node-RED)

### iris., ftia., synthlab., grow. — Build Log
ยังไม่มีบทความจริง (โครงร่าง/scaffold เท่านั้น ณ ก.ค. 2569)

---

## 7. คำที่ใช้ซ้ำได้ (ความสม่ำเสมอทั้ง Ecosystem)

- "Pi 5" ใช้ได้หลังกล่าวชื่อเต็มครั้งแรก | "Radxa DRAGON Q6A" เขียนเต็มเสมอ | "Google Colab" สะกดเต็มครั้งแรก
- ชื่อ Spoke ให้เขียนตามแบรนด์: TERRA, IRIS, GROW, FTIA, SynthLab (ตัว S,L ใหญ่)
