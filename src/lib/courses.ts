// ระบบหลักสูตร (LMS) — แผน: piwd-os/docs/LMS_PLAN.md · ตาราง: migrations/0007_lms.sql
// กติกา: ด่านที่ is_free = 1 สมาชิกทุกคนเรียนได้ ด่านอื่นต้องซื้อสินค้าของหลักสูตร (ตรวจสิทธิ์จาก piwd-os — src/lib/piwd.ts)
// เฉลย (check_json) อยู่ฝั่งเซิร์ฟเวอร์เท่านั้น — หน้าเว็บได้แค่ publicCheck()
import { env } from 'cloudflare:workers';
import type { SessionUser } from './adminAuth';
import { isCmsAdmin } from './adminAuth';
import { purchasedSkus, type PiwdEnv } from './piwd';

export const STOREFRONT_ORIGIN = 'https://pwdvisionworks.com';

export interface Course {
  id: number; slug: string; title: string; board: string; summary: string | null; description_md: string | null;
  cover_url: string | null; products_json: string; completion_coins: number; completion_xp: number;
  sort_order: number; status: CourseStatus; experiment_coin_rate: number;
  seo_title?: string | null; seo_description?: string | null; objectives_json?: string | null; prerequisites_json?: string | null;
  /** product = ด่าน 1 ฟรี ด่านถัดไปสำหรับผู้ซื้อ มีเหรียญ · open = เรียนฟรีทุกด่าน ได้ XP อย่างเดียว */
  kind: 'product' | 'open';
}
export type CourseStatus = 'draft' | 'experiment' | 'coming_soon' | 'published';
export interface Level {
  id: number; course_id: number; order_index: number; title: string; summary: string | null; is_free: number;
  difficulty?: 'easy' | 'medium' | 'hard' | null; objectives_json?: string | null; completion_criteria?: string | null;
}
export interface Mission {
  id: number; course_id: number; level_id: number; order_index: number; slug: string; title: string; summary: string | null;
  body_md: string; kit_json: string; check_json: string; xp: number; coins: number; minutes: number | null; status: 'draft' | 'published';
  seo_title?: string | null; seo_description?: string | null; faq_json?: string | null; links_json?: string; tags?: string | null;
  /** questions = คลังคำถามในตาราง lms_check_questions · read = จุดตรวจ "อ่านจบ" (ข้อความใน check_json) */
  check_mode: 'questions' | 'read';
  difficulty?: 'easy' | 'medium' | 'hard' | null; software_json?: string | null;
}
export interface ProductRef { sku?: string; name: string; slug: string }

export type Check =
  | { type: 'choice'; question: string; options: string[]; answer: number }
  | { type: 'value'; question: string; placeholder?: string; accept: string[] }
  | { type: 'range'; question: string; placeholder?: string; unit?: string; min: number; max: number }
  | { type: 'read'; question: string };
export type PublicCheck =
  | { type: 'read'; question: string }
  | { type: 'choice'; question: string; options: string[] }
  | { type: 'value' | 'range'; question: string; placeholder?: string; unit?: string };

export function parseJsonArray<T>(s: string | null | undefined): T[] {
  try {
    const v = JSON.parse(s || '[]');
    return Array.isArray(v) ? v : [];
  } catch {
    return [];
  }
}

export const productHref = (slug: string) => `${STOREFRONT_ORIGIN}/products/${encodeURIComponent(slug)}`;

/** ตรวจรูปแบบ check_json (ใช้ทั้งตอนแอดมินบันทึกและตอนตรวจคำตอบ) — คืน null ถ้าไม่ถูกต้อง */
export function parseCheck(raw: string): Check | null {
  let c: Record<string, unknown>;
  try {
    c = JSON.parse(raw);
  } catch {
    return null;
  }
  if (c && typeof c === 'object' && c.type === 'read') return { type: 'read', question: typeof c.question === 'string' && c.question.trim() ? c.question : 'อ่านบทนี้จบแล้ว' };
  if (!c || typeof c !== 'object' || typeof c.question !== 'string' || !c.question.trim()) return null;
  const opt = (k: string) => (typeof c[k] === 'string' ? (c[k] as string) : undefined);
  if (c.type === 'choice') {
    const options = c.options;
    if (!Array.isArray(options) || options.length < 2 || !options.every((o) => typeof o === 'string')) return null;
    if (!Number.isInteger(c.answer) || (c.answer as number) < 0 || (c.answer as number) >= options.length) return null;
    return { type: 'choice', question: c.question, options: options as string[], answer: c.answer as number };
  }
  if (c.type === 'value') {
    const accept = c.accept;
    if (!Array.isArray(accept) || !accept.length || !accept.every((a) => typeof a === 'string' && normalizeAnswer(a))) return null;
    return { type: 'value', question: c.question, placeholder: opt('placeholder'), accept: accept as string[] };
  }
  if (c.type === 'range') {
    if (typeof c.min !== 'number' || typeof c.max !== 'number' || !(c.min <= c.max)) return null;
    return { type: 'range', question: c.question, placeholder: opt('placeholder'), unit: opt('unit'), min: c.min, max: c.max };
  }
  return null;
}

