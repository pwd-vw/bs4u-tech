// หมวดหมู่ของแล็บ — กำหนดในโค้ดตาม slug (ไม่ต้องแก้ฐานข้อมูล) เพิ่มแล็บใหม่: ใส่ slug ลงหมวดที่ตรง
// แล็บที่ไม่อยู่ในรายการจะไปหมวด "อื่น ๆ" หมวดที่ยังไม่มีแล็บจะไม่แสดง (เช่น Project)
import type { IconName } from './icons';

export interface LabGroup { id: string; title: string; sub: string; icon: IconName; slugs: string[] }

export const LAB_GROUPS: LabGroup[] = [
  { id: 'mcu-esp32', title: 'MCU · ESP32', sub: 'Wi-Fi, Bluetooth และ AIoT', icon: 'zap', slugs: ['esp32', 'esp32-s3-cam', 'esp32-classic'] },
  { id: 'raspberry-pi', title: 'Raspberry Pi', sub: 'เริ่มจากไมโครคอนโทรลเลอร์ Pico', icon: 'cpu', slugs: ['raspberry-pi-pico-2', 'raspberry-pi-pico-2-w'] },
  { id: 'stm32', title: 'STM32', sub: 'บอร์ด Nucleo', icon: 'cpu', slugs: ['nucleo-f030r8', 'nucleo-f103rb'] },
  { id: 'sbc', title: 'SBC & Edge AI', sub: 'คอมพิวเตอร์บอร์ดเดียว', icon: 'sparkles', slugs: ['raspberry-pi-5', 'radxa-dragon-q6a'] },
  { id: 'communication', title: 'Communication', sub: 'บอร์ดคุยกับคอมพิวเตอร์', icon: 'message', slugs: ['mqtt-mosquitto'] },
  { id: 'computer-vision', title: 'Computer Vision', sub: 'เล่นฟรีทั้งแล็บ', icon: 'image', slugs: ['computer-vision'] },
  { id: 'project', title: 'Project', sub: 'โปรเจกต์จริงที่ประกอบหลายบอร์ด', icon: 'wrench', slugs: [] },
];
const OTHER: LabGroup = { id: 'other', title: 'อื่น ๆ', sub: '', icon: 'flask', slugs: [] };

/** แยกแล็บเป็นหมวด คงลำดับเดิมของแล็บในแต่ละหมวด ซ่อนหมวดที่ว่าง */
export function groupLabs<T extends { slug: string }>(courses: T[]): { group: LabGroup; items: T[] }[] {
  const used = new Set<string>();
  const out = LAB_GROUPS.map((group) => {
    const items = courses.filter((c) => group.slugs.includes(c.slug));
    items.forEach((c) => used.add(c.slug));
    return { group, items };
  });
  const rest = courses.filter((c) => !used.has(c.slug));
  if (rest.length) out.push({ group: OTHER, items: rest });
  return out.filter((g) => g.items.length > 0);
}
