# content-plan-multi-subject-expansion.md — แผนขยายเนื้อหา www.bs4u-tech.com (ML / Data Science / IoT & Automation)

ใช้คู่กับ `context.md` (v2), `prompt.md` (v2), `content-visual-blueprint.md`, `claude.md` — เอกสารนี้เป็น **"แผนแม่รอบขยายวิชา"** ก่อนเริ่มเขียนเนื้อหาจริง ตอบโจทย์ที่ยังไม่มีในเอกสารเดิม: จะเพิ่ม **Machine Learning, Data Science/Data Analysis, IoT & Automation** เข้า Hub อย่างไร พร้อมจัดลำดับความสำคัญของ Foundation/Tutorial/Tools/Blog ทั้งหมด และผูกกับช่องทางรายได้ให้ชัดเจน

---

## 0. หลักการที่ยึดตลอดแผนนี้

- **Give First:** แจกความรู้เต็ม ไม่ตัดครึ่งไปขายคอร์ส — สอดคล้อง positioning "The Architect of Intelligent Learning & Edge Solutions"
- ทุกหัวข้อต้องระบุ **"คุณค่าที่ผู้อ่านได้รับ"** ชัดเจน ตาม pattern ที่ `content-visual-blueprint.md` ใช้กับวิชา Computer Vision
- Monetization ไม่ได้มาจากการปิดเนื้อหา (paywall) แต่มาจาก 5 ช่องทางคู่ขนาน (ดูข้อ 6) — เนื้อหาฟรีคือตัวสร้าง trust และ lead ไม่ใช่ตัวขายเอง
- ยึดกฎเหล็กจาก `context.md`: เนื้อหาที่ใช้ซ้ำได้ ≥2 Spoke → ต้องอยู่ที่ **Hub (www.)** เท่านั้น ไม่ปล่อยให้แต่ละ Spoke เขียนทฤษฎีซ้ำกัน

---

## 1. Gap ปัจจุบัน (อ้างอิง context.md ข้อ 2)

| วิชา | สถานะเดิม | การเปลี่ยนแปลงในแผนนี้ |
|---|---|---|
| Computer Vision | ✅ Active (8 บท) | ไม่แตะ — ใช้เป็นจุดอ้างอิง/ต้นแบบ pattern |
| Machine Learning | 🔜 วางแผนไว้ลอยๆ ไม่มีหัวข้อ | **กำหนดหัวข้อจริง — priority สูงสุด** |
| Data Science / Data Analysis | ไม่เคยอยู่ในแผน | **เพิ่มใหม่ — priority สาม** |
| IoT & Automation Fundamentals | ไม่เคยอยู่ในแผน (มีแต่ Build Log เฉพาะ TERRA) | **เพิ่มใหม่ — priority สอง** |
| Smart Farming | ไม่ใช่วิชา | คงเป็น **การประยุกต์ใช้** ที่โผล่ในบล็อก/Stories เชื่อมกับ GROW spoke ไม่ตั้งเป็นวิชาแยก (เฉพาะเจาะจงเกินไปสำหรับ Hub) |

---

## 2. วิชาใหม่ใน `/foundations/` — จัดลำดับความสำคัญ

### วิชา 1: Machine Learning — priority สูงสุด

เหตุผลที่ต้องมาก่อน: บท CV ที่ 5 (Deep Learning สำหรับภาพ) อ้างอิง ML พื้นฐานอยู่แล้วแต่ยังไม่มีที่ให้ลิงก์กลับ, ต่อยอด Data Science ต้องพึ่ง ML เป็นฐาน, และ TERRA/GROW/FTIA/SynthLab ล้วนต้องใช้