export function publicCheck(c: Check): PublicCheck {
  if (c.type === 'read') return { type: 'read', question: c.question };
  if (c.type === 'choice') return { type: 'choice', question: c.question, options: c.options };
  return { type: c.type, question: c.question, placeholder: c.placeholder, unit: c.type === 'range' ? c.unit : undefined };
}

/** ตัดช่องว่าง/จุลภาค/หน่วยองศา ไม่สนตัวพิมพ์ — "150,000,000" = "150000000" · "150 MHz" = "150mhz" */
export function normalizeAnswer(s: string): string {
  return s.toLowerCase().normalize('NFKC').replace(/[\s,]/g, '').replace(/°c?$/, '').trim();
}

export function gradeAnswer(c: Check, answer: unknown): boolean {
  if (c.type === 'read') return answer === true; // จุดตรวจแบบอ่านจบ — กดปุ่มยืนยัน
  if (c.type === 'choice') return Number.isInteger(answer) && answer === c.answer;
  if (typeof answer !== 'string' || answer.length > 200) return false;
  const a = normalizeAnswer(answer);
  if (!a) return false;
  if (c.type === 'value') return c.accept.some((x) => normalizeAnswer(x) === a);
  const n = Number(a);
  return Number.isFinite(n) && n >= c.min && n <= c.max;
}

// ---------- คลังคำถามสุ่ม (ตาราง lms_check_questions — migrations/0029) ----------
// ผู้เรียนแต่ละคนได้ 1 ข้อที่เซิร์ฟเวอร์สุ่มจากโจทย์ที่ is_active · ข้อใหม่ไม่ซ้ำข้อที่เคยได้จนกว่าจะครบคลัง
// ตัวเลือก (choice) สลับลำดับทุกครั้ง · เฉลย (spec_json) อยู่ฝั่งเซิร์ฟเวอร์เท่านั้น
export type PoolQuestion = Exclude<Check, { type: 'read' }> & { id: string };
export type CheckSpec = { kind: 'single'; check: Check } | { kind: 'pool'; questions: PoolQuestion[] };
export type DrawnCheck = { qid: string | null; check: Check; perm: number[] | null };
export type QuestionRow = {
  id: string; mission_id: number; position: number; type: 'choice' | 'value' | 'range'; question: string; spec_json: string;
  explanation: string | null; difficulty: 'easy' | 'medium' | 'hard'; learning_objective: string | null; is_active: number;
};

/** จำนวนโจทย์ที่ใช้งานอยู่ขั้นต่ำก่อนเผยแพร่ภารกิจแบบคลังคำถาม */
export const MIN_ACTIVE_QUESTIONS = 5;
export const MAX_QUESTIONS_PER_MISSION = 100;
export const DIFFICULTIES = ['easy', 'medium', 'hard'] as const;

/** เหตุผลที่เผยแพร่ภารกิจไม่ได้ (null = เผยแพร่ได้) */
export function publishBlocker(mode: Mission['check_mode'], activeQuestions: number): string | null {
  if (mode === 'read') return null;
  return activeQuestions >= MIN_ACTIVE_QUESTIONS ? null : `ต้องมีคำถามที่ใช้งานอยู่อย่างน้อย ${MIN_ACTIVE_QUESTIONS} ข้อก่อนเผยแพร่ (ตอนนี้ ${activeQuestions} ข้อ)`;
}

/** ภารกิจที่เผยแพร่อยู่ ห้ามลดจำนวนโจทย์ที่ใช้งานอยู่ให้ต่ำกว่าขั้นต่ำ (ภารกิจเก่าที่ต่ำกว่าขั้นต่ำอยู่แล้วเพิ่มได้ ลดไม่ได้) */
export function reductionBlocker(missionStatus: string, activeBefore: number, activeAfter: number): string | null {
  if (missionStatus === 'published' && activeAfter < MIN_ACTIVE_QUESTIONS && activeAfter < activeBefore) {
    return `ภารกิจนี้เผยแพร่อยู่ — จะเหลือคำถามที่ใช้งานอยู่ ${activeAfter} ข้อ (ขั้นต่ำ ${MIN_ACTIVE_QUESTIONS}) ตั้งภารกิจเป็น draft ก่อน`;
  }
  return null;
}

/** แถวในตาราง → โจทย์พร้อมตรวจ · null ถ้า spec เสีย (ข้ามข้อนั้น ไม่ให้ทั้งภารกิจล้ม) */
export function questionToCheck(row: Pick<QuestionRow, 'id' | 'type' | 'question' | 'spec_json'>): PoolQuestion | null {
  let spec: unknown;
  try { spec = JSON.parse(row.spec_json); } catch { return null; }
  if (!spec || typeof spec !== 'object' || Array.isArray(spec)) return null;
  const clean = Object.fromEntries(Object.entries(spec).filter(([, v]) => v !== null));
  if (row.type !== 'choice' && row.type !== 'value' && row.type !== 'range') return null;
  const parsed = parseCheck(JSON.stringify({ ...clean, type: row.type, question: row.question }));
  return parsed && parsed.type !== 'read' ? { ...parsed, id: row.id } : null;
}

