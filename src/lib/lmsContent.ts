// LMS ขั้น D — workflow ตรวจ/อนุมัติ + ตัวตรวจเนื้อหาภารกิจ + นำเข้า/ส่งออก JSON (ตรวจสอบก่อนบันทึกเสมอ)
// ไม่พึ่ง cloudflare:workers จึงทดสอบหน่วยได้ — migrations/0030_lms_review_workflow.sql
import { normDifficulty, parseTextList, textList } from './lmsSeo';
import { buildQuestion, COURSE_COIN_BUDGET, DIFFICULTIES, MAX_QUESTIONS_PER_MISSION, publishBlocker, type QuestionRow } from './courses';

export const SLUG = /^[a-z0-9]+(?:-[a-z0-9]+)*$/;
export type Body = Record<string, unknown>;

// ---------- ตัวช่วยตรวจฟิลด์ (ใช้ร่วมกันระหว่างฟอร์มแอดมินกับการนำเข้า) ----------
export const str = (b: Body, k: string) => (typeof b[k] === 'string' ? (b[k] as string).trim() : '');
export const optStr = (b: Body, k: string) => str(b, k) || null;
export const int = (b: Body, k: string, min: number, max: number, def?: number): number | null => {
  const v = b[k] === undefined || b[k] === '' || b[k] === null ? def : Number(b[k]);
  return v !== undefined && Number.isInteger(v) && v >= min && v <= max ? v : null;
};
const parseMaybeJson = (raw: unknown): { ok: true; v: unknown } | { ok: false } => {
  if (typeof raw !== 'string') return { ok: true, v: raw };
  try { return { ok: true, v: JSON.parse(raw) }; } catch { return { ok: false }; }
};
/** [{label, url https}] สูงสุด 6 ลิงก์ → JSON text · null = ไม่ถูกต้อง */
export function linkList(raw: unknown): string | null {
  if (raw === undefined || raw === null || raw === '') return '[]';
  const p = parseMaybeJson(raw); if (!p.ok) return null;
  const v = p.v as { label?: unknown; url?: unknown }[];
  if (!Array.isArray(v) || v.length > 6) return null;
  const ok = v.every((l) => l && typeof l === 'object' && typeof l.label === 'string' && l.label.trim() && typeof l.url === 'string' && /^https:\/\/[^\s"'<>]+$/.test(l.url));
  return ok ? JSON.stringify(v.map((l) => ({ label: (l.label as string).trim().slice(0, 60), url: l.url }))) : null;
}
/** [{q, a}] สูงสุด 20 ข้อ → JSON text | null (ไม่มี) | false (ไม่ถูกต้อง) */
export function faqList(raw: unknown): string | null | false {
  if (raw === undefined || raw === null || raw === '') return null;
  const p = parseMaybeJson(raw); if (!p.ok) return false;
  const v = p.v as { q?: unknown; a?: unknown }[];
  if (!Array.isArray(v) || v.length > 20 || !v.every((f) => f && typeof f.q === 'string' && typeof f.a === 'string')) return false;
  return JSON.stringify(v);
}
/** [{name, slug, sku?}] (products_json / kit_json) → JSON text | null */
export function productList(raw: unknown): string | null {
  if (raw === undefined || raw === null || raw === '') return '[]';
  const p = parseMaybeJson(raw); if (!p.ok) return null;
  const v = p.v as { name?: unknown; slug?: unknown; sku?: unknown }[];
  if (!Array.isArray(v) || v.length > 50) return null;
  const ok = v.every((x) => x && typeof x === 'object' && typeof x.name === 'string' && x.name.trim() && typeof x.slug === 'string' && SLUG.test(x.slug) && (x.sku === undefined || typeof x.sku === 'string'));
  return ok ? JSON.stringify(v.map((x) => ({ ...(x.sku ? { sku: x.sku } : {}), name: (x.name as string).trim(), slug: x.slug }))) : null;
}

export type MissionFields = {
  order_index: number; slug: string; title: string; summary: string | null; body_md: string; kit_json: string;
  check_mode: 'questions' | 'read'; check_json: string | null; xp: number; coins: number; minutes: number | null;
  seo_title: string | null; seo_description: string | null; faq_json: string | null; links_json: string; tags: string | null;
  difficulty: 'easy' | 'medium' | 'hard' | null; software_json: string | null;
};
/** ตรวจเนื้อหาภารกิจ (ไม่รวมสถานะ/ด่าน) — ข้อความ error ใช้ร่วมกับ admin API */
export function validateMission(b: Body): { ok: true; v: MissionFields } | { ok: false; error: string } {
  const order = int(b, 'order_index', 1, 999);
  const slug = str(b, 'slug'), title = str(b, 'title'), body = typeof b.body_md === 'string' ? b.body_md : '';
  const xp = int(b, 'xp', 0, 1000, 10), coins = int(b, 'coins', 0, COURSE_COIN_BUDGET, 5);
  const minutes = b.minutes === '' || b.minutes == null ? null : int(b, 'minutes', 1, 600);
  const mode = str(b, 'check_mode') || 'questions';
  if (!order || !SLUG.test(slug) || !title || !body.trim()) return { ok: false, error: 'ต้องมี order_index, slug (a-z 0-9 -), title และ body_md' };
  if (xp === null || coins === null || (b.minutes !== '' && b.minutes != null && minutes === null)) return { ok: false, error: `ตัวเลขไม่ถูกต้อง (เหรียญต่อภารกิจ 0–${COURSE_COIN_BUDGET})` };
  const kit = productList(b.kit_json);
  if (kit === null) return { ok: false, error: 'kit_json ต้องเป็น [{"name":"…","slug":"…"}]' };
  if (mode !== 'questions' && mode !== 'read') return { ok: false, error: 'check_mode ต้องเป็น questions / read' };
  const links = linkList(b.links_json);
  if (links === null) return { ok: false, error: 'ลิงก์ต้องเป็น [{"label":"…","url":"https://…"}] ไม่เกิน 6 รายการ' };
  const faq = faqList(b.faq_json);
  if (faq === false) return { ok: false, error: 'FAQ ต้องเป็น [{"q":"คำถาม","a":"คำตอบ"}]' };
  const readPrompt = str(b, 'read_prompt').slice(0, 200) || 'อ่านบทนี้จบแล้ว';
  const diffRaw = str(b, 'difficulty');
  if (diffRaw && !normDifficulty(diffRaw)) return { ok: false, error: 'ระดับความยากต้องเป็น easy / medium / hard' };
  const software = parseTextList(b.software, 12, 80);
  if (software === null) return { ok: false, error: 'ซอฟต์แวร์ที่ใช้: บรรทัดละ 1 รายการ ไม่เกิน 12 รายการ' };
  return { ok: true, v: {
    order_index: order, slug, title, summary: optStr(b, 'summary'), body_md: body, kit_json: kit, check_mode: mode,
    check_json: mode === 'read' ? JSON.stringify({ type: 'read', question: readPrompt }) : null,
    xp, coins, minutes, seo_title: optStr(b, 'seo_title'), seo_description: optStr(b, 'seo_description'), faq_json: faq, links_json: links, tags: optStr(b, 'tags'),
    difficulty: normDifficulty(diffRaw), software_json: software.length ? JSON.stringify(software) : null,
  } };
}

// ---------- workflow ----------
export const MISSION_STATES = ['draft', 'in_review', 'approved', 'published'] as const;
export type MissionState = (typeof MISSION_STATES)[number];
/** draft → ส่งตรวจ → อนุมัติ → เผยแพร่ · ปฏิเสธ/ถอนกลับได้เฉพาะเป็น draft */
export const TRANSITIONS: Record<MissionState, MissionState[]> = {
  draft: ['in_review'],
  in_review: ['approved', 'draft'],
  approved: ['published', 'draft'],
  published: ['draft'],
};
export const STATE_LABEL: Record<MissionState, string> = { draft: 'ร่าง', in_review: 'รอตรวจ', approved: 'อนุมัติแล้ว', published: 'เผยแพร่แล้ว' };
export const isState = (s: unknown): s is MissionState => MISSION_STATES.includes(s as MissionState);

/** เหตุผลที่เปลี่ยนสถานะไม่ได้ (null = ทำได้) — อนุมัติ/เผยแพร่ต้องผ่านกฎ ≥5 โจทย์ · ปฏิเสธต้องมีเหตุผล */
export function transitionBlocker(from: MissionState, to: MissionState, ctx: { mode: 'questions' | 'read'; activeQuestions: number; note?: string }): string | null {
  if (!TRANSITIONS[from].includes(to)) return `เปลี่ยนจาก ${STATE_LABEL[from]} เป็น ${STATE_LABEL[to]} โดยตรงไม่ได้`;
  if (to === 'approved' || to === 'published') {
    const b = publishBlocker(ctx.mode, ctx.activeQuestions);
    if (b) return b;
  }
  if (from === 'in_review' && to === 'draft' && !(ctx.note ?? '').trim()) return 'ต้องระบุเหตุผลที่ส่งกลับให้แก้ไข';
  return null;
}

type MissionRow = { id: number; slug: string; status: string; check_mode: 'questions' | 'read'; active: number };
const loadMissionRow = (db: D1Database, id: number) =>
  db.prepare(`SELECT id, slug, status, check_mode, (SELECT COUNT(*) FROM lms_check_questions q WHERE q.mission_id = lms_missions.id AND q.is_active = 1) active FROM lms_missions WHERE id = ?`).bind(id).first<MissionRow>();

export type StatusResult = { ok: true; from: MissionState; to: MissionState } | { ok: false; status: number; error: string };

/** เปลี่ยนสถานะภารกิจตาม workflow — UPDATE มีเงื่อนไข from เดิม (กดซ้ำ/พร้อมกันแล้วสำเร็จครั้งเดียว) พร้อมบันทึก log */
export async function changeMissionStatus(db: D1Database, missionId: number, to: unknown, actor: string, note = ''): Promise<StatusResult> {
  if (!isState(to)) return { ok: false, status: 400, error: `to ต้องเป็น ${MISSION_STATES.join(' / ')}` };
  const m = await loadMissionRow(db, missionId);
  if (!m) return { ok: false, status: 404, error: 'ไม่พบภารกิจ' };
  const from = isState(m.status) ? m.status : 'draft';
  const blocked = transitionBlocker(from, to, { mode: m.check_mode, activeQuestions: m.active, note });
  if (blocked) return { ok: false, status: 409, error: blocked };
  const n = note.trim().slice(0, 500) || null;
  const set = to === 'in_review' ? `reviewed_by = ?, reviewed_at = datetime('now'), review_note = NULL, approved_by = NULL, approved_at = NULL`
    : to === 'approved' ? `approved_by = ?, approved_at = datetime('now'), review_note = ?`
    : to === 'draft' ? `reviewed_by = ?, reviewed_at = datetime('now'), review_note = ?, approved_by = NULL, approved_at = NULL`
    : `review_note = review_note, updated_by = updated_by`;
  const bind: unknown[] = to === 'in_review' ? [actor] : to === 'approved' ? [actor, n] : to === 'draft' ? [actor, n] : [];
  const [upd] = await db.batch([
    db.prepare(`UPDATE lms_missions SET status = ?, ${set}, updated_at = datetime('now') WHERE id = ? AND status = ?`).bind(to, ...bind, missionId, m.status),
    // เขียน log เฉพาะเมื่อ UPDATE ก่อนหน้าแก้แถวได้จริง (changes() > 0) — คำขอที่แพ้การแข่งไม่สร้าง log ซ้ำ
    db.prepare(`INSERT INTO lms_content_log (mission_id, mission_slug, action, from_status, to_status, actor, note)
      SELECT id, slug, 'status', ?, ?, ?, ? FROM lms_missions WHERE id = ? AND changes() > 0`).bind(from, to, actor, n, missionId),
  ]);
  if (!(upd.meta?.changes)) return { ok: false, status: 409, error: 'สถานะภารกิจเพิ่งถูกเปลี่ยนโดยผู้อื่น โหลดหน้าใหม่แล้วลองอีกครั้ง' };
  return { ok: true, from, to };
}

export type EditGuard = { ok: true; demoted: boolean } | { ok: false; status: number; error: string; needs_confirm?: boolean };
/**
 * ก่อนแก้เนื้อหาภารกิจ/โจทย์: เผยแพร่แล้วต้องยืนยันเขียนทับ (confirm) · รอตรวจ/อนุมัติแล้ว แก้แล้วต้องกลับเป็น draft เพื่อตรวจใหม่
 * เรียกก่อนบันทึกจริง — คืน demoted=true เมื่อสถานะถูกลดเป็น draft (บันทึก log แล้ว)
 */
export async function guardContentEdit(db: D1Database, missionId: number, confirm: boolean, actor: string): Promise<EditGuard> {
  const m = await loadMissionRow(db, missionId);
  if (!m) return { ok: false, status: 404, error: 'ไม่พบภารกิจ' };
  if (m.status === 'published' && !confirm) {
    return { ok: false, status: 409, needs_confirm: true, error: 'ภารกิจนี้เผยแพร่อยู่ — การแก้ไขจะมีผลกับผู้เรียนทันที ยืนยันเขียนทับเนื้อหาที่เผยแพร่แล้ว (confirm_overwrite)' };
  }
  if (m.status === 'in_review' || m.status === 'approved') {
    await db.batch([
      db.prepare(`UPDATE lms_missions SET status = 'draft', approved_by = NULL, approved_at = NULL, review_note = 'แก้ไขหลังส่งตรวจ — ต้องตรวจใหม่', updated_at = datetime('now') WHERE id = ? AND status = ?`).bind(missionId, m.status),
      db.prepare(`INSERT INTO lms_content_log (mission_id, mission_slug, action, from_status, to_status, actor, note)
        SELECT ?, ?, 'demote', ?, 'draft', ?, 'แก้ไขเนื้อหาหลังส่งตรวจ/อนุมัติ' WHERE changes() > 0`).bind(missionId, m.slug, m.status, actor),
    ]);
    return { ok: true, demoted: true };
  }
  return { ok: true, demoted: false };
}

// ---------- ส่งออก / นำเข้า ----------
export const CONTENT_FORMAT = 'bs4u-lms-content';
export const CONTENT_VERSION = 1;
const MAX_IMPORT_STATEMENTS = 900;

type Row = Record<string, unknown>;
const j = (s: unknown, fallback: unknown) => { try { return JSON.parse(String(s ?? '')); } catch { return fallback; } };

/** ส่งออกทั้งหลักสูตร (ด่าน ภารกิจ โจทย์ — รวมเฉลย) เป็น JSON ที่นำเข้ากลับได้ · status ใส่เพื่ออ่านอย่างเดียว */
export async function exportCourse(db: D1Database, courseId: number): Promise<Row | null> {
  const course = await db.prepare(`SELECT * FROM lms_courses WHERE id = ?`).bind(courseId).first<Row>();
  if (!course) return null;
  const [lv, ms, qs] = await db.batch([
    db.prepare(`SELECT * FROM lms_levels WHERE course_id = ? ORDER BY order_index`).bind(courseId),
    db.prepare(`SELECT * FROM lms_missions WHERE course_id = ? ORDER BY level_id, order_index`).bind(courseId),
    db.prepare(`SELECT q.* FROM lms_check_questions q JOIN lms_missions m ON m.id = q.mission_id WHERE m.course_id = ? ORDER BY q.mission_id, q.position, q.rowid`).bind(courseId),
  ]);
  const missions = ms.results as Row[], questions = qs.results as unknown as QuestionRow[];
  return {
    format: CONTENT_FORMAT, version: CONTENT_VERSION, exported_at: new Date().toISOString(),
    course: { slug: course.slug, title: course.title, board: course.board, summary: course.summary, description_md: course.description_md, kind: course.kind, products: j(course.products_json, []), seo_title: course.seo_title ?? null, seo_description: course.seo_description ?? null, objectives: textList(course.objectives_json as string), prerequisites: textList(course.prerequisites_json as string), completion_xp: course.completion_xp, completion_coins: course.completion_coins },
    levels: (lv.results as Row[]).map((l) => ({
      order_index: l.order_index, title: l.title, summary: l.summary, is_free: l.is_free === 1, difficulty: l.difficulty ?? null, objectives: textList(l.objectives_json as string), completion_criteria: l.completion_criteria ?? null,
      missions: missions.filter((m) => m.level_id === l.id).map((m) => ({
        order_index: m.order_index, slug: m.slug, title: m.title, summary: m.summary, body_md: m.body_md, kit: j(m.kit_json, []),
        check_mode: m.check_mode, read_prompt: m.check_mode === 'read' ? (j(m.check_json, {}) as Row).question ?? null : null,
        xp: m.xp, coins: m.coins, minutes: m.minutes, seo_title: m.seo_title, seo_description: m.seo_description,
        faq: j(m.faq_json, []), links: j(m.links_json, []), tags: m.tags, difficulty: m.difficulty ?? null, software: textList(m.software_json as string), status: m.status,
        questions: m.check_mode === 'read' ? [] : questions.filter((q) => q.mission_id === m.id).map((q) => ({
          type: q.type, question: q.question, ...(j(q.spec_json, {}) as Row), explanation: q.explanation, difficulty: q.difficulty, learning_objective: q.learning_objective, is_active: q.is_active === 1,
        })),
      })),
    })),
  };
}

export type ImportReport = {
  ok: boolean; errors: string[]; warnings: string[]; needs_confirm: boolean;
  totals: { levels: number; missions_create: number; missions_update: number; questions_create: number; questions_update: number; coins_total: number };
  missions: { slug: string; action: 'create' | 'update'; from_status: string | null; questions_create: number; questions_update: number }[];
};

/**
 * ตรวจไฟล์นำเข้าทั้งหมดก่อนแตะข้อมูล (dry-run) และเตรียมคำสั่งบันทึกเป็น batch เดียว (atomic)
 * นำเข้าแล้วทุกภารกิจเป็น draft (ต้องผ่าน workflow ตรวจ/อนุมัติใหม่) · ภารกิจที่เผยแพร่อยู่ต้องมี confirm · ไม่ลบอะไรที่ไม่อยู่ในไฟล์
 */
export async function planImport(db: D1Database, data: unknown, actor: string): Promise<{ report: ImportReport; statements: D1PreparedStatement[] }> {
  const report: ImportReport = { ok: false, errors: [], warnings: [], needs_confirm: false, totals: { levels: 0, missions_create: 0, missions_update: 0, questions_create: 0, questions_update: 0, coins_total: 0 }, missions: [] };
  const fail = (e: string) => { if (report.errors.length < 25) report.errors.push(e); };
  const d = data as Row;
  if (!d || typeof d !== 'object' || d.format !== CONTENT_FORMAT) { fail(`ไม่ใช่ไฟล์ ${CONTENT_FORMAT}`); return { report, statements: [] }; }
  if (d.version !== CONTENT_VERSION) { fail(`รองรับ version ${CONTENT_VERSION} เท่านั้น`); return { report, statements: [] }; }
  const c = d.course as Row | undefined;
  const courseSlug = c && typeof c.slug === 'string' ? c.slug : '';
  if (!SLUG.test(courseSlug)) { fail('course.slug ไม่ถูกต้อง'); return { report, statements: [] }; }
  if (!Array.isArray(d.levels) || !d.levels.length || d.levels.length > 20) { fail('levels ต้องเป็น array 1–20 ด่าน'); return { report, statements: [] }; }

  const existingCourse = await db.prepare(`SELECT id, completion_coins FROM lms_courses WHERE slug = ?`).bind(courseSlug).first<{ id: number; completion_coins: number }>();
  const existing = existingCourse
    ? (await db.prepare(`SELECT m.id, m.slug, m.status, m.coins, m.order_index, l.order_index level_order FROM lms_missions m JOIN lms_levels l ON l.id = m.level_id WHERE m.course_id = ?`).bind(existingCourse.id).all<{ id: number; slug: string; status: string; coins: number; order_index: number; level_order: number }>()).results
    : [];
  const stmts: D1PreparedStatement[] = [];
  const courseId = `(SELECT id FROM lms_courses WHERE slug = ${'?'})`;
  let completionCoins = existingCourse?.completion_coins ?? 45;

  if (!existingCourse) {
    const title = c && typeof c.title === 'string' ? c.title.trim() : '', board = c && typeof c.board === 'string' ? c.board.trim() : '';
    const products = productList(c?.products);
    const kind = c?.kind === 'open' ? 'open' : 'product';
    const xp = int(c as Body, 'completion_xp', 0, 10000, 200);
    const cc = kind === 'open' ? 0 : int(c as Body, 'completion_coins', 0, COURSE_COIN_BUDGET, 45);
    if (!title || !board) fail('หลักสูตรใหม่ต้องมี course.title และ course.board');
    if (products === null) fail('course.products ไม่ถูกต้อง');
    if (xp === null || cc === null) fail('course.completion_xp / completion_coins ไม่ถูกต้อง');
    if (!report.errors.length) {
      completionCoins = cc ?? 45;
      const obj = parseTextList((c as Body).objectives), pre = parseTextList((c as Body).prerequisites);
      if (obj === null || pre === null) fail('course.objectives / prerequisites ไม่ถูกต้อง');
      stmts.push(db.prepare(`INSERT INTO lms_courses (slug, title, board, summary, description_md, products_json, completion_xp, completion_coins, status, kind, seo_title, seo_description, objectives_json, prerequisites_json) VALUES (?,?,?,?,?,?,?,?, 'draft', ?,?,?,?,?)`)
        .bind(courseSlug, title, board, optStr(c as Body, 'summary'), optStr(c as Body, 'description_md'), products, xp, completionCoins, kind,
          optStr(c as Body, 'seo_title'), optStr(c as Body, 'seo_description'), obj?.length ? JSON.stringify(obj) : null, pre?.length ? JSON.stringify(pre) : null));
      report.warnings.push('หลักสูตรนี้ยังไม่มี — จะสร้างใหม่เป็น draft');
    }
  }

  const importedSlugs = new Set<string>();
  const finalOrder = new Map<string, string>();   // `${levelOrder}:${missionOrder}` → slug
  const levelOrders = new Set<number>();
  let questionStatements = 0;
  type Plan = { levelOrder: number; f: MissionFields; qs: { built: Extract<ReturnType<typeof buildQuestion>, { ok: true }>; b: Body; position: number }[] };
  const plans: Plan[] = [];

  for (const [li, rawLevel] of (d.levels as unknown[]).entries()) {
    const lv = rawLevel as Row;
    const lo = lv && typeof lv === 'object' ? int(lv, 'order_index', 1, 999) : null;
    const lt = lv && typeof lv === 'object' ? str(lv, 'title') : '';
    if (!lo || !lt) { fail(`ด่านที่ ${li + 1}: ต้องมี order_index และ title`); continue; }
    if (levelOrders.has(lo)) { fail(`ด่าน order_index ${lo} ซ้ำในไฟล์`); continue; }
    levelOrders.add(lo);
    const lvObj = parseTextList(lv.objectives);
    const lvDiff = str(lv, 'difficulty');
    if (lvObj === null) { fail(`ด่าน ${lo}: objectives ไม่ถูกต้อง`); continue; }
    if (lvDiff && !normDifficulty(lvDiff)) { fail(`ด่าน ${lo}: difficulty ไม่ถูกต้อง`); continue; }
    if (str(lv, 'completion_criteria').length > 500) { fail(`ด่าน ${lo}: completion_criteria ยาวเกิน 500`); continue; }
    stmts.push(db.prepare(`INSERT INTO lms_levels (course_id, order_index, title, summary, is_free, difficulty, objectives_json, completion_criteria) VALUES (${courseId}, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(course_id, order_index) DO UPDATE SET title = excluded.title, summary = excluded.summary, is_free = excluded.is_free, difficulty = excluded.difficulty, objectives_json = excluded.objectives_json, completion_criteria = excluded.completion_criteria`)
      .bind(courseSlug, lo, lt, optStr(lv, 'summary'), lv.is_free === true || lv.is_free === 1 ? 1 : 0, normDifficulty(lvDiff), lvObj.length ? JSON.stringify(lvObj) : null, optStr(lv, 'completion_criteria')));
    report.totals.levels++;
    if (!Array.isArray(lv.missions)) { fail(`ด่าน ${lo}: missions ต้องเป็น array`); continue; }
    for (const rawM of lv.missions as unknown[]) {
      const m = rawM as Row;
      const label = `ภารกิจ "${m && typeof m.slug === 'string' ? m.slug : '?'}"`;
      if (!m || typeof m !== 'object') { fail('missions มีรายการที่ไม่ใช่ object'); continue; }
      const val = validateMission({ ...m, kit_json: m.kit, faq_json: m.faq, links_json: m.links });
      if (!val.ok) { fail(`${label}: ${val.error}`); continue; }
      const f = val.v;
      if (importedSlugs.has(f.slug)) { fail(`${label}: slug ซ้ำในไฟล์`); continue; }
      importedSlugs.add(f.slug);
      const key = `${lo}:${f.order_index}`;
      if (finalOrder.has(key)) { fail(`${label}: ลำดับ ${f.order_index} ในด่าน ${lo} ซ้ำกับ "${finalOrder.get(key)}"`); continue; }
      finalOrder.set(key, f.slug);
      const qsIn = Array.isArray(m.questions) ? (m.questions as Body[]) : [];
      if (f.check_mode === 'read' && qsIn.length) fail(`${label}: โหมดอ่านจบไม่มีโจทย์ได้`);
      if (qsIn.length > MAX_QUESTIONS_PER_MISSION) fail(`${label}: โจทย์เกิน ${MAX_QUESTIONS_PER_MISSION} ข้อ`);
      const seen = new Set<string>(); const qs: Plan['qs'] = [];
      qsIn.forEach((qb, i) => {
        const built = buildQuestion(qb ?? {});
        if (!built.ok) { fail(`${label} โจทย์ข้อ ${i + 1}: ${built.error}`); return; }
        if (seen.has(built.question)) { fail(`${label} โจทย์ข้อ ${i + 1}: ข้อความซ้ำในภารกิจเดียวกัน`); return; }
        seen.add(built.question);
        const diff = str(qb, 'difficulty') || 'medium';
        if (!(DIFFICULTIES as readonly string[]).includes(diff)) { fail(`${label} โจทย์ข้อ ${i + 1}: difficulty ไม่ถูกต้อง`); return; }
        if (str(qb, 'explanation').length > 2000 || str(qb, 'learning_objective').length > 500) { fail(`${label} โจทย์ข้อ ${i + 1}: explanation/learning_objective ยาวเกิน`); return; }
        qs.push({ built, b: { ...qb, difficulty: diff }, position: i });
      });
      plans.push({ levelOrder: lo, f, qs });
    }
  }

  // ลำดับสุดท้ายต้องไม่ชนกับภารกิจเดิมที่ไม่ได้อยู่ในไฟล์ · งบเหรียญรวม ≤ 300
  let coins = completionCoins;
  for (const e of existing) {
    if (importedSlugs.has(e.slug)) continue;
    coins += e.coins;
    const key = `${e.level_order}:${e.order_index}`;
    if (finalOrder.has(key)) fail(`ลำดับ ${e.order_index} ในด่าน ${e.level_order} ชนกับภารกิจเดิม "${e.slug}" ที่ไม่ได้อยู่ในไฟล์`);
  }
  for (const p of plans) coins += p.f.coins;
  report.totals.coins_total = coins;
  if (coins > COURSE_COIN_BUDGET) fail(`เหรียญรวมของหลักสูตรจะเป็น ${coins} เกินงบ ${COURSE_COIN_BUDGET}`);
  if (report.errors.length) return { report, statements: [] };

  const byId = new Map(existing.map((e) => [e.slug, e]));
  const existingQs = existingCourse && plans.some((p) => byId.has(p.f.slug))
    ? (await db.prepare(`SELECT q.mission_id, q.question FROM lms_check_questions q JOIN lms_missions m ON m.id = q.mission_id WHERE m.course_id = ?`).bind(existingCourse.id).all<{ mission_id: number; question: string }>()).results
    : [];
  const lvId = `(SELECT id FROM lms_levels WHERE course_id = ${courseId} AND order_index = ?)`;
  const mId = `(SELECT id FROM lms_missions WHERE course_id = ${courseId} AND slug = ?)`;

  // ขั้นที่ 1: ย้ายลำดับของภารกิจเดิมที่อยู่ในไฟล์ไปค่าชั่วคราว (กัน UNIQUE ชนตอนสลับลำดับ)
  for (const p of plans) { const e = byId.get(p.f.slug); if (e) stmts.push(db.prepare(`UPDATE lms_missions SET order_index = -id WHERE id = ?`).bind(e.id)); }
  for (const p of plans) {
    const e = byId.get(p.f.slug); const f = p.f;
    const row = { slug: f.slug, action: (e ? 'update' : 'create') as 'create' | 'update', from_status: e?.status ?? null, questions_create: 0, questions_update: 0 };
    if (e) {
      if (e.status === 'published') report.needs_confirm = true;
      if (e.status !== 'draft') report.warnings.push(`"${f.slug}" สถานะ ${e.status} → จะกลับเป็น draft และต้องผ่านการตรวจ/อนุมัติใหม่`);
      stmts.push(db.prepare(`UPDATE lms_missions SET level_id = ${lvId}, order_index = ?, title = ?, summary = ?, body_md = ?, kit_json = ?, check_json = COALESCE(?, check_json), check_mode = ?, xp = ?, coins = ?, minutes = ?,
        seo_title = ?, seo_description = ?, faq_json = ?, links_json = ?, tags = ?, difficulty = ?, software_json = ?, status = 'draft', approved_by = NULL, approved_at = NULL, review_note = NULL, updated_by = ?, updated_at = datetime('now') WHERE id = ?`)
        .bind(courseSlug, p.levelOrder, f.order_index, f.title, f.summary, f.body_md, f.kit_json, f.check_json, f.check_mode, f.xp, f.coins, f.minutes, f.seo_title, f.seo_description, f.faq_json, f.links_json, f.tags, f.difficulty, f.software_json, actor, e.id));
      report.totals.missions_update++;
    } else {
      stmts.push(db.prepare(`INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, check_mode, xp, coins, minutes, status, seo_title, seo_description, faq_json, links_json, tags, difficulty, software_json, updated_by)
        VALUES (${courseId}, ${lvId}, ?, ?, ?, ?, ?, ?, COALESCE(?, '{"type":"questions"}'), ?, ?, ?, ?, 'draft', ?, ?, ?, ?, ?, ?, ?, ?)`)
        .bind(courseSlug, courseSlug, p.levelOrder, f.order_index, f.slug, f.title, f.summary, f.body_md, f.kit_json, f.check_json, f.check_mode, f.xp, f.coins, f.minutes, f.seo_title, f.seo_description, f.faq_json, f.links_json, f.tags, f.difficulty, f.software_json, actor));
      report.totals.missions_create++;
    }
    for (const q of p.qs) {
      const have = e && existingQs.some((x) => x.mission_id === e.id && x.question === q.built.question);
      const exp = optStr(q.b, 'explanation'), obj = optStr(q.b, 'learning_objective'), active = q.b.is_active === false || q.b.is_active === 0 ? 0 : 1;
      if (have) {
        stmts.push(db.prepare(`UPDATE lms_check_questions SET type = ?, spec_json = ?, explanation = ?, difficulty = ?, learning_objective = ?, is_active = ?, position = ?, updated_at = datetime('now') WHERE mission_id = ? AND question = ?`)
          .bind(q.built.type, q.built.spec_json, exp, q.b.difficulty, obj, active, q.position, e!.id, q.built.question));
        row.questions_update++; report.totals.questions_update++;
      } else {
        stmts.push(db.prepare(`INSERT INTO lms_check_questions (id, mission_id, position, type, question, spec_json, explanation, difficulty, learning_objective, is_active)
          VALUES ('q' || ${mId} || '-' || ?, ${mId}, ?, ?, ?, ?, ?, ?, ?, ?)`)
          .bind(courseSlug, f.slug, crypto.randomUUID().slice(0, 8), courseSlug, f.slug, q.position, q.built.type, q.built.question, q.built.spec_json, exp, q.b.difficulty, obj, active));
        row.questions_create++; report.totals.questions_create++;
      }
      questionStatements++;
    }
    stmts.push(db.prepare(`INSERT INTO lms_content_log (mission_id, mission_slug, action, from_status, to_status, actor, note) VALUES (${mId}, ?, 'import', ?, 'draft', ?, ?)`)
      .bind(courseSlug, f.slug, f.slug, e?.status ?? null, actor, e ? 'นำเข้า (อัปเดต)' : 'นำเข้า (สร้างใหม่)'));
    report.missions.push(row);
  }
  if (stmts.length > MAX_IMPORT_STATEMENTS) { fail(`ไฟล์ใหญ่เกินไป (${stmts.length} คำสั่ง > ${MAX_IMPORT_STATEMENTS}) — แบ่งนำเข้าเป็นหลายไฟล์`); return { report, statements: [] }; }
  void questionStatements;
  report.ok = true;
  return { report, statements: stmts };
}