| # | หัวข้อ | คุณค่าที่ผู้อ่านได้รับ |
|---|---|---|
| 1 | รู้จัก Machine Learning | แผนที่ความคิด แยกให้ออกว่า ML ต่างจาก "โปรแกรมปกติ" อย่างไร |
| 2 | ประเภทของ ML: Supervised / Unsupervised / Reinforcement | เลือกวิธีให้ถูกกับปัญหาตั้งแต่ต้น ไม่เสียเวลาลองผิดลองถูก |
| 3 | เตรียมข้อมูลสำหรับ ML (Data Preprocessing) | ทักษะที่กินเวลาจริง ~80% ของงาน ML แต่ตำราส่วนใหญ่ข้ามไป |
| 4 | Regression พื้นฐาน | ทำนายค่าต่อเนื่อง เช่น พยากรณ์ความชื้นดินจาก sensor — เชื่อม TERRA/GROW ตรงๆ |
| 5 | Classification พื้นฐาน | จำแนกหมวดหมู่ เช่น ใบไม้ปกติ/เป็นโรค — เชื่อม GROW/IRIS |
| 6 | Model Evaluation (Accuracy, Precision, Recall, Overfitting) | รู้ว่าโมเดล "ดีจริง" หรือ "หลอกตัวเอง" — หัวข้อที่ตำราออนไลน์ทั่วไปสอนน้อย จุดต่างที่ทำให้คนกลับมาอ่านซ้ำ |
| 7 | Transfer Learning & Pretrained Models | ประหยัดเวลา/ทรัพยากรมหาศาล ไม่ต้องเทรนจากศูนย์ — ต่อยอดบล็อก "อาหารไทย" เดิม |
| 8 | จาก Notebook สู่ Edge Device (Deploy ML บน Pi 5/ESP32) | ปิด gap สำคัญที่สุด — คอร์สออนไลน์ส่วนใหญ่จบที่ Colab ไม่เคยพาไปถึงอุปกรณ์จริง จุดขายเฉพาะของ PWD |

### วิชา 2: IoT & Automation Fundamentals — priority สอง

เหตุผล: เป็นแหล่งข้อมูล (sensor data) ที่ Data Science ต้องใช้วิเคราะห์ต่อ — TERRA repo มีความรู้ลึกอยู่แล้วแต่ผูกเฉพาะโปรเจกต์ ทฤษฎีทั่วไปยังไม่มีที่ Hub (ผิดกฎเหล็กข้อ 1 ของ context.md เพราะ TERRA/GROW/FTIA ใช้ความรู้นี้ร่วมกัน)

| # | หัวข้อ | คุณค่าที่ผู้อ่านได้รับ |
|---|---|---|
| 1 | รู้จัก IoT: จาก Sensor สู่ Cloud | เห็นภาพรวม pipeline ทั้งระบบก่อนลงมือ |
| 2 | โปรโตคอลสื่อสาร IoT (MQTT / HTTP / WiFi) เทียบกันเมื่อไหร่ใช้อะไร | ตัดสินใจเลือก protocol ถูกตั้งแต่ต้น ไม่ต้อง refactor ทีหลัง |
| 3 | Sensor พื้นฐานที่ใช้บ่อย + วิธี Calibrate ให้แม่นยำ | ลด error จาก sensor ที่มือใหม่มักพลาด |
| 4 | Microcontroller vs Microcomputer (ESP32 / Pi 5 / Radxa DRAGON Q6A) เลือกใช้เมื่อไหร่ | ป้องกันซื้อของผิดสเปก/เกินความจำเป็น (soft-sell แนบเนียนกับสินค้าจริง) |
| 5 | หลักการ Automation & Control Loop พื้นฐาน | ปูพื้นก่อนเข้าเรื่อง PID/relay control ที่ใช้ใน Smart Farming จริง |
| 6 | Edge Computing คืออะไร ทำไมต้องประมวลผลที่ปลายทาง | อธิบาย "ทำไม PWD เน้น Edge AI" เชื่อมกลับ brand positioning โดยตรง |
| 7 | ความปลอดภัยพื้นฐานของอุปกรณ์ IoT | หัวข้อที่ถูกมองข้ามบ่อยที่สุด แต่สำคัญมากสำหรับลูกค้ากลุ่ม Industrial/SME |

### วิชา 3: Data Science & Data Analysis — priority สาม

เหตุผล: ใช้ทั้ง ML และ IoT เป็นวัตถุดิบ จึงควรมาหลัง — แต่มีข้อดีคือ Ken มีตัวอย่างจากธุรกิจจริง (บัญชี/ยอดขาย) ใช้ได้ทันทีโดยไม่ต้องรอ Spoke อื่นมีข้อมูล