/** ตรวจโจทย์ที่แอดมินส่งมา (type choice|value|range) → ค่าสำหรับบันทึกลงตาราง */
export function buildQuestion(input: Record<string, unknown>): { ok: true; type: QuestionRow['type']; question: string; spec_json: string } | { ok: false; error: string } {
  if (input.type !== 'choice' && input.type !== 'value' && input.type !== 'range') return { ok: false, error: 'type ต้องเป็น choice / value / range' };
  const parsed = parseCheck(JSON.stringify({ ...input, question: typeof input.question === 'string' ? input.question.trim() : '' }));
  if (!parsed || parsed.type === 'read') return { ok: false, error: 'โจทย์ไม่ถูกต้อง — ตรวจโจทย์ ตัวเลือก (อย่างน้อย 2) คำตอบที่ถูก หรือช่วงตัวเลข' };
  const { type: _t, question, ...spec } = parsed;
  if (question.length > 1000) return { ok: false, error: 'โจทย์ยาวเกิน 1000 ตัวอักษร' };
  return { ok: true, type: parsed.type, question, spec_json: JSON.stringify(spec) };
}

/** สร้างจุดตรวจของภารกิจ: โหมดอ่านจบใช้ check_json · โหมดคลังคำถามอ่านจากตาราง (เฉพาะข้อที่ is_active) */
export async function getCheckSpec(db: D1Database, mission: Pick<Mission, 'id' | 'check_json' | 'check_mode'>): Promise<CheckSpec | null> {
  if (mission.check_mode === 'read') {
    const c = parseCheck(mission.check_json);
    return c && c.type === 'read' ? { kind: 'single', check: c } : null;
  }
  const { results } = await db.prepare(`SELECT * FROM lms_check_questions WHERE mission_id = ? AND is_active = 1 ORDER BY position, rowid`).bind(mission.id).all<QuestionRow>();
  const questions = results.map(questionToCheck).filter((q): q is PoolQuestion => !!q);
  return questions.length ? { kind: 'pool', questions } : null;
}

/** ภารกิจที่เผยแพร่แล้วแต่มีคำถามใช้งานอยู่น้อยกว่าขั้นต่ำ — แค่รายงาน ไม่ถอดการเผยแพร่อัตโนมัติ */
export async function checkpointGaps(db: D1Database): Promise<{ mission_id: number; title: string; course_slug: string; active: number }[]> {
  const { results } = await db.prepare(
    `SELECT mission_id, title, course_slug, active FROM (
       SELECT m.id mission_id, m.title title, c.slug course_slug, c.sort_order, m.course_id, m.level_id, m.order_index,
              (SELECT COUNT(*) FROM lms_check_questions q WHERE q.mission_id = m.id AND q.is_active = 1) active
         FROM lms_missions m JOIN lms_courses c ON c.id = m.course_id
        WHERE m.status = 'published' AND m.check_mode = 'questions')
      WHERE active < ${Number(MIN_ACTIVE_QUESTIONS)}
      ORDER BY sort_order, course_id, level_id, order_index`)
    .all<{ mission_id: number; title: string; course_slug: string; active: number }>();
  return results;
}

const shuffled = (n: number): number[] => {
  const a = Array.from({ length: n }, (_, i) => i);
  for (let i = n - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; }
  return a;
};
const parseIds = (s: string | null | undefined): string[] => { try { const v = JSON.parse(s || '[]'); return Array.isArray(v) ? v.filter((x) => typeof x === 'string') : []; } catch { return []; } };

function materialize(q: PoolQuestion): Check {
  const { id: _id, ...rest } = q;
  return rest as Check;
}

/** ข้อที่ผู้เรียนเห็นอยู่ตอนนี้ (ใช้ซ้ำข้อเดิมถ้ายังไม่ตอบ) หรือสุ่มข้อใหม่ — fresh=true บังคับสุ่มข้อใหม่ (หลังตอบ) */
export async function getDrawnCheck(db: D1Database, userSub: string | null, mission: Pick<Mission, 'id' | 'check_json' | 'check_mode'>, fresh = false): Promise<DrawnCheck | null> {
  const spec = await getCheckSpec(db, mission);
  if (!spec) return null;
  if (spec.kind === 'single') return { qid: null, check: spec.check, perm: null };
  const pool = spec.questions;
  const row = userSub ? await db.prepare(`SELECT q_id, perm, seen FROM lms_check_draws WHERE user_sub = ? AND mission_id = ?`).bind(userSub, mission.id).first<{ q_id: string; perm: string | null; seen: string }>() : null;
  const cur = row ? pool.find((q) => q.id === row.q_id) : undefined;
  if (row && cur && !fresh) {
    const perm = cur.type === 'choice' ? (JSON.parse(row.perm || 'null') as number[] | null) : null;
    if (cur.type !== 'choice' || (perm && perm.length === cur.options.length)) return { qid: cur.id, check: materialize(cur), perm };
  }
  let seen = parseIds(row?.seen).filter((id) => pool.some((q) => q.id === id));
  let fresher = pool.filter((q) => !seen.includes(q.id) && q.id !== row?.q_id);
  if (!fresher.length) { seen = []; fresher = pool.length > 1 ? pool.filter((q) => q.id !== row?.q_id) : pool; }  // ครบคลังแล้ว วนรอบใหม่ (ไม่ซ้ำข้อที่เพิ่งตอบ)
  const pick = fresher[Math.floor(Math.random() * fresher.length)];
  const perm = pick.type === 'choice' ? shuffled(pick.options.length) : null;
  if (userSub) {
    await db.prepare(`INSERT INTO lms_check_draws (user_sub, mission_id, q_id, perm, seen) VALUES (?1, ?2, ?3, ?4, ?5)
      ON CONFLICT(user_sub, mission_id) DO UPDATE SET q_id = excluded.q_id, perm = excluded.perm, seen = excluded.seen, drawn_at = datetime('now')`)
      .bind(userSub, mission.id, pick.id, perm ? JSON.stringify(perm) : null, JSON.stringify([...seen, pick.id].slice(-100))).run();
  }
  return { qid: pick.id, check: materialize(pick), perm };
}

