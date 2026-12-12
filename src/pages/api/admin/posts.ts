import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getSessionUser, isCmsAdmin, json, jsonError, unauthorized } from '../../../lib/adminAuth';

export const prerender = false;

// แอดมินโพสต์ผู้เรียน — GET ?filter=reported|hidden|all · POST {id, action: hide|restore, reason}
const admin = async (request: Request) => {
  const u = await getSessionUser(request, env);
  return u && isCmsAdmin(u) ? u : null;
};

export const GET: APIRoute = async ({ request }) => {
  if (!(await admin(request))) return unauthorized();
  const filter = new URL(request.url).searchParams.get('filter') ?? 'all';
  const where = filter === 'reported' ? `p.report_count > 0 AND p.status != 'deleted'` : filter === 'hidden' ? `p.status = 'hidden'` : `p.status != 'deleted'`;
  const { results } = await env.DB.prepare(
    `SELECT p.id, p.author_name, p.kind, p.title, p.body_md, p.images_json, p.status, p.hidden_reason, p.hidden_by, p.like_count, p.report_count, p.created_at,
            c.title course_title, m.title mission_title,
            (SELECT group_concat(reason, ' | ') FROM lms_post_reports r WHERE r.post_id = p.id) reasons
       FROM lms_posts p JOIN lms_courses c ON c.id = p.course_id LEFT JOIN lms_missions m ON m.id = p.mission_id
      WHERE ${where} ORDER BY p.report_count DESC, p.id DESC LIMIT 200`
  ).all();
  return json({ posts: results });
};

export const POST: APIRoute = async ({ request }) => {
  const u = await admin(request);
  if (!u) return unauthorized();
  const b = (await request.json().catch(() => null)) as { id?: unknown; action?: unknown; reason?: unknown } | null;
  if (!b || !Number.isInteger(b.id) || (b.action !== 'hide' && b.action !== 'restore')) return jsonError('ข้อมูลไม่ถูกต้อง');
  const reason = typeof b.reason === 'string' ? b.reason.trim().slice(0, 200) : '';
  if (b.action === 'hide' && !reason) return jsonError('กรุณาระบุเหตุผลที่ระงับ');
  const r = b.action === 'hide'
    ? await env.DB.prepare(`UPDATE lms_posts SET status = 'hidden', hidden_reason = ?, hidden_by = ?, updated_at = datetime('now') WHERE id = ? AND status != 'deleted'`).bind(reason, u.email, b.id).run()
    : await env.DB.prepare(`UPDATE lms_posts SET status = 'published', hidden_reason = NULL, hidden_by = NULL, report_count = 0, updated_at = datetime('now') WHERE id = ? AND status = 'hidden'`).bind(b.id).run();
  if (b.action === 'restore' && r.meta.changes) await env.DB.prepare(`DELETE FROM lms_post_reports WHERE post_id = ?`).bind(b.id).run();
  return r.meta.changes ? json({ ok: true }) : jsonError('ไม่พบโพสต์', 404);
};