| # | หัวข้อ | คุณค่าที่ผู้อ่านได้รับ |
|---|---|---|
| 1 | รู้จัก Data Science: ต่างจาก ML และ Data Analysis อย่างไร | เคลียร์ความสับสน 3 คำที่คนมักปนกัน |
| 2 | Data Cleaning เบื้องต้นด้วย Python/Pandas | ใช้ได้จริงกับข้อมูลธุรกิจทันที ไม่ต้องรอมี sensor |
| 3 | Data Visualization: หลักการเลือกกราฟให้ตรงคำถาม | สื่อสารข้อมูลให้คนที่ไม่ใช่สายเทคเข้าใจ — ตรงกับงานรายงานของ SME |
| 4 | วิเคราะห์ข้อมูล Time-series เบื้องต้น | ใช้ตรงกับข้อมูล sensor ต่อเนื่องจาก TERRA/GROW — จุดตัดสำคัญของ 3 วิชานี้ |
| 5 | Dashboard พื้นฐาน: จากข้อมูลดิบสู่ภาพที่ตัดสินใจได้ | ทางลัดสู่การใช้ Dashboard SaaS ของ PWD เอง — โยงเข้า monetization โดยตรง |
| 6 | สถิติที่ต้องรู้ก่อนสรุปผล (เช่น sample เล็กเกินไปสรุปไม่ได้) | ป้องกันการตัดสินใจธุรกิจผิดพลาดจากข้อมูลไม่พอ |

---

## 3. `/tutorials/` — คู่มือฮาร์ดแวร์ (ทำตามได้ทันที ต่างจาก Foundation ที่เป็นทฤษฎี)

| # | หัวข้อ | คุณค่าที่ผู้อ่านได้รับ |
|---|---|---|
| 1 | เริ่มต้น Raspberry Pi 5 (ติดตั้ง OS, SSH, เตรียมเครื่องพร้อมใช้ Edge AI) | ตัด friction ด่านแรกที่มือใหม่ติดขัดบ่อยสุด |
| 2 | เริ่มต้น Radxa DRAGON Q6A (เทียบ Pi 5 ให้เห็นจุดต่าง) | ช่วยตัดสินใจเลือกบอร์ดให้ตรงงบ/งาน |
| 3 | ESP32 + Rust toolchain เริ่มต้น (ระดับทั่วไป ไม่ผูก TERRA) | ปูพื้น embedded Rust ภาษาไทยที่หายาก — จุดต่างชัดจากคู่แข่ง |
| 4 | ติดตั้งกล้อง Computer Vision บน Edge Device | เชื่อมวิชา CV เข้ากับฮาร์ดแวร์จริงที่ขายในร้าน |
| 5 | เชื่อม Sensor เข้า Cloud ด้วย MQTT แบบ step-by-step | ปิด loop ตั้งแต่ sensor ถึง dashboard ในบทเดียว (อ้างอิงทฤษฎีจาก IoT Fundamentals บทที่ 2) |
| 6 | Deploy Dashboard ตัวอย่างด้วย Node-RED | ทางลัดให้ทดลอง Dashboard SaaS ก่อนตัดสินใจสมัครสมาชิกจริง |

---

## 4. `/tools/` — Cheatsheet ใหม่ตามวิชาที่เพิ่ม (≤300 คำ ตาม pattern เดิม)

- **ML:** Model Evaluation metrics cheatsheet, Scikit-learn quick reference
- **IoT:** Sensor pinout/wiring quick reference, MQTT topic naming convention
- **Data Science:** Pandas cheatsheet, Matplotlib/Plotly quick reference

---

## 5. `/blog/` — หัวข้อใหม่ที่ผูก Monetization โดยตรง

ทุกบทความต้องเข้าเกณฑ์กันซ้ำอย่างน้อย 1 ข้อจาก context.md ข้อ 5

| หัวข้อ | เกณฑ์ที่เข้าข่าย | ช่องทาง Monetization ที่เชื่อม |
|---|---|---|
| เซนเซอร์ 5 ตัวราคาไม่ถึงร้อย เริ่มทำ Smart Farming ได้จริง | ผลทดลองจริงของทีม PWD | Lead gen ขายชิ้นส่วนอิเล็กทรอนิกส์ |
| ทำไม Dashboard สวยแต่ตัดสินใจผิด (Data Viz pitfalls) | ความเห็น/มุมมองทีม | โยงเข้า Dashboard SaaS |
| Edge AI vs Cloud AI ต่างกันตรงไหน SME ควรเลือกแบบไหน | เปรียบเทียบทางเลือกเชิงเทคนิค | Lead gen งานโปรเจกต์/ที่ปรึกษา |
| พิมพ์ 3D ชิ้นส่วน Enclosure เองประหยัดกว่าซื้อสำเร็จแค่ไหน (คำนวณจริง) | ผลทดลองจริงของทีม PWD | ขายบริการ 3D Print/CNC/Laser Engraving |
| ข้อผิดพลาดที่พบบ่อยตอน Calibrate Soil Sensor | ข้อผิดพลาดที่พบบ่อย + วิธีแก้ | Lead gen ที่ปรึกษา/สินค้า |
| เปิดรับข้อเสนอ: ร่วมพัฒนาโปรเจกต์ Edge AI กับ PWD | ความเห็น/มุมมองทีม | Partnership / สปอนเซอร์โดยตรง |

