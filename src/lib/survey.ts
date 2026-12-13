// แบบสอบถามประสบการณ์ใช้งานแล็บเมกเกอร์ — ฟอร์มและผลอยู่ใน piwd-os (pwdvisionworks.com/survey/maker-lab, แอดมินดูที่ /admin/content/surveys)
// ref บอกว่าผู้ตอบมาจากป้ายไหน (กรองผลตาม ref ได้ในหน้าแอดมิน) — ใช้ได้เฉพาะ a-z 0-9 - _
export const SURVEY_URL = 'https://pwdvisionworks.com/survey/maker-lab';
export const surveyHref = (ref: string) => `${SURVEY_URL}?ref=${ref}`;
// ปิดป้าย/กดไปตอบแล้ว → ไม่แสดงป้ายในหน้ารวมอีก (เก็บในเบราว์เซอร์)
export const SURVEY_DISMISS_KEY = 'survey-maker-lab-2026-12';
