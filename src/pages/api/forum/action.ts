import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getSessionUser, json, jsonError } from '../../../lib/adminAuth';
import { report, setSolved, toggleHelpful } from '../../../lib/forum';

export const prerender = false;

// POST {action: 'solve', topic_id, reply_id|null} · {action: 'helpful', reply_id} · {action: 'report', target: topic|reply, id, reason}
export const POST: APIRoute = async ({ request }) => {
  const user = await getSessionUser(request, env);
  if (!user) return jsonError('กรุณาเข้าสู่ระบบ', 401);
  const b = (await request.json().catch(() => null)) as Record<string, unknown> | null;
  if (!b) return jsonError('ข้อมูลไม่ถูกต้อง');
  if (b.action === 'solve') {
    if (!Number.isInteger(b.topic_id) || !(b.reply_id === null || Number.isInteger(b.reply_id))) return jsonError('ข้อมูลไม่ถูกต้อง');
    const r = await setSolved(env.DB, user, b.topic_id as number, b.reply_id as number | null);
    if (r === 'forbidden') return jsonError('เฉพาะเจ้าของกระทู้หรือทีมงานเลือกคำตอบได้', 403);
    return r === 'ok' ? json({ ok: true }) : jsonError('ไม่พบกระทู้หรือคำตอบ', 404);
  }
  if (b.action === 'helpful') {
    if (!Number.isInteger(b.reply_id)) return jsonError('ข้อมูลไม่ถูกต้อง');
    const r = await toggleHelpful(env.DB, user.id, b.reply_id as number);
    if (r === 'own') return jsonError('กดมีประโยชน์ให้คำตอบของตัวเองไม่ได้');
    return r === 'not_found' ? jsonError('ไม่พบคำตอบ', 404) : json(r);
  }
  if (b.action === 'report') {
    if ((b.target !== 'topic' && b.target !== 'reply') || !Number.isInteger(b.id)) return jsonError('ข้อมูลไม่ถูกต้อง');
    const r = await report(env.DB, user.id, b.target, b.id as number, typeof b.reason === 'string' ? b.reason : '');
    if (r === 'own') return jsonError('รายงานโพสต์ของตัวเองไม่ได้ — ใช้ปุ่มลบแทน');
    return r === 'ok' ? json({ reported: true }) : jsonError('ไม่พบโพสต์', 404);
  }
  return jsonError('ข้อมูลไม่ถูกต้อง');
};