/** รูปที่ส่งไปหน้าเว็บ: ตัวเลือกเรียงตามลำดับที่สุ่ม ไม่มีเฉลย */
export function publicDrawn(d: DrawnCheck): PublicCheck {
  if (d.check.type === 'choice' && d.perm) return { type: 'choice', question: d.check.question, options: d.perm.map((i) => (d.check as Extract<Check, { type: 'choice' }>).options[i]) };
  return publicCheck(d.check);
}

/** ผู้เรียนเลเวลเท่าไรจาก XP รวม — 100 XP ต่อเลเวล */
export const learnerLevel = (xp: number) => 1 + Math.floor(xp / 100);

// ---------- โหมดเหรียญ ----------

/** งบเหรียญสูงสุดต่อหลักสูตร (รวมโบนัสจบ) — กติกาเจ้าของ 12 ธ.ค. 2569 */
export const COURSE_COIN_BUDGET = 300;
/** สัดส่วนโบนัสจบหลักสูตรในสูตรอัตโนมัติ */
export const COMPLETION_SHARE = 0.15;

/**
 * เหรียญจริงเฉพาะหลักสูตรที่เผยแพร่ (source_ref mission:/course:)
 * experiment = ผู้ทดสอบได้เหรียญตามอัตรา experiment_coin_rate (exp-mission:/exp-course:)
 * draft / coming_soon = แอดมินดูตัวอย่าง ไม่ได้เหรียญ
 */
export function rewardMode(course: Course): { mode: 'live' | 'experiment'; rate: number; prefix: '' | 'exp-' } {
  // หลักสูตร open ได้ XP อย่างเดียว (เจ้าของสั่ง 12 ธ.ค. 2569)
  if (course.kind === 'open') return { mode: course.status === 'published' ? 'live' : 'experiment', rate: 0, prefix: course.status === 'published' ? '' : 'exp-' };
  if (course.status === 'published') return { mode: 'live', rate: 1, prefix: '' };
  const rate = course.status === 'experiment' ? Math.min(1, Math.max(0, Number(course.experiment_coin_rate) || 0)) : 0;
  return { mode: 'experiment', rate, prefix: 'exp-' };
}
export const effectiveCoins = (coins: number, course: Course) => Math.round(coins * rewardMode(course).rate);

/** แบ่ง total เป็นจำนวนเต็มตามน้ำหนัก (largest remainder) — เศษเท่ากันให้รายการหลังก่อน · ถ้ามีรายการได้ 0 ยืมจากรายการที่ได้มากสุด */
export function allocate(total: number, weights: number[]): number[] {
  const n = weights.length;
  if (!n) return [];
  const sum = weights.reduce((a, b) => a + b, 0) || 1;
  const raw = weights.map((w) => (total * w) / sum);
  const out = raw.map((r) => Math.floor(r));
  let left = total - out.reduce((a, b) => a + b, 0);
  const order = raw.map((r, i) => ({ i, f: r - Math.floor(r) })).sort((a, b) => b.f - a.f || b.i - a.i);
  for (let k = 0; left > 0; k = (k + 1) % n, left--) out[order[k].i]++;
  if (total >= n) {
    for (let i = 0; i < n; i++) {
      if (out[i] > 0) continue;
      const j = out.indexOf(Math.max(...out));
      out[j]--;
      out[i]++;
    }
  }
  return out;
}

/**
 * สูตรเหรียญอัตโนมัติ: โบนัสจบ 15% ของงบ · ที่เหลือแบ่งตามด่านน้ำหนัก 1:2:4:8… (×2 ทุกด่าน)
 * ในด่าน ภารกิจสุดท้าย (บอส) ได้ 2 เท่าของภารกิจอื่น — ด่านที่ไม่มีภารกิจไม่นับ
 */
export function planCoins(
  levels: Pick<Level, 'id' | 'order_index'>[],
  missions: Pick<Mission, 'id' | 'level_id' | 'order_index'>[],
  budget = COURSE_COIN_BUDGET
): { completion: number; missions: Map<number, number> } {
  const lv = [...levels].sort((a, b) => a.order_index - b.order_index).filter((l) => missions.some((m) => m.level_id === l.id));
  const result = new Map<number, number>();
  if (!lv.length) return { completion: 0, missions: result };
  const completion = Math.round(budget * COMPLETION_SHARE);
  const perLevel = allocate(budget - completion, lv.map((_, i) => 2 ** i));
  lv.forEach((l, i) => {
    const ms = missions.filter((m) => m.level_id === l.id).sort((a, b) => a.order_index - b.order_index);
    const coins = allocate(perLevel[i], ms.map((_, j) => (j === ms.length - 1 ? 2 : 1)));
    ms.forEach((m, j) => result.set(m.id, coins[j]));
  });
  return { completion, missions: result };
}

