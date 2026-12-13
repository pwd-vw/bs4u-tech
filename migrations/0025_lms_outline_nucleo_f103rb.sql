-- LMS — โครงร่างแล็บ STM32 Nucleo-F103RB (สถานะ coming_soon · ภารกิจเป็น draft) ตามที่เจ้าของสั่ง 13 ธ.ค. 2569
-- ต่างจากแล็บ nucleo-f030r8: Cortex-M3 72 MHz, DMA/timer input capture, FreeRTOS และ CAN bus
-- เหรียญ/XP ตามสูตรเดียวกับแล็บอื่น (17/34/68/136 + 45 = 300, XP 420)
-- สร้างจาก scratchpad gen_0025.py · apply: npx wrangler d1 execute bs4u-tech-cms --remote --file migrations/0025_lms_outline_nucleo_f103rb.sql

INSERT INTO lms_courses (slug, title, board, summary, products_json, completion_coins, completion_xp, sort_order, status, kind, experiment_coin_rate) VALUES
  ('nucleo-f103rb', 'STM32 Nucleo-F103RB — Cortex-M3, FreeRTOS และ CAN bus', 'STM32 NUCLEO-F103RB', 'ต่อยอด STM32 ด้วย Cortex-M3 72 MHz — ตั้งค่านาฬิกาและ DMA วัดสัญญาณด้วย timer input capture แบ่งงานด้วย FreeRTOS และสื่อสารแบบอุตสาหกรรมผ่าน CAN bus พร้อมดีบักด้วย ST-LINK ในตัว', '[{"sku": "MCU-NUC-STM-F103RB", "name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', 45, 200, 6, 'coming_soon', 'product', 0.2);
