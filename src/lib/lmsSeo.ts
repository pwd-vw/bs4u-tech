// LMS ขั้น E — ตัวช่วยหน้าผู้เรียน/SEO (ฟังก์ชันบริสุทธิ์ ทดสอบหน่วยได้): รายการข้อความ, ระดับความยาก, JSON-LD
export const DIFFICULTY_LABEL: Record<string, string> = { easy: 'ง่าย', medium: 'ปานกลาง', hard: 'ยาก' };
export const SITE_NAME = 'BS4U Tech';

/** textarea (บรรทัดละข้อ) หรือ array → รายการข้อความ · null = ไม่ถูกต้อง · ว่าง = [] */
export function parseTextList(raw: unknown, max = 12, maxLen = 200): string[] | null {
  if (raw === undefined || raw === null || raw === '') return [];
  const items = Array.isArray(raw) ? raw : typeof raw === 'string' ? raw.split(/\r?\n/) : null;
  if (!items) return null;
  const out: string[] = [];
  for (const it of items) {
    if (typeof it !== 'string') return null;
    const t = it.replace(/^\s*[-•*]\s*/, '').trim();
    if (!t) continue;
    if (t.length > maxLen) return null;
    out.push(t);
  }
  return out.length > max ? null : out;
}
/** อ่านคอลัมน์ *_json ที่เป็น array ของข้อความอย่างปลอดภัย */
export function textList(json: string | null | undefined): string[] {
  try {
    const v = JSON.parse(json || '[]');
    return Array.isArray(v) ? v.filter((x): x is string => typeof x === 'string' && !!x.trim()).slice(0, 20) : [];
  } catch { return []; }
}
export const normDifficulty = (v: unknown): 'easy' | 'medium' | 'hard' | null => (v === 'easy' || v === 'medium' || v === 'hard' ? v : null);

type Crumb = { name: string; url: string };
export const breadcrumbJsonLd = (items: Crumb[]) => ({
  '@context': 'https://schema.org', '@type': 'BreadcrumbList',
  itemListElement: items.map((c, i) => ({ '@type': 'ListItem', position: i + 1, name: c.name, item: c.url })),
});

const provider = (origin: string) => ({ '@type': 'Organization', name: SITE_NAME, url: origin });

/** Course (แล็บ) — เนื้อหาเรียนฟรีสำหรับสมาชิก จึงระบุ isAccessibleForFree ได้ตามจริง */
export function courseJsonLd(o: { origin: string; slug: string; title: string; description: string; objectives: string[]; prerequisites: string[]; board?: string }) {
  return {
    '@context': 'https://schema.org', '@type': 'Course', name: o.title, description: o.description,
    url: `${o.origin}/courses/${o.slug}/`, inLanguage: 'th', provider: provider(o.origin), isAccessibleForFree: true,
    ...(o.objectives.length ? { teaches: o.objectives } : {}),
    ...(o.prerequisites.length ? { coursePrerequisites: o.prerequisites } : {}),
    ...(o.board ? { about: o.board } : {}),
  };
}
/** LearningResource (ภารกิจ) เชื่อมกับแล็บด้วย isPartOf */
export function missionJsonLd(o: { origin: string; courseSlug: string; courseTitle: string; slug: string; title: string; description: string; minutes?: number | null; difficulty?: string | null; software: string[] }) {
  return {
    '@context': 'https://schema.org', '@type': 'LearningResource', name: o.title, description: o.description,
    url: `${o.origin}/courses/${o.courseSlug}/${o.slug}/`, inLanguage: 'th', provider: provider(o.origin), isAccessibleForFree: true,
    learningResourceType: 'ภารกิจปฏิบัติการกับบอร์ดจริง',
    isPartOf: { '@type': 'Course', name: o.courseTitle, url: `${o.origin}/courses/${o.courseSlug}/` },
    ...(o.minutes ? { timeRequired: `PT${o.minutes}M` } : {}),
    ...(o.difficulty && DIFFICULTY_LABEL[o.difficulty] ? { educationalLevel: DIFFICULTY_LABEL[o.difficulty] } : {}),
    ...(o.software.length ? { teaches: o.software } : {}),
  };
}

/** หัวข้อ H2 ของภารกิจ → ปุ่มกระโดด (เฉพาะที่มี id) */
export function jumpLinks(headings: { id: string; text: string; depth: number }[], max = 8) {
  return headings.filter((h) => h.depth === 2 && h.id && h.text.trim()).slice(0, max);
}

/** โครงภารกิจมาตรฐาน LEARN → PREPARE → BUILD → TEST → CHALLENGE (ใช้เป็นต้นแบบในหน้าแอดมิน) */
export const MISSION_SECTIONS = ['LEARN เรียนรู้', 'PREPARE เตรียมอุปกรณ์', 'BUILD ลงมือทำ', 'TEST ทดสอบ', 'CHALLENGE ท้าทาย'] as const;
export const MISSION_TEMPLATE_MD = MISSION_SECTIONS.map((s) => `## ${s}\n\n(เขียนเนื้อหาส่วนนี้)\n`).join('\n');
/** ส่วนที่ยังขาดเมื่อเทียบกับโครงมาตรฐาน (คำเตือนอย่างเดียว ไม่บล็อก — เนื้อหาเดิมใช้หัวข้ออิสระ) */
export function missingSections(bodyMd: string): string[] {
  const heads = [...bodyMd.matchAll(/^##\s+(.+)$/gm)].map((m) => m[1].toUpperCase());
  return MISSION_SECTIONS.map((s) => s.split(' ')[0]).filter((key) => !heads.some((h) => h.includes(key)));
}