// ---------- สิทธิ์และระดับรางวัล ----------
// นโยบายเจ้าของ 14 ธ.ค. 2569: สมาชิกเล่นได้ทุกด่านโดยไม่ต้องซื้อสินค้า
// ด่านที่ is_free = 1 (และหลักสูตร open) ทุกคนได้รางวัลเต็ม · ด่านอื่นได้รางวัลเต็มเมื่อมีสิทธิ์ (ซื้อสินค้า/grant/แอดมิน/ผู้ทดสอบ)
// ไม่มีสิทธิ์ = รางวัลมาตรฐาน (สัดส่วนด้านล่าง) · ซื้อทีหลังได้ส่วนต่างย้อนหลัง (topup-) — ห้ามอธิบายเงื่อนไขนี้บนหน้าสาธารณะ

/** สัดส่วนรางวัลมาตรฐานเทียบกับรางวัลเต็ม */
export const STANDARD_XP_RATE = 0.5;
export const STANDARD_COIN_RATE = 0.25;

/** ด่านรางวัลเต็มสำหรับทุกคน: ด่านที่ตั้ง is_free หรือหลักสูตรแบบ open */
export const isOpenLevel = (course: Course, level: Pick<Level, 'is_free'>) => course.kind === 'open' || !!level.is_free;

/** ทุกด่านของหลักสูตรเป็นด่านรางวัลเต็มสำหรับทุกคน (ไม่ต้องถามสิทธิ์) */
export const allLevelsOpen = (course: Course, levels: Pick<Level, 'is_free'>[]) => levels.every((l) => isOpenLevel(course, l));

const scaled = (n: number, rate: number) => (n > 0 ? Math.max(1, Math.round(n * rate)) : 0);

/** XP/เหรียญที่ได้จริงจากค่าเต็ม · full = รางวัลเต็ม · เหรียญคูณอัตราโหมด (เบต้า/open) ด้วย */
export function rewardFor(course: Course, xp: number, coins: number, full: boolean): { xp: number; coins: number } {
  const c = effectiveCoins(coins, course);
  return full ? { xp, coins: c } : { xp: scaled(xp, STANDARD_XP_RATE), coins: scaled(c, STANDARD_COIN_RATE) };
}

/** ภารกิจนี้ได้รางวัลเต็มไหม — fullAccess = ผลของ hasPaidAccess (ส่งมาเพื่อไม่ต้องถามซ้ำ) */
export const isFullLevel = (course: Course, level: Pick<Level, 'is_free'>, fullAccess: boolean) => fullAccess || isOpenLevel(course, level);

/**
 * ผู้มีสิทธิ์รางวัลเต็ม (เช่น ซื้อสินค้าหลังเล่นไปแล้ว): เติมส่วนต่างของภารกิจ/โบนัสจบที่เคยได้รางวัลมาตรฐาน
 * บันทึกเป็น source_ref `<prefix>topup-mission:<id>` / `<prefix>topup-course:<id>` (INSERT OR IGNORE — เติมครั้งเดียว)
 */
export async function grantFullTopUp(db: D1Database, user: SessionUser, course: Course, levels: Level[], missions: Mission[]): Promise<number> {
  const { prefix } = rewardMode(course);
  const lvOpen = new Map(levels.map((l) => [l.id, isOpenLevel(course, l)]));
  const targets = missions.filter((m) => !lvOpen.get(m.level_id));
  if (!targets.length && allLevelsOpen(course, levels)) return 0;
  const refs = [...targets.flatMap((m) => [`${prefix}mission:${m.id}`, `${prefix}topup-mission:${m.id}`]), `${prefix}course:${course.id}`, `${prefix}topup-course:${course.id}`];
  const { results } = await db
    .prepare(`SELECT source_ref, xp, coins FROM lms_rewards WHERE user_sub = ? AND source_ref IN (${refs.map(() => '?').join(',')})`)
    .bind(user.id, ...refs)
    .all<{ source_ref: string; xp: number; coins: number }>();
  const got = new Map(results.map((r) => [r.source_ref, r]));
  const stmts: D1PreparedStatement[] = [];
  const topUp = (base: string, fullXp: number, fullCoins: number) => {
    const have = got.get(`${prefix}${base}`);
    if (!have || got.has(`${prefix}topup-${base}`)) return;
    const full = rewardFor(course, fullXp, fullCoins, true);
    const dx = Math.max(0, full.xp - have.xp);
    const dc = Math.max(0, full.coins - have.coins);
    if (dx || dc) stmts.push(db.prepare(`INSERT OR IGNORE INTO lms_rewards (user_sub, email, source_ref, xp, coins) VALUES (?, ?, ?, ?, ?)`).bind(user.id, user.email, `${prefix}topup-${base}`, dx, dc));
  };
  for (const m of targets) topUp(`mission:${m.id}`, m.xp, m.coins);
  topUp(`course:${course.id}`, course.completion_xp, course.completion_coins);
  if (stmts.length) await db.batch(stmts);
  return stmts.length;
}