INSERT INTO lms_levels (course_id, order_index, title, summary, is_free) VALUES
  ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), 1, 'ด่าน 1 — เริ่มต้น STM32F103', 'รู้จัก Cortex-M3 และบอร์ด Nucleo-64 ตั้งนาฬิกา 72 MHz ไฟกะพริบด้วย HAL ปุ่มแบบ interrupt และดีบักด้วย ST-LINK', 1),
  ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), 2, 'ด่าน 2 — Timer, ADC และ DMA', 'PWM, วัดระยะด้วย input capture, ADC หลายช่องผ่าน DMA และ UART แบบ DMA', 0),
  ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), 3, 'ด่าน 3 — FreeRTOS', 'แบ่งงานเป็น task สื่อสารด้วย queue และ semaphore จัดลำดับความสำคัญ และหาปัญหาแบบ real-time', 0),
  ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), 4, 'ด่าน 4 — โปรเจกต์จริง: โหนด CAN bus อุตสาหกรรม', 'CAN bus แบบ loopback และสองโหนด เซนเซอร์ I2C ใน RTOS watchdog และรวมเป็นโหนดเครือข่ายอุตสาหกรรม', 0);
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 1), 1, 'meet-nucleo-f103', 'รู้จัก STM32F103 และบอร์ด Nucleo-F103RB', 'Cortex-M3 72 MHz, Flash 128 KB, RAM 20 KB และสิ่งที่เหนือกว่า F030', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- สเปก STM32F103RBT6 (CAN, USB FS, DMA 7 ช่อง, timer ขั้นสูง)
- ST-LINK/V2-1, Virtual COM, ขาแบบ Arduino / Morpho
- LED ผู้ใช้ LD2 และปุ่ม B1', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 10, 3, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 1), 2, 'cubeide-setup', 'ติดตั้ง STM32CubeIDE และสร้างโปรเจกต์แรก', 'เลือกบอร์ด ตั้งค่าขาด้วยไฟล์ .ioc และ generate โค้ด', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- STM32CubeIDE / CubeMX
- โครงสร้างโปรเจกต์ HAL และส่วน USER CODE
- อัปโหลดผ่าน ST-LINK', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 3, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 1), 3, 'clock-tree', 'นาฬิการะบบและ PLL 72 MHz', 'เข้าใจ clock tree แล้วตั้งความเร็วสูงสุดของชิป', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- HSI / HSE / PLL
- นาฬิกาจาก ST-LINK (MCO)
- ผลต่อ timer และ UART baud rate', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 3, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 1), 4, 'exti-button', 'ปุ่มแบบ Interrupt (EXTI)', 'ตอบสนองปุ่ม B1 ทันทีด้วย interrupt และกันสัญญาณเด้ง', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- EXTI และ NVIC priority
- HAL_GPIO_EXTI_Callback
- ทำงานใน interrupt ให้สั้นที่สุด', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 3, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 1), 5, 'level-1-boss', 'ภารกิจบอส: ไฟวิ่งปรับความเร็ว + printf + ดีบักเกอร์', 'ปุ่มเปลี่ยนจังหวะไฟ ส่งสถานะผ่าน Virtual COM และไล่โค้ดด้วย breakpoint', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- USART2 → ST-LINK Virtual COM
- breakpoint, step, live expressions', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 30, 5, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 2), 1, 'timer-pwm', 'Timer และ PWM', 'สร้างสัญญาณ PWM ฮาร์ดแวร์เพื่อหรี่ไฟและคุมเซอร์โว', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- Prescaler / Period / Pulse
- PWM 50 Hz สำหรับเซอร์โว', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 5, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 2), 2, 'input-capture', 'Input Capture: วัดระยะด้วย Ultrasonic', 'จับเวลาความกว้างพัลส์ Echo ด้วย timer แม่นระดับไมโครวินาที', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- input capture ขอบขึ้น/ลง
- แปลงเวลาเป็นระยะทาง', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 6, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 2), 3, 'adc-dma', 'ADC หลายช่องผ่าน DMA', 'อ่านแอนะล็อกต่อเนื่องหลายช่องโดย CPU ไม่ต้องรอ', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- ADC scan mode
- DMA circular และ callback ครึ่ง/เต็มบัฟเฟอร์', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 6, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 2), 4, 'uart-dma', 'UART แบบ DMA และ Idle line', 'รับข้อความความยาวไม่แน่นอนโดยไม่เสียข้อมูล', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- HAL_UARTEx_ReceiveToIdle_DMA
- บัฟเฟอร์วงแหวน', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 6, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 2), 5, 'level-2-boss', 'ภารกิจบอส: เรดาร์อัลตราโซนิก', 'หมุนเซอร์โวกวาดมุม วัดระยะแต่ละมุม แล้วส่งข้อมูลให้คอมพิวเตอร์วาดแผนที่', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- รวม PWM + input capture + UART DMA', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 30, 11, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 3), 1, 'rtos-intro', 'รู้จัก RTOS และสร้าง task แรก', 'เปิด FreeRTOS (CMSIS-RTOS v2) ใน CubeMX แล้วรันหลาย task พร้อมกัน', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- task, scheduler, tick
- osDelay กับ HAL_Delay ต่างกันอย่างไร', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 11, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 3), 2, 'queue-semaphore', 'Queue และ Semaphore', 'ส่งข้อมูลระหว่าง task และปลุก task จาก interrupt อย่างปลอดภัย', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- osMessageQueue
- binary semaphore จาก ISR', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 11, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 3), 3, 'mutex-priority', 'Mutex และลำดับความสำคัญ', 'แบ่งใช้ทรัพยากรร่วม (เช่น UART) และป้องกัน priority inversion', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- mutex vs semaphore
- priority inheritance', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 11, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 3), 4, 'rtos-debug', 'ตรวจหน่วยความจำและปัญหาของ RTOS', 'stack overflow, heap และการวัดเวลาที่แต่ละ task ใช้', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- uxTaskGetStackHighWaterMark
- configCHECK_FOR_STACK_OVERFLOW', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 12, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 3), 5, 'level-3-boss', 'ภารกิจบอส: เครื่องบันทึกข้อมูลแบบหลาย task', 'task อ่านเซนเซอร์ task ประมวลผล task สื่อสาร คุยกันผ่าน queue', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- รวมทุกภารกิจในด่าน
- ออกแบบ priority ให้ถูก', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 30, 23, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 4), 1, 'can-loopback', 'CAN bus เบื้องต้น (โหมด Loopback)', 'ทดลองส่ง-รับเฟรม CAN ภายในชิปโดยยังไม่ต้องมีวงจรเพิ่ม', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- เฟรม CAN, ID, DLC
- bit timing และ filter', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 27, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 4), 2, 'can-network', 'เครือข่าย CAN สองโหนด', 'ต่อโมดูล CAN transceiver แล้วให้บอร์ดสองตัวคุยกัน', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- CAN_H / CAN_L และตัวต้านทานปลายสาย 120 Ω
- ตรวจ error และ bus-off', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 27, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 4), 3, 'i2c-rtos', 'เซนเซอร์ I2C ใน FreeRTOS + Watchdog', 'อ่าน BMP280 ใน task แยก และให้ watchdog เฝ้าทุก task', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- I2C แบบ interrupt/DMA
- IWDG ร่วมกับ RTOS', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 20, 27, NULL, 'draft');
INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status) VALUES ((SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb'), (SELECT id FROM lms_levels WHERE course_id = (SELECT id FROM lms_courses WHERE slug = 'nucleo-f103rb') AND order_index = 4), 4, 'can-node-boss', 'ภารกิจบอส: โหนดเซนเซอร์ CAN bus', 'วัดค่า ส่งผ่าน CAN ตามรอบ รับคำสั่งตั้งค่า และฟื้นตัวเองเมื่อผิดพลาด', '> 🛠️ ภารกิจนี้อยู่ระหว่างจัดทำเนื้อหา

## สิ่งที่จะได้เรียน

- รวมทุกด่าน
- ออกแบบตาราง CAN ID ของระบบ', '[{"name": "NUCLEO-F103RB (STM32F103RBT6)", "slug": "nucleo-f103rb-stm32-nucleo-64-board"}]', '{"type": "read", "question": "อ่านบทนี้จบแล้ว"}', 40, 55, NULL, 'draft');