---

## 6. Monetization Mapping — เนื้อหาแต่ละประเภทผูกรายได้ช่องทางไหน

| ประเภทเนื้อหา | กลไก | ช่องทางรายได้ |
|---|---|---|
| Foundation (ฟรีเต็ม, SEO/GEO hook) | สร้างความน่าเชื่อถือ (trust) | AdSense + lead gen ทางอ้อม |
| Tutorial | ผลักดันให้คนใช้ฮาร์ดแวร์ที่ PWD ขาย | ขายชิ้นส่วนอิเล็กทรอนิกส์ |
| Tools/Cheatsheet | SEO traffic ระยะยาว (evergreen, คนกลับมาซ้ำ) | AdSense + brand recall |
| Blog | เชื่อม Foundation กับสถานการณ์จริง | Lead gen สินค้า/บริการ 3D-CNC-Laser + สปอนเซอร์ |
| Stories (จาก Spoke) | พิสูจน์ผลงานจริง (social proof) | ปิดดีลโปรเจกต์ B2B/B2G + ดึงคนเก่งมาสมัคร |
| Dashboard SaaS demo (ผูก Tutorial ข้อ 6) | Freemium hook | Subscription |

---

## 7. ดึงคนเก่งมาร่วมงาน (Talent Attraction) ผ่านเนื้อหา

- `/stories` ทำหน้าที่เป็น portfolio สาธารณะ — คนเก่งเห็นผลงานจริงก่อนติดต่อ ไม่ต้องรอ pitch
- บล็อก "เปิดรับข้อเสนอ" (แถวสุดท้ายในข้อ 5) เป็นช่องประกาศหา partner/นักพัฒนาแบบไม่เป็นทางการ
- เนื้อหา Tutorial/Foundation ที่ลึกและฟรี ทำหน้าที่เป็น "ใบสมัครกลับด้าน" — คนที่อ่านจนจบและกลับมาถามคำถามลึกๆ คือ lead คุณภาพสูงทั้งฝั่งลูกค้าและฝั่งคนอยากร่วมงาน

---

## 8. Priority Roadmap

| Phase | ช่วงเวลา | งาน |
|---|---|---|
| 1 | เดือน 1-2 | Foundation ML บท 1-4 + IoT Fundamentals บท 1-3 + Tutorial ข้อ 1-3 (ปูพื้นฐานที่สุด) |
| 2 | เดือน 3-4 | Foundation ML บท 5-8 + IoT Fundamentals บท 4-7 + Tools cheatsheet ทั้งหมด |
| 3 | เดือน 5-6 | Data Science ทั้ง 6 บท + Tutorial ข้อ 4-6 + Blog หัวข้อใหม่ทั้งหมด (บล็อกอ้างอิง Foundation ที่ต้องเสร็จก่อน) |
| 4 | ต่อเนื่องคู่ขนาน | Stories submission จาก Spoke ตาม `phase-f-spoke-integration.md` — ทำได้ตลอดเวลาไม่ต้องรอ Phase 1-3 |

---

## 9. เช็คก่อนเริ่มเขียนจริงแต่ละหัวข้อ (ใช้คู่กับ prompt.md เดิม)

- [ ] เพิ่ม subject ใหม่ (`machine-learning`, `iot-automation`, `data-science`) ลง D1 table `subjects` ก่อน (status `coming_soon` ระหว่างเขียนยังไม่ครบ)
- [ ] เช็ค context.md ข้อ 6 (จองบ้าน) ก่อนเขียนซ้ำ — เพิ่มเอกสารนี้เข้าข้อ 6 ทันทีที่เริ่มเขียนจริง เพื่อกันชนกับ session อื่น
- [ ] ทุกบทความใหม่ต้องระบุ "คุณค่าที่ผู้อ่านได้รับ" ตาม pattern ที่ `content-visual-blueprint.md` ใช้กับ CV
- [ ] บทความที่มี soft-sell (Tutorial/Blog ที่โยงสินค้า) ต้อง disclose อย่างจริงใจ ตรง brand personality "Practical Intelligence" ไม่ hard-sell แข็งๆ
