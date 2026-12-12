import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getSessionUser, jsonError } from '../../../lib/adminAuth';
import { createPost, type CreatePostInput } from '../../../lib/ugc';

export const prerender = false;
const json = (o: unknown, status = 200) => new Response(JSON.stringify(o), { status, headers: { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' } });

// POST สร้างโพสต์ (เผยแพร่ทันที) · DELETE ?id= ลบโพสต์ของตัวเอง
export const POST: APIRoute = async ({ request }) => {
  const user = await getSessionUser(request, env);
  if (!user?.email) return jsonError('กรุณาเข้าสู่ระบบ', 401);
  const b = (await request.json().catch(() => null)) as CreatePostInput | null;
  if (!b) return jsonError('ข้อมูลไม่ถูกต้อง');
  const r = await createPost(env.DB, user, b, env.MEDIA_PUBLIC_BASE_URL);
  return r.ok ? json({ id: r.id, xp: r.xp, url: `/showcase/${r.id}/` }, 201) : jsonError(r.error, r.status);
};

export const DELETE: APIRoute = async ({ request }) => {
  const user = await getSessionUser(request, env);
  if (!user) return jsonError('กรุณาเข้าสู่ระบบ', 401);
  const id = Number(new URL(request.url).searchParams.get('id'));
  if (!Number.isInteger(id) || id < 1) return jsonError('ข้อมูลไม่ถูกต้อง');
  const r = await env.DB.prepare(`UPDATE lms_posts SET status = 'deleted', updated_at = datetime('now') WHERE id = ? AND user_sub = ? AND status != 'deleted'`).bind(id, user.id).run();
  return r.meta.changes ? new Response(null, { status: 204 }) : jsonError('ไม่พบโพสต์ของคุณ', 404);
};
