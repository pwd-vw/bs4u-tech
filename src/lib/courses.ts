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
  sort_order: number; status: 'draft' | 'coming_soon' | 'published';
}
export interface Level { id: number; course_id: number; order_index: number; title: string; summary: string | null; is_free: number }
export interface Mission {
  id: number; course_id: number; level_id: number; order_index: number; slug: string; title: string; summary: string | null;
  body_md: string; kit_json: string; check_json: string; xp: number; coins: number; minutes: number | null; status: 'draft' | 'published';
}
export interface ProductRef { sku?: string; name: string; slug: string }

export type Check =
  | { type: 'choice'; question: string; options: string[]; answer: number }
  | { type: 'value'; question: string; placeholder?: string; accept: string[] }
  | { type: 'range'; question: string; placeholder?: string; unit?: string; min: number; max: number };
export type PublicCheck =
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
  if (c.type === 'choice') return { type: 'choice', question: c.question, options: c.options };
  return { type: c.type, question: c.question, placeholder: c.placeholder, unit: c.type === 'range' ? c.unit : undefined };
}

/** ตัดช่องว่าง/จุลภาค/หน่วยองศา ไม่สนตัวพิมพ์ — "150,000,000" = "150000000" · "150 MHz" = "150mhz" */
export function normalizeAnswer(s: string): string {
  return s.toLowerCase().normalize('NFKC').replace(/[\s,]/g, '').replace(/°c?$/, '').trim();
}

export function gradeAnswer(c: Check, answer: unknown): boolean {
  if (c.type === 'choice') return Number.isInteger(answer) && answer === c.answer;
  if (typeof answer !== 'string' || answer.length > 200) return false;
  const a = normalizeAnswer(answer);
  if (!a) return false;
  if (c.type === 'value') return c.accept.some((x) => normalizeAnswer(x) === a);
  const n = Number(a);
  return Number.isFinite(n) && n >= c.min && n <= c.max;
}

/** ผู้เรียนเลเวลเท่าไรจาก XP รวม — 100 XP ต่อเลเวล */
export const learnerLevel = (xp: number) => 1 + Math.floor(xp / 100);

// ---------- สิทธิ์ ----------

/**
 * สิทธิ์เรียนด่านที่ไม่ฟรี: แอดมิน · แอดมินให้สิทธิ์รายอีเมล (lms_grants) ·
 * หรืออีเมลที่ล็อกอินเคยซื้อ SKU ใน products_json (ถาม piwd-os — ออเดอร์เว็บที่ชำระแล้ว/ออเดอร์ช่องทางอื่น/ใบเสร็จ)
 */
export async function hasPaidAccess(db: D1Database, user: SessionUser | null, course: Course): Promise<boolean> {
  if (!user) return false;
  if (isCmsAdmin(user)) return true;
  const email = (user.email ?? '').trim().toLowerCase();
  if (!email) return false;
  const grant = await db.prepare(`SELECT 1 ok FROM lms_grants WHERE course_id = ? AND email = ?`).bind(course.id, email).first();
  if (grant) return true;
  const skus = parseJsonArray<ProductRef>(course.products_json).map((p) => p?.sku).filter((s): s is string => typeof s === 'string' && !!s);
  const owned = await purchasedSkus(env as PiwdEnv, email, skus);
  return !!owned && owned.length > 0;
}

/** หน้าหลักสูตรเปิดให้ทุกคนเมื่อเผยแพร่แล้ว — draft / coming_soon แอดมินดูตัวอย่างได้ */
export const canView = (course: Course, user: SessionUser | null) => course.status === 'published' || (!!user && isCmsAdmin(user));

// ---------- อ่านข้อมูล ----------

