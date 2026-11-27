const ESCAPES: Record<string, string> = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' };

/** ใช้กับทุกค่าที่มาจากฐานข้อมูล/R2/ภายนอก ก่อนต่อเข้า HTML string (innerHTML) */
export function escapeHtml(value: unknown): string {
  return String(value ?? '').replace(/[&<>"']/g, (c) => ESCAPES[c]);
}

/** JSON สำหรับฝังใน <script>: JSON.stringify ไม่ escape "</script>" จึงต้องแปลง < > & เป็น \\uXXXX (ค่ายังเท่าเดิมเมื่อ parse) */
export function jsonForScript(value: unknown): string {
  return JSON.stringify(value).replace(/[<>&]/g, (c) => '\\u' + c.charCodeAt(0).toString(16).padStart(4, '0'));
}