/** URL เดิม (บทความพื้นฐาน / Tutorial ที่ย้ายเข้า LMS) → ปลายทางใหม่ — ใช้ redirect 301 */
export async function legacyTarget(db: D1Database, pathname: string): Promise<string | null> {
  let decoded = pathname;
  try { decoded = decodeURIComponent(pathname); } catch { /* path เสีย — ใช้ตามเดิม */ }
  const path = decoded.endsWith('/') ? decoded : `${decoded}/`;
  const row = await db.prepare(`SELECT target FROM lms_legacy WHERE path = ?`).bind(path).first<{ target: string }>();
  return row?.target ?? null;
}

export async function isTester(db: D1Database, user: SessionUser | null, course: Course): Promise<boolean> {
  const email = (user?.email ?? '').trim().toLowerCase();
  if (!email || course.status !== 'experiment') return false;
  return !!(await db.prepare(`SELECT 1 ok FROM lms_testers WHERE course_id = ? AND email = ?`).bind(course.id, email).first());
}

/** เห็นหลักสูตร: เผยแพร่แล้ว · แอดมิน (ทุกสถานะ) · ผู้ทดสอบ (เฉพาะ experiment) */
export async function courseAccess(db: D1Database, user: SessionUser | null, course: Course) {
  const admin = !!user && isCmsAdmin(user);
  const tester = await isTester(db, user, course);
  return { view: course.status === 'published' || admin || tester, admin, tester };
}

/**
 * สิทธิ์เรียนด่านที่ไม่ฟรี: แอดมิน · ผู้ทดสอบของหลักสูตร experiment · แอดมินให้สิทธิ์รายอีเมล (lms_grants) ·
 * หรืออีเมลที่ล็อกอินเคยซื้อ SKU ใน products_json (ถาม piwd-os — ออเดอร์เว็บที่ชำระแล้ว/ออเดอร์ช่องทางอื่น/ใบเสร็จ)
 */
export async function hasPaidAccess(db: D1Database, user: SessionUser | null, course: Course): Promise<boolean> {
  if (!user) return false;
  if (isCmsAdmin(user)) return true;
  if (course.status === 'experiment') return isTester(db, user, course);
  const email = (user.email ?? '').trim().toLowerCase();
  if (!email) return false;
  const grant = await db.prepare(`SELECT 1 ok FROM lms_grants WHERE course_id = ? AND email = ?`).bind(course.id, email).first();
  if (grant) return true;
  const skus = parseJsonArray<ProductRef>(course.products_json).map((p) => p?.sku).filter((s): s is string => typeof s === 'string' && !!s);
  const owned = await purchasedSkus(env as PiwdEnv, email, skus);
  return !!owned && owned.length > 0;
}

// ---------- อ่านข้อมูล ----------

/** รายการหลักสูตรในหน้า /courses — ผู้ทดสอบเห็นหลักสูตร experiment ของตัวเองเพิ่ม แอดมินเห็น experiment ทั้งหมด */
export async function listCourses(db: D1Database, user: SessionUser | null = null): Promise<Course[]> {
  const admin = !!user && isCmsAdmin(user);
  const email = (user?.email ?? '').trim().toLowerCase();
  const { results } = await db
    .prepare(
      `SELECT * FROM lms_courses WHERE status IN ('published','coming_soon')
         OR (status = 'experiment' AND (?1 = 1 OR id IN (SELECT course_id FROM lms_testers WHERE email = ?2)))
       ORDER BY sort_order, id`
    )
    .bind(admin ? 1 : 0, email)
    .all<Course>();
  return results;
}

export async function getCourse(db: D1Database, slug: string): Promise<Course | null> {
  return db.prepare(`SELECT * FROM lms_courses WHERE slug = ?`).bind(slug).first<Course>();
}

/** ด่านและภารกิจของหลักสูตร เรียงตามลำดับเรียน — includeDraft สำหรับแอดมินดูตัวอย่าง */
export async function getCourseTree(db: D1Database, courseId: number, includeDraft = false) {
  const [levels, missions] = await db.batch([
    db.prepare(`SELECT * FROM lms_levels WHERE course_id = ? ORDER BY order_index`).bind(courseId),
    db
      .prepare(
        `SELECT m.* FROM lms_missions m JOIN lms_levels l ON l.id = m.level_id
         WHERE m.course_id = ? ${includeDraft ? '' : `AND m.status = 'published'`} ORDER BY l.order_index, m.order_index`
      )
      .bind(courseId),
  ]);
  return { levels: levels.results as unknown as Level[], missions: missions.results as unknown as Mission[] };
}

export async function getPassedMissionIds(db: D1Database, userSub: string, courseId: number): Promise<Set<number>> {
  const { results } = await db
    .prepare(
      `SELECT p.mission_id FROM lms_progress p JOIN lms_missions m ON m.id = p.mission_id
       WHERE p.user_sub = ? AND m.course_id = ? AND p.status = 'passed'`
    )
    .bind(userSub, courseId)
    .all<{ mission_id: number }>();
  return new Set(results.map((r) => r.mission_id));
}

