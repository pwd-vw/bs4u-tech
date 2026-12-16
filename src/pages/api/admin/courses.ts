import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getSessionUser, isCmsAdmin, unauthorized, json, jsonError, d1ErrorResponse } from '../../../lib/adminAuth';
import { renderArticle } from '../../../lib/content';
import { archiveExperimentProgress, COURSE_COIN_BUDGET, parseCheckSpec, planCoins } from '../../../lib/courses';

export const prerender = false;

// แอดมินหลักสูตร (LMS) — GET ทั้งหมด · POST {entity: course|level|mission|grant|tester|coin_plan, ...} สร้าง/แก้
// DELETE ?entity=&id= (grant/tester: id=course_id&email=) · งบเหรียญต่อหลักสูตร (ภารกิจทั้งหมด + โบนัสจบ) ≤ COURSE_COIN_BUDGET
const SLUG = /^[a-z0-9]+(?:-[a-z0-9]+)*$/;
const COURSE_STATUS = ['draft', 'experiment', 'coming_soon', 'published'];
const MISSION_STATUS = ['draft', 'published'];
type Body = Record<string, unknown>;
const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const requireCmsAdmin = async (request: Request) => {
  const u = await getSessionUser(request, env);
  return u && isCmsAdmin(u) ? u : null;
};

