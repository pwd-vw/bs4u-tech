import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getSessionUser, isCmsAdmin, json, jsonError, unauthorized } from '../../../lib/adminAuth';
import { createTeamDraft, teamPostFields } from '../../../lib/ugc';
import { FEATURED_XP } from '../../../lib/profile';

export const prerender = false;

// แอดมินโพสต์ — GET ?filter=reported|hidden|draft|team|all · POST {id, action: hide|restore|publish|unpublish|update, …} · POST {action: create, …} (ร่างทีมงาน)
const admin = async (request: Request) => {
  const u = await getSessionUser(request, env);
  return u && isCmsAdmin(u) ? u : null;
};

export const GET: APIRoute = async ({ request }) => {
  if (!(await admin(request))) return unauthorized();
  const filter = new URL(request.url).searchParams.get('filter') ?? 'all';
  const where = filter === 'reported' ? `p.report_count > 0 AND p.status != 'deleted'`
    : filter === 'hidden' ? `p.status = 'hidden'`
    : filter === 'draft' ? `p.status = 'draft'`
    : filter === 'team' ? `p.is_team = 1 AND p.status != 'deleted'`
    : `p.status != 'deleted'`;
  const { results } = await env.DB.prepare(
    `SELECT p.id, p.author_name, p.kind, p.title, p.body_md, p.images_json, p.status, p.hidden_reason, p.hidden_by, p.like_count, p.report_count, p.created_at,
            p.is_team, p.is_featured, p.slug, p.hook, p.seo_title, p.seo_description, p.faq_json, p.tags, p.course_id, p.mission_id,
            c.title course_title, m.title mission_title,
            (SELECT group_concat(reason, ' | ') FROM lms_post_reports r WHERE r.post_id = p.id) reasons
       FROM lms_posts p LEFT JOIN lms_courses c ON c.id = p.course_id LEFT JOIN lms_missions m ON m.id = p.mission_id
      WHERE ${where} ORDER BY p.report_count DESC, p.id DESC LIMIT 200`
  ).all();
  return json({ posts: results });
};

export const POST: APIRoute = async ({ request }) => {
  const u = await admin(request);
  if (!u) return unauthorized();
  const b = (await request.json().catch(() => null)) as Record<string, unknown> | null;
  if (b?.action === 'create') {
    const r = await createTeamDraft(env.DB, b);
    return r.ok ? json({ id: r.id }, 201) : jsonError(r.error, r.status);
  }
  if (!b || !Number.isInteger(b.id)) return jsonError('ข้อมูลไม่ถูกต้อง');
  // ผลงานเด่น — โพสต์ผู้เรียนได้ +FEATURED_XP XP ครั้งแรกครั้งเดียว (ไม่มีเหรียญ)
  if (b.action === 'feature' || b.action === 'unfeature') {
    const on = b.action === 'feature';
    const r = await env.DB.prepare(`UPDATE lms_posts SET is_featured = ?, featured_at = CASE WHEN ? = 1 THEN datetime('now') ELSE featured_at END, updated_at = datetime('now') WHERE id = ? AND status = 'published'`).bind(on ? 1 : 0, on ? 1 : 0, b.id).run();
    if (!r.meta.changes) return jsonError('ตั้งผลงานเด่นได้เฉพาะโพสต์ที่เผยแพร่อยู่', 404);
    if (on) {
      const post = await env.DB.prepare(`SELECT user_sub, is_team FROM lms_posts WHERE id = ?`).bind(b.id).first<{ user_sub: string; is_team: number }>();
      if (post && !post.is_team) {
        const em = await env.DB.prepare(`SELECT email FROM lms_rewards WHERE user_sub = ? LIMIT 1`).bind(post.user_sub).first<{ email: string }>();
        await env.DB.prepare(`INSERT OR IGNORE INTO lms_rewards (user_sub, email, source_ref, xp, coins) VALUES (?, ?, ?, ?, 0)`).bind(post.user_sub, em?.email ?? '', `featured:${b.id}`, FEATURED_XP).run();
      }
    }
    return json({ ok: true });
  }
  // โพสต์ทีมงาน: เผยแพร่ / ถอนเป็นร่าง / แก้ไข
  if (b.action === 'publish' || b.action === 'unpublish') {
    const r = b.action === 'publish'
      ? await env.DB.prepare(`UPDATE lms_posts SET status = 'published', published_at = COALESCE(published_at, datetime('now')), updated_at = datetime('now') WHERE id = ? AND is_team = 1 AND status = 'draft'`).bind(b.id).run()
      : await env.DB.prepare(`UPDATE lms_posts SET status = 'draft', updated_at = datetime('now') WHERE id = ? AND is_team = 1 AND status = 'published'`).bind(b.id).run();
    return r.meta.changes ? json({ ok: true }) : jsonError('ไม่พบโพสต์ทีมงานในสถานะที่เปลี่ยนได้', 404);
  }
  if (b.action === 'update') {
    const cur = await env.DB.prepare(`SELECT slug FROM lms_posts WHERE id = ? AND is_team = 1`).bind(b.id).first<{ slug: string | null }>();
    if (!cur) return jsonError('แก้ไขได้เฉพาะโพสต์ทีมงาน', 404);
    const f = await teamPostFields(env.DB, b, false);
    if (!('ok' in f)) return jsonError(f.error);
    await env.DB.prepare(`UPDATE lms_posts SET title = ?, body_md = ?, hook = ?, seo_title = ?, seo_description = ?, faq_json = ?, tags = ?, course_id = ?, mission_id = ?, updated_at = datetime('now') WHERE id = ?`)
      .bind(f.title, f.body, f.hook, f.seoTitle, f.seoDescription, f.faq, f.tags, f.courseId, f.missionId, b.id).run();
    return json({ ok: true });
  }
  if (b.action !== 'hide' && b.action !== 'restore') return jsonError('ข้อมูลไม่ถูกต้อง');
  const reason = typeof b.reason === 'string' ? b.reason.trim().slice(0, 200) : '';
  if (b.action === 'hide' && !reason) return jsonError('กรุณาระบุเหตุผลที่ระงับ');
  const r = b.action === 'hide'
    ? await env.DB.prepare(`UPDATE lms_posts SET status = 'hidden', hidden_reason = ?, hidden_by = ?, updated_at = datetime('now') WHERE id = ? AND status != 'deleted'`).bind(reason, u.email, b.id).run()
    : await env.DB.prepare(`UPDATE lms_posts SET status = 'published', hidden_reason = NULL, hidden_by = NULL, report_count = 0, updated_at = datetime('now') WHERE id = ? AND status = 'hidden'`).bind(b.id).run();
  if (b.action === 'restore' && r.meta.changes) await env.DB.prepare(`DELETE FROM lms_post_reports WHERE post_id = ?`).bind(b.id).run();
  return r.meta.changes ? json({ ok: true }) : jsonError('ไม่พบโพสต์', 404);
};