export async function getLearnerStats(db: D1Database, userSub: string) {
  const row = await db
    .prepare(`SELECT COALESCE(SUM(xp),0) xp, COALESCE(SUM(coins),0) coins FROM lms_rewards WHERE user_sub = ?`)
    .bind(userSub)
    .first<{ xp: number; coins: number }>();
  const xp = row?.xp ?? 0;
  return { xp, coins: row?.coins ?? 0, level: learnerLevel(xp) };
}

export async function passedCountByCourse(db: D1Database, userSub: string): Promise<Map<number, number>> {
  const { results } = await db
    .prepare(
      `SELECT m.course_id, COUNT(*) n FROM lms_progress p JOIN lms_missions m ON m.id = p.mission_id
       WHERE p.user_sub = ? AND p.status = 'passed' AND m.status = 'published' GROUP BY m.course_id`
    )
    .bind(userSub)
    .all<{ course_id: number; n: number }>();
  return new Map(results.map((r) => [r.course_id, r.n]));
}

export async function publishedMissionCounts(db: D1Database): Promise<Map<number, number>> {
  const { results } = await db
    .prepare(`SELECT course_id, COUNT(*) n FROM lms_missions WHERE status = 'published' GROUP BY course_id`)
    .all<{ course_id: number; n: number }>();
  return new Map(results.map((r) => [r.course_id, r.n]));
}

// ---------- ส่งคำตอบ ----------

export type SubmitResult =
  | { ok: true; question?: PublicCheck; passed: boolean; already?: boolean; review?: boolean; xp: number; coins: number; courseCompleted: boolean; bonusCoins: number; nextHref: string | null }
  | { ok: false; status: number; error: string };

