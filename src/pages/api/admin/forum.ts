import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getSessionUser, isCmsAdmin, json, jsonError, unauthorized } from '../../../lib/adminAuth';
import { moderate, type ModerateAction } from '../../../lib/forum';

export const prerender = false;

// แอดมินกระดานถาม-ตอบ — GET ?filter=waiting|reported|hidden|all · POST {target: topic|reply, id, action, reason?}
const ACTIONS = new Set<ModerateAction>(['hide', 'restore', 'pin', 'unpin', 'lock', 'unlock']);
const admin = async (request: Request) => {
  const u = await getSessionUser(request, env);
  return u && isCmsAdmin(u) ? u : null;
};

export const GET: APIRoute = async ({ request }) => {
  if (!(await admin(request))) return unauthorized();
  const filter = new URL(request.url).searchParams.get('filter') ?? 'waiting';
  const reasons = (target: string, alias: string) => `(SELECT group_concat(reason, ' | ') FROM forum_reports r WHERE r.target = '${target}' AND r.target_id = ${alias}.id) reasons`;
  const topicWhere = filter === 'waiting' ? `t.status = 'published' AND t.team_replied = 0 AND t.is_team = 0 AND t.solved_reply_id IS NULL`
    : filter === 'reported' ? `t.report_count > 0 AND t.status != 'deleted'`
    : filter === 'hidden' ? `t.status = 'hidden'`
    : `t.status != 'deleted'`;
  const { results: topics } = await env.DB.prepare(
    `SELECT t.id, t.author_name, t.category, t.title, substr(t.body_md, 1, 400) body, t.status, t.hidden_reason, t.hidden_by, t.is_pinned, t.is_locked,
            t.reply_count, t.report_count, t.team_replied, t.solved_reply_id, t.created_at, t.last_activity_at, ${reasons('topic', 't')}
       FROM forum_topics t WHERE ${topicWhere}
      ORDER BY ${filter === 'waiting' ? 't.created_at ASC' : 't.report_count DESC, t.last_activity_at DESC'} LIMIT 200`
  ).all();
  // คำตอบที่ถูกรายงาน/ระงับ (กระทู้ไม่ได้ถูกรายงานแต่คำตอบโดน)
  const replyWhere = filter === 'reported' ? `p.report_count > 0 AND p.status != 'deleted'` : filter === 'hidden' ? `p.status = 'hidden'` : null;
  const replies = replyWhere
    ? (await env.DB.prepare(
        `SELECT p.id, p.topic_id, t.title topic_title, p.author_name, substr(p.body_md, 1, 400) body, p.status, p.hidden_reason, p.hidden_by, p.report_count, p.created_at, ${reasons('reply', 'p')}
           FROM forum_replies p JOIN forum_topics t ON t.id = p.topic_id WHERE ${replyWhere} ORDER BY p.report_count DESC, p.id DESC LIMIT 200`
      ).all()).results
    : [];
  return json({ topics, replies });
};

export const POST: APIRoute = async ({ request }) => {
  const u = await admin(request);
  if (!u) return unauthorized();
  const b = (await request.json().catch(() => null)) as Record<string, unknown> | null;
  if (!b || (b.target !== 'topic' && b.target !== 'reply') || !Number.isInteger(b.id) || !ACTIONS.has(b.action as ModerateAction)) return jsonError('ข้อมูลไม่ถูกต้อง');
  const ok = await moderate(env.DB, u, b.target, b.id as number, b.action as ModerateAction, typeof b.reason === 'string' ? b.reason : undefined);
  return ok ? json({ ok: true }) : jsonError('ทำรายการไม่ได้ (ไม่พบ หรือสถานะไม่ตรง)', 404);
};
