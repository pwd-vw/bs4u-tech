import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getSessionUser, json, jsonError } from '../../../lib/adminAuth';
import { createReply, deleteOwn, type CreateReplyInput } from '../../../lib/forum';

export const prerender = false;

// POST ตอบกระทู้ · DELETE ?id= ลบคำตอบของตัวเอง
export const POST: APIRoute = async ({ request }) => {
  const user = await getSessionUser(request, env);
  if (!user?.email) return jsonError('กรุณาเข้าสู่ระบบ', 401);
  const b = (await request.json().catch(() => null)) as CreateReplyInput | null;
  if (!b) return jsonError('ข้อมูลไม่ถูกต้อง');
  const r = await createReply(env.DB, user, b);
  return r.ok ? json({ id: r.id }, 201) : jsonError(r.error, r.status);
};

export const DELETE: APIRoute = async ({ request }) => {
  const user = await getSessionUser(request, env);
  if (!user) return jsonError('กรุณาเข้าสู่ระบบ', 401);
  const id = Number(new URL(request.url).searchParams.get('id'));
  if (!Number.isInteger(id) || id < 1) return jsonError('ข้อมูลไม่ถูกต้อง');
  return (await deleteOwn(env.DB, user, 'reply', id)) ? new Response(null, { status: 204 }) : jsonError('ไม่พบคำตอบของคุณ', 404);
};