export async function listCourses(db: D1Database): Promise<Course[]> {
  const { results } = await db
    .prepare(`SELECT * FROM lms_courses WHERE status IN ('published','coming_soon') ORDER BY sort_order, id`)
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
  | { ok: true; passed: boolean; already?: boolean; xp: number; coins: number; courseCompleted: boolean; bonusCoins: number; nextHref: string | null }
  | { ok: false; status: number; error: string };

export async function submitAnswer(
  db: D1Database,
  user: SessionUser,
  missionId: number,
  answer: unknown
): Promise<SubmitResult> {
  const mission = await db.prepare(`SELECT * FROM lms_missions WHERE id = ?`).bind(missionId).first<Mission>();
  const course = mission ? await db.prepare(`SELECT * FROM lms_courses WHERE id = ?`).bind(mission.course_id).first<Course>() : null;
  const admin = isCmsAdmin(user);
  if (!mission || !course || ((mission.status !== 'published' || course.status !== 'published') && !admin)) {
    return { ok: false, status: 404, error: 'ไม่พบภารกิจนี้' };
  }
  const { levels, missions } = await getCourseTree(db, course.id, admin);
  const level = levels.find((l) => l.id === mission.level_id);
  if (!level) return { ok: false, status: 404, error: 'ไม่พบด่านของภารกิจนี้' };
  if (!level.is_free && !(await hasPaidAccess(db, user, course))) {
    return { ok: false, status: 403, error: 'ด่านนี้สำหรับสมาชิกที่ซื้อสินค้าของหลักสูตร' };
  }

  const passed = await getPassedMissionIds(db, user.id, course.id);
  const idx = missions.findIndex((m) => m.id === mission.id);
  const next = idx >= 0 ? missions[idx + 1] ?? null : null;
  const nextHref = next ? `/courses/${course.slug}/${next.slug}/` : null;
  if (passed.has(mission.id)) return { ok: true, passed: true, already: true, xp: 0, coins: 0, courseCompleted: false, bonusCoins: 0, nextHref };
  const prev = idx > 0 ? missions[idx - 1] : null;
  if (prev && !passed.has(prev.id)) return { ok: false, status: 409, error: `ต้องผ่านภารกิจ "${prev.title}" ก่อน` };

  const check = parseCheck(mission.check_json);
  if (!check) return { ok: false, status: 500, error: 'จุดตรวจของภารกิจนี้ตั้งค่าไม่ถูกต้อง แจ้งผู้ดูแล' };
  const ok = gradeAnswer(check, answer);

  const upsert = db
    .prepare(
      `INSERT INTO lms_progress (user_sub, mission_id, status, attempts, passed_at) VALUES (?1, ?2, ?3, 1, ?4)
       ON CONFLICT(user_sub, mission_id) DO UPDATE SET attempts = attempts + 1,
         status = CASE WHEN status = 'passed' THEN 'passed' ELSE excluded.status END,
         passed_at = COALESCE(passed_at, excluded.passed_at)`
    )
    .bind(user.id, mission.id, ok ? 'passed' : 'started', ok ? new Date().toISOString() : null);
  if (!ok) {
    await upsert.run();
    return { ok: true, passed: false, xp: 0, coins: 0, courseCompleted: false, bonusCoins: 0, nextHref: null };
  }

  const reward = (ref: string, xp: number, coins: number) =>
    db
      .prepare(`INSERT OR IGNORE INTO lms_rewards (user_sub, email, source_ref, xp, coins) VALUES (?, ?, ?, ?, ?)`)
      .bind(user.id, user.email, ref, xp, coins);
  const stmts = [upsert, reward(`mission:${mission.id}`, mission.xp, mission.coins)];
  // จบหลักสูตร = ทุกด่านมีภารกิจที่เผยแพร่แล้ว และผ่านครบทุกภารกิจ (นับรวมภารกิจนี้)
  // ด่านที่ยังไม่มีเนื้อหา → ยังไม่นับว่าจบ (กันได้โบนัสจบหลักสูตรจากด่านฟรีด่านเดียว)
  const published = missions.filter((m) => m.status === 'published');
  const courseCompleted =
    course.status === 'published' &&
    levels.length > 0 &&
    levels.every((l) => published.some((m) => m.level_id === l.id)) &&
    published.every((m) => m.id === mission.id || passed.has(m.id));
  if (courseCompleted) stmts.push(reward(`course:${course.id}`, course.completion_xp, course.completion_coins));
  await db.batch(stmts);
  return {
    ok: true,
    passed: true,
    xp: mission.xp,
    coins: mission.coins,
    courseCompleted,
    bonusCoins: courseCompleted ? course.completion_coins : 0,
    nextHref,
  };
}
