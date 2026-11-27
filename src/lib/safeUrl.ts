const MAX_URL_LENGTH = 2048;

/**
 * คืน URL ในรูปแบบมาตรฐานถ้าเป็นลิงก์ https ที่ใส่ใน href ได้อย่างปลอดภัย ไม่เช่นนั้นคืน null
 * ใช้กับลิงก์ที่มาจากภายนอก เช่น source_url ของ story — กัน javascript:, data:, ลิงก์แบบ relative และ user:pass@host
 */
export function safeHttpsUrl(value: unknown): string | null {
  if (typeof value !== 'string' || value.length > MAX_URL_LENGTH || !/^https:\/\//i.test(value.trim())) return null;
  try {
    const url = new URL(value.trim());
    if (url.protocol !== 'https:' || !url.hostname || url.username || url.password) return null;
    return url.href;
  } catch {
    return null;
  }
}

/**
 * ลิงก์/รูปใน Markdown: ยอมเฉพาะ http(s), mailto (เฉพาะลิงก์), และ path แบบ relative
 * ตรวจจากข้อความดิบ — relative ต้องไม่มี ":" หรือ "&" ในส่วนแรก เพื่อกัน scheme ที่ซ่อนใน HTML entity เช่น javascript&#58;
 */
export function isSafeMarkdownUrl(href: string, kind: 'link' | 'image'): boolean {
  if (/^https?:\/\//i.test(href)) return true;
  if (kind === 'link' && /^mailto:/i.test(href)) return true;
  if (/^[/#?]/.test(href) || /^\.{1,2}\//.test(href)) return true;
  return /^[^:&\\]*(?:[/?#]|$)/.test(href);
}