const str = (b: Body, k: string) => (typeof b[k] === 'string' ? (b[k] as string).trim() : '');
const optStr = (b: Body, k: string) => str(b, k) || null;
const int = (b: Body, k: string, min: number, max: number, def?: number): number | null => {
  const v = b[k] === undefined || b[k] === '' || b[k] === null ? def : Number(b[k]);
  return v !== undefined && Number.isInteger(v) && v >= min && v <= max ? v : null;
};
/** [{label, url https}] สูงสุด 6 ลิงก์ */
function linkList(raw: unknown): string | null {
  if (raw === undefined || raw === null || raw === '') return '[]';
  let v: unknown;
  try { v = typeof raw === 'string' ? JSON.parse(raw) : raw; } catch { return null; }
  if (!Array.isArray(v) || v.length > 6) return null;
  const ok = v.every((l) => l && typeof l === 'object' && typeof l.label === 'string' && l.label.trim() && typeof l.url === 'string' && /^https:\/\/[^\s"'<>]+$/.test(l.url));
  return ok ? JSON.stringify(v.map((l) => ({ label: l.label.trim().slice(0, 60), url: l.url }))) : null;
}
/** [{q, a}] สูงสุด 20 ข้อ (ใช้สร้าง FAQ + JSON-LD) */
function faqList(raw: unknown): string | null | false {
  if (raw === undefined || raw === null || raw === '') return null;
  let v: unknown;
  try { v = typeof raw === 'string' ? JSON.parse(raw) : raw; } catch { return false; }
  if (!Array.isArray(v) || v.length > 20 || !v.every((f) => f && typeof f.q === 'string' && typeof f.a === 'string')) return false;
  return JSON.stringify(v);
}
const id = (b: Body) => (b.id === undefined || b.id === null || b.id === '' ? null : int(b, 'id', 1, 1e9));

/** รายการสินค้า [{name, slug, sku?}] — ใช้ทั้ง products_json และ kit_json */
function productList(raw: unknown): string | null {
  if (raw === undefined || raw === null || raw === '') return '[]';
  let v: unknown;
  try {
    v = typeof raw === 'string' ? JSON.parse(raw) : raw;
  } catch {
    return null;
  }
  if (!Array.isArray(v) || v.length > 50) return null;
  const ok = v.every(
    (p) => p && typeof p === 'object' && typeof p.name === 'string' && p.name.trim() && typeof p.slug === 'string' && SLUG.test(p.slug) &&
      (p.sku === undefined || typeof p.sku === 'string')
  );
  return ok ? JSON.stringify(v.map((p) => ({ ...(p.sku ? { sku: p.sku } : {}), name: p.name.trim(), slug: p.slug }))) : null;
}

export const GET: APIRoute = async ({ request }) => {
  if (!(await requireCmsAdmin(request))) return unauthorized();
  const [c, l, m, p, g, t, a] = await env.DB.batch([
    env.DB.prepare(`SELECT * FROM lms_courses ORDER BY sort_order, id`),
    env.DB.prepare(`SELECT * FROM lms_levels ORDER BY course_id, order_index`),
    env.DB.prepare(`SELECT * FROM lms_missions ORDER BY course_id, level_id, order_index`),
    env.DB.prepare(`SELECT mission_id, COUNT(*) learners, SUM(status = 'passed') passed, SUM(attempts) attempts, SUM(mode = 'experiment') testers FROM lms_progress GROUP BY mission_id`),
    env.DB.prepare(`SELECT * FROM lms_grants ORDER BY created_at DESC LIMIT 1000`),
    env.DB.prepare(`SELECT * FROM lms_testers ORDER BY created_at DESC LIMIT 1000`),
    env.DB.prepare(`SELECT mission_id, COUNT(*) learners, SUM(status = 'passed') passed, SUM(attempts) attempts FROM lms_progress_archive GROUP BY mission_id`),
  ]);
  return json({ courses: c.results, levels: l.results, missions: m.results, stats: p.results, grants: g.results, testers: t.results, archive: a.results, budget: COURSE_COIN_BUDGET });
};

export const POST: APIRoute = async ({ request }) => {
  const admin = await requireCmsAdmin(request);
  if (!admin) return unauthorized();
  const b = (await request.json().catch(() => null)) as Body | null;
  if (!b || typeof b !== 'object') return jsonError('ข้อมูลไม่ถูกต้อง');
  const rowId = id(b);
  if (b.id !== undefined && b.id !== null && b.id !== '' && rowId === null) return jsonError('id ไม่ถูกต้อง');
  const db = env.DB;
  try {
    if (b.entity === 'course') {
      const slug = str(b, 'slug'), title = str(b, 'title'), board = str(b, 'board'), status = str(b, 'status') || 'draft';
      const products = productList(b.products_json);
      const coins = int(b, 'completion_coins', 0, COURSE_COIN_BUDGET, 45), xp = int(b, 'completion_xp', 0, 10000, 200), sort = int(b, 'sort_order', 0, 9999, 0);
      const rateRaw = b.experiment_coin_rate === undefined || b.experiment_coin_rate === '' || b.experiment_coin_rate === null ? 0.2 : Number(b.experiment_coin_rate);
      const rate = Number.isFinite(rateRaw) && rateRaw >= 0 && rateRaw <= 1 ? Math.round(rateRaw * 100) / 100 : null;
      if (!SLUG.test(slug) || !title || !board) return jsonError('ต้องมี slug (a-z 0-9 -), title และ board');
      if (!COURSE_STATUS.includes(status)) return jsonError('status ต้องเป็น draft / coming_soon / published');
      if (products === null) return jsonError('products_json ต้องเป็น [{"name":"…","slug":"…","sku":"…"}]');
      if (coins === null || xp === null || sort === null) return jsonError(`ตัวเลขไม่ถูกต้อง (เหรียญจบหลักสูตร 0–${COURSE_COIN_BUDGET})`);
      if (rate === null) return jsonError('อัตราเหรียญช่วงทดลองต้องอยู่ระหว่าง 0 ถึง 1 (เช่น 0.2 = 20%)');
      const kind = str(b, 'kind') || 'product';
      if (!['product', 'open'].includes(kind)) return jsonError('kind ต้องเป็น product / open');
      const vals = [slug, title, board, optStr(b, 'summary'), optStr(b, 'description_md'), optStr(b, 'cover_url'), products, kind === 'open' ? 0 : coins, xp, sort, status, rate, kind];
      if (rowId) {
        const old = await db.prepare(`SELECT status, (SELECT COALESCE(SUM(coins),0) FROM lms_missions WHERE course_id = ?1) mission_coins FROM lms_courses WHERE id = ?1`).bind(rowId).first<{ status: string; mission_coins: number }>();
        if (!old) return jsonError('ไม่พบหลักสูตร', 404);
        if (old.mission_coins + coins > COURSE_COIN_BUDGET) return jsonError(`เหรียญรวมเกินงบ ${COURSE_COIN_BUDGET} (ภารกิจ ${old.mission_coins} + โบนัสจบ ${coins}) — กด "คำนวณเหรียญอัตโนมัติ"`);
        const stmts = [db.prepare(`UPDATE lms_courses SET slug=?, title=?, board=?, summary=?, description_md=?, cover_url=?, products_json=?, completion_coins=?, completion_xp=?, sort_order=?, status=?, experiment_coin_rate=?, kind=?, updated_at=datetime('now') WHERE id=?`).bind(...vals, rowId)];
        // เผยแพร่จริง: ความคืบหน้าช่วงทดลอง/ดูตัวอย่างย้ายไปเป็นประวัติ ผู้ทดสอบเริ่มเรียนจริงใหม่และได้เหรียญจริงได้ 1 ครั้ง
        if (status === 'published' && old.status !== 'published') stmts.push(...archiveExperimentProgress(db, rowId));
        await db.batch(stmts);
        return json({ id: rowId });
      }
      const r = await db.prepare(`INSERT INTO lms_courses (slug, title, board, summary, description_md, cover_url, products_json, completion_coins, completion_xp, sort_order, status, experiment_coin_rate, kind) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)`).bind(...vals).run();
      return json({ id: r.meta.last_row_id }, 201);
    }

    if (b.entity === 'level') {
      const courseId = int(b, 'course_id', 1, 1e9), order = int(b, 'order_index', 1, 999), title = str(b, 'title');
      if (!courseId || !order || !title) return jsonError('ต้องมี course_id, order_index และ title');
      const vals = [courseId, order, title, optStr(b, 'summary'), b.is_free === true || b.is_free === 1 || b.is_free === '1' ? 1 : 0];
      if (rowId) {
        await db.prepare(`UPDATE lms_levels SET course_id=?, order_index=?, title=?, summary=?, is_free=? WHERE id=?`).bind(...vals, rowId).run();
        return json({ id: rowId });
      }
      const r = await db.prepare(`INSERT INTO lms_levels (course_id, order_index, title, summary, is_free) VALUES (?,?,?,?,?)`).bind(...vals).run();
      return json({ id: r.meta.last_row_id }, 201);
    }

    if (b.entity === 'mission') {
      const levelId = int(b, 'level_id', 1, 1e9), order = int(b, 'order_index', 1, 999);
      const slug = str(b, 'slug'), title = str(b, 'title'), body = typeof b.body_md === 'string' ? b.body_md : '';
      const status = str(b, 'status') || 'draft';
      const xp = int(b, 'xp', 0, 1000, 10), coins = int(b, 'coins', 0, COURSE_COIN_BUDGET, 5), minutes = b.minutes === '' || b.minutes == null ? null : int(b, 'minutes', 1, 600);
      const kit = productList(b.kit_json);
      const checkRaw = typeof b.check_json === 'string' ? b.check_json : JSON.stringify(b.check_json ?? null);
      if (!levelId || !order || !SLUG.test(slug) || !title || !body.trim()) return jsonError('ต้องมี level_id, order_index, slug (a-z 0-9 -), title และ body_md');
      if (!MISSION_STATUS.includes(status)) return jsonError('status ต้องเป็น draft / published');
      if (xp === null || coins === null || (b.minutes !== '' && b.minutes != null && minutes === null)) return jsonError(`ตัวเลขไม่ถูกต้อง (เหรียญต่อภารกิจ 0–${COURSE_COIN_BUDGET})`);
      if (kit === null) return jsonError('kit_json ต้องเป็น [{"name":"…","slug":"…"}]');
      if (!parseCheckSpec(checkRaw)) return jsonError('check_json ไม่ถูกต้อง — ดูตัวอย่างในหน้าแอดมิน (คลังคำถามต้องมี 1–100 ข้อ ไม่ซ้ำกัน และไม่ใช้แบบ read)');
      const links = linkList(b.links_json);
      if (links === null) return jsonError('ลิงก์ต้องเป็น [{"label":"…","url":"https://…"}] ไม่เกิน 6 รายการ');
      const faq = faqList(b.faq_json);
      if (faq === false) return jsonError('FAQ ต้องเป็น [{"q":"คำถาม","a":"คำตอบ"}]');
      const level = await db.prepare(`SELECT course_id FROM lms_levels WHERE id = ?`).bind(levelId).first<{ course_id: number }>();
      if (!level) return jsonError('ไม่พบด่าน (level_id)');
      const budget = await db
        .prepare(`SELECT (SELECT COALESCE(SUM(coins),0) FROM lms_missions WHERE course_id = ?1 AND id != ?2) others, (SELECT completion_coins FROM lms_courses WHERE id = ?1) completion`)
        .bind(level.course_id, rowId ?? 0)
        .first<{ others: number; completion: number }>();
      const total = (budget?.others ?? 0) + (budget?.completion ?? 0) + coins;
      if (total > COURSE_COIN_BUDGET) return jsonError(`เหรียญรวมของหลักสูตรจะเป็น ${total} เกินงบ ${COURSE_COIN_BUDGET} — ลดเหรียญ หรือกด "คำนวณเหรียญอัตโนมัติ"`);
      const vals = [level.course_id, levelId, order, slug, title, optStr(b, 'summary'), body, kit, checkRaw, xp, coins, minutes, status,
        optStr(b, 'seo_title'), optStr(b, 'seo_description'), faq, links, optStr(b, 'tags')];
      if (rowId) {
        await db.prepare(`UPDATE lms_missions SET course_id=?, level_id=?, order_index=?, slug=?, title=?, summary=?, body_md=?, kit_json=?, check_json=?, xp=?, coins=?, minutes=?, status=?, seo_title=?, seo_description=?, faq_json=?, links_json=?, tags=?, updated_at=datetime('now') WHERE id=?`).bind(...vals, rowId).run();
        return json({ id: rowId });
      }
      const r = await db.prepare(`INSERT INTO lms_missions (course_id, level_id, order_index, slug, title, summary, body_md, kit_json, check_json, xp, coins, minutes, status, seo_title, seo_description, faq_json, links_json, tags) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)`).bind(...vals).run();
      return json({ id: r.meta.last_row_id }, 201);
    }
    if (b.entity === 'grant') {
      const courseId = int(b, 'course_id', 1, 1e9), email = str(b, 'email').toLowerCase(), note = str(b, 'note').slice(0, 200) || null;
      if (!courseId || !EMAIL.test(email) || email.length > 254) return jsonError('ต้องมี course_id และอีเมลที่ถูกต้อง');
      const r = await db
        .prepare(`INSERT INTO lms_grants (course_id, email, note, created_by) SELECT id, ?, ?, ? FROM lms_courses WHERE id = ? ON CONFLICT(course_id, email) DO UPDATE SET note = excluded.note`)
        .bind(email, note, admin.email, courseId)
        .run();
      if (!r.meta.changes) return jsonError('ไม่พบหลักสูตร (course_id)');
      return json({ course_id: courseId, email }, 201);
    }
    if (b.entity === 'tester') {
      const courseId = int(b, 'course_id', 1, 1e9), email = str(b, 'email').toLowerCase(), note = str(b, 'note').slice(0, 200) || null;
      if (!courseId || !EMAIL.test(email) || email.length > 254) return jsonError('ต้องมี course_id และอีเมลที่ถูกต้อง');
      const r = await db
        .prepare(`INSERT INTO lms_testers (course_id, email, note, created_by) SELECT id, ?, ?, ? FROM lms_courses WHERE id = ? ON CONFLICT(course_id, email) DO UPDATE SET note = excluded.note`)
        .bind(email, note, admin.email, courseId)
        .run();
      if (!r.meta.changes) return jsonError('ไม่พบหลักสูตร (course_id)');
      return json({ course_id: courseId, email }, 201);
    }

    // แสดงตัวอย่างเนื้อหา (Markdown → HTML ด้วยตัว render จริงของหน้าภารกิจ — HTML ดิบถูกตัดทิ้ง)
    if (b.entity === 'preview') {
      const md = typeof b.body_md === 'string' ? b.body_md.slice(0, 200_000) : '';
      return json({ html: renderArticle(md).html });
    }

    // คำนวณเหรียญตามสูตร (ด่าน ×2, บอส ×2, โบนัสจบ 15%) — apply: true จึงบันทึก
    if (b.entity === 'coin_plan') {
      const courseId = int(b, 'course_id', 1, 1e9);
      if (!courseId) return jsonError('ต้องมี course_id');
      const [lv, ms] = await db.batch([
        db.prepare(`SELECT id, order_index, title FROM lms_levels WHERE course_id = ?`).bind(courseId),
        db.prepare(`SELECT id, level_id, order_index, title, coins FROM lms_missions WHERE course_id = ?`).bind(courseId),
      ]);
      const levels = lv.results as { id: number; order_index: number; title: string }[];
      const missions = ms.results as { id: number; level_id: number; order_index: number; title: string; coins: number }[];
      if (!missions.length) return jsonError('หลักสูตรนี้ยังไม่มีภารกิจ');
      const plan = planCoins(levels, missions);
      const rows = missions.map((m) => ({ id: m.id, title: m.title, level: levels.find((l) => l.id === m.level_id)?.order_index ?? 0, order: m.order_index, old: m.coins, coins: plan.missions.get(m.id) ?? 0 }))
        .sort((x, y) => x.level - y.level || x.order - y.order);
      if (b.apply === true) {
        await db.batch([
          ...rows.map((r) => db.prepare(`UPDATE lms_missions SET coins = ?, updated_at = datetime('now') WHERE id = ?`).bind(r.coins, r.id)),
          db.prepare(`UPDATE lms_courses SET completion_coins = ?, updated_at = datetime('now') WHERE id = ?`).bind(plan.completion, courseId),
        ]);
      }
      return json({ applied: b.apply === true, completion: plan.completion, missions: rows, total: plan.completion + rows.reduce((t, r) => t + r.coins, 0) });
    }
    return jsonError('entity ต้องเป็น course / level / mission / grant / tester / coin_plan');
  } catch (err) {
    return d1ErrorResponse(err);
  }
};

// ลบได้เฉพาะรายการที่ยังไม่มีผู้เรียนทำ — ถ้ามีแล้วให้เปลี่ยนเป็น draft แทน (เก็บประวัติผู้เรียนไว้)
export const DELETE: APIRoute = async ({ request }) => {
  if (!(await requireCmsAdmin(request))) return unauthorized();
  const u = new URL(request.url);
  const entity = u.searchParams.get('entity');
  const rowId = Number(u.searchParams.get('id'));
  if (!Number.isInteger(rowId) || rowId < 1) return jsonError('Missing id');
  if (entity === 'grant' || entity === 'tester') {
    const email = (u.searchParams.get('email') ?? '').trim().toLowerCase();
    if (!email) return jsonError('Missing email');
    await env.DB.prepare(`DELETE FROM ${entity === 'grant' ? 'lms_grants' : 'lms_testers'} WHERE course_id = ? AND email = ?`).bind(rowId, email).run();
    return new Response(null, { status: 204 });
  }
  const where = { course: 'm.course_id = ?', level: 'm.level_id = ?', mission: 'm.id = ?' }[entity ?? ''];
  if (!where) return jsonError('entity ต้องเป็น course / level / mission');
  const used = await env.DB.prepare(`SELECT COUNT(*) n FROM lms_progress p JOIN lms_missions m ON m.id = p.mission_id WHERE ${where}`).bind(rowId).first<{ n: number }>();
  if (used && used.n > 0) return jsonError(`มีผู้เรียนทำแล้ว ${used.n} รายการ — เปลี่ยนสถานะเป็น draft แทนการลบ`, 409);
  const table = { course: 'lms_courses', level: 'lms_levels', mission: 'lms_missions' }[entity!];
  await env.DB.prepare(`DELETE FROM ${table} WHERE id = ?`).bind(rowId).run();
  return new Response(null, { status: 204 });
};