export async function submitAnswer(
  db: D1Database,
  user: SessionUser,
  missionId: number,
  answer: unknown
): Promise<SubmitResult> {
  const mission = await db.prepare(`SELECT * FROM lms_missions WHERE id = ?`).bind(missionId).first<Mission>();
  const course = mission ? await db.prepare(`SELECT * FROM lms_courses WHERE id = ?`).bind(mission.course_id).first<Course>() : null;
  const access = course ? await courseAccess(db, user, course) : null;
  if (!mission || !course || !access?.view || (mission.status !== 'published' && !access.admin)) {
    return { ok: false, status: 404, error: 'ไม่พบภารกิจนี้' };
  }
  const { levels, missions } = await getCourseTree(db, course.id, access.admin);
  const level = levels.find((l) => l.id === mission.level_id);
  if (!level) return { ok: false, status: 404, error: 'ไม่พบด่านของภารกิจนี้' };
  // เล่นได้ทุกด่าน — ถามสิทธิ์รางวัลเต็มเฉพาะเมื่อหลักสูตรมีด่านที่ไม่ใช่ด่านรางวัลเต็มสำหรับทุกคน
  const fullAccess = allLevelsOpen(course, levels) ? true : await hasPaidAccess(db, user, course);

  const passed = await getPassedMissionIds(db, user.id, course.id);
  const idx = missions.findIndex((m) => m.id === mission.id);
  const next = idx >= 0 ? missions[idx + 1] ?? null : null;
  const nextHref = next ? `/courses/${course.slug}/${next.slug}/` : null;
  const spec = await getCheckSpec(db, mission);
  if (!spec) return { ok: false, status: 500, error: 'เช็กพอยต์ของภารกิจนี้ยังไม่พร้อม (ไม่มีคำถามที่ใช้งานอยู่) แจ้งผู้ดูแล' };
  let ok: boolean;
  let nextQuestion: PublicCheck | undefined;
  if (spec.kind === 'pool') {
    // ตรวจตามโจทย์ที่เซิร์ฟเวอร์สุ่มให้ผู้เรียนคนนี้ — ไม่รับ id โจทย์จากหน้าเว็บ
    const drawn = await getDrawnCheck(db, user.id, mission);
    if (!drawn || drawn.check.type === 'read') return { ok: false, status: 409, error: 'โจทย์ถูกอัปเดต โหลดหน้านี้ใหม่เพื่อรับโจทย์ข้อใหม่' };
    let real: unknown = answer;
    if (drawn.check.type === 'choice') real = Number.isInteger(answer) && drawn.perm && (answer as number) >= 0 && (answer as number) < drawn.perm.length ? drawn.perm[answer as number] : -1;
    ok = gradeAnswer(drawn.check, real);
    // ตอบแล้ว (ถูกหรือผิด) สุ่มข้อใหม่ให้ทันที — ตอบผิดได้ลองข้อใหม่ ตอบถูกแล้วเล่นซ้ำจะไม่เจอข้อเดิม
    const again = await getDrawnCheck(db, user.id, mission, true);
    if (again) nextQuestion = publicDrawn(again);
  } else {
    ok = gradeAnswer(spec.check, answer);
  }

  // โหมดทบทวน: ภารกิจที่ผ่านแล้วตอบซ้ำได้ ตรวจถูก/ผิดตามปกติ แต่ไม่ได้เหรียญ/XP เพิ่ม
  if (passed.has(mission.id)) return { ok: true, question: nextQuestion, passed: ok, already: true, review: true, xp: 0, coins: 0, courseCompleted: false, bonusCoins: 0, nextHref };
  const prev = idx > 0 ? missions[idx - 1] : null;
  if (prev && !passed.has(prev.id)) return { ok: false, status: 409, error: `ต้องผ่านภารกิจ "${prev.title}" ก่อน` };

  const { mode, prefix } = rewardMode(course);
  if (fullAccess && !allLevelsOpen(course, levels)) await grantFullTopUp(db, user, course, levels, missions);
  const upsert = db
    .prepare(
      `INSERT INTO lms_progress (user_sub, mission_id, status, attempts, passed_at, mode) VALUES (?1, ?2, ?3, 1, ?4, ?5)
       ON CONFLICT(user_sub, mission_id) DO UPDATE SET attempts = attempts + 1,
         status = CASE WHEN status = 'passed' THEN 'passed' ELSE excluded.status END,
         passed_at = COALESCE(passed_at, excluded.passed_at)`
    )
    .bind(user.id, mission.id, ok ? 'passed' : 'started', ok ? new Date().toISOString() : null, mode);
  if (!ok) {
    await upsert.run();
    return { ok: true, question: nextQuestion, passed: false, xp: 0, coins: 0, courseCompleted: false, bonusCoins: 0, nextHref: null };
  }

  // เคยได้รางวัลแล้ว (เช่น เริ่มหลักสูตรใหม่แล้วผ่านซ้ำ) → ไม่ได้เพิ่ม และไม่แสดงว่าได้
  const missionRef = `${prefix}mission:${mission.id}`;
  const courseRef = `${prefix}course:${course.id}`;
  const { results: had } = await db
    .prepare(`SELECT source_ref FROM lms_rewards WHERE user_sub = ? AND source_ref IN (?, ?)`)
    .bind(user.id, missionRef, courseRef)
    .all<{ source_ref: string }>();
  const hadRef = new Set(had.map((r) => r.source_ref));
  const earn = rewardFor(course, mission.xp, mission.coins, isFullLevel(course, level, fullAccess));
  const coins = hadRef.has(missionRef) ? 0 : earn.coins;
  const xpGain = hadRef.has(missionRef) ? 0 : earn.xp;
  const reward = (ref: string, xp: number, c: number) =>
    db
      .prepare(`INSERT OR IGNORE INTO lms_rewards (user_sub, email, source_ref, xp, coins) VALUES (?, ?, ?, ?, ?)`)
      .bind(user.id, user.email, `${prefix}${ref}`, xp, c);
  const stmts = [upsert, reward(`mission:${mission.id}`, earn.xp, earn.coins)];
  // จบหลักสูตร = ทุกด่านมีภารกิจที่เผยแพร่แล้ว และผ่านครบทุกภารกิจ (นับรวมภารกิจนี้)
  // ด่านที่ยังไม่มีเนื้อหา → ยังไม่นับว่าจบ (กันได้โบนัสจบหลักสูตรจากด่านฟรีด่านเดียว)
  const published = missions.filter((m) => m.status === 'published');
  const courseCompleted =
    levels.length > 0 &&
    levels.every((l) => published.some((m) => m.level_id === l.id)) &&
    published.every((m) => m.id === mission.id || passed.has(m.id));
  const bonusEarn = rewardFor(course, course.completion_xp, course.completion_coins, fullAccess);
  const bonus = courseCompleted && !hadRef.has(courseRef) ? bonusEarn.coins : 0;
  if (courseCompleted) stmts.push(reward(`course:${course.id}`, bonusEarn.xp, bonusEarn.coins));
  await db.batch(stmts);
  return { ok: true, passed: true, xp: xpGain, coins, courseCompleted, bonusCoins: bonus, nextHref };
}

/** เริ่มหลักสูตรใหม่: ล้างเครื่องหมายผ่านของผู้เรียนคนนี้ แต่ไม่ล้างประวัติรางวัล (ผ่านซ้ำไม่ได้เหรียญเพิ่ม) */
export async function restartCourse(db: D1Database, userSub: string, courseId: number): Promise<number> {
  const r = await db
    .prepare(`DELETE FROM lms_progress WHERE user_sub = ? AND mission_id IN (SELECT id FROM lms_missions WHERE course_id = ?)`)
    .bind(userSub, courseId)
    .run();
  return r.meta.changes ?? 0;
}

/** ปิดช่วงทดลอง: ย้ายความคืบหน้าโหมด experiment ของหลักสูตรไปเก็บเป็นประวัติ ผู้ทดสอบเริ่มเรียนจริงใหม่ */
export function archiveExperimentProgress(db: D1Database, courseId: number): D1PreparedStatement[] {
  const where = `mode = 'experiment' AND mission_id IN (SELECT id FROM lms_missions WHERE course_id = ?)`;
  return [
    db
      .prepare(
        `INSERT INTO lms_progress_archive (user_sub, mission_id, mode, status, attempts, first_attempt_at, passed_at)
         SELECT user_sub, mission_id, mode, status, attempts, first_attempt_at, passed_at FROM lms_progress WHERE ${where}`
      )
      .bind(courseId),
    db.prepare(`DELETE FROM lms_progress WHERE ${where}`).bind(courseId),
  ];
}
