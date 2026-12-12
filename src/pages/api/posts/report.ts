import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getSessionUser, jsonError } from '../../../lib/adminAuth';
import { reportPost } from '../../../lib/ugc';

export const prerender = false;

export const POST: APIRoute = async ({ request }) => {
  const user = await getSessionUser(request, env);
  if (!user) return jsonError('กรุณาเข้าสู่ระบบ', 401);
  const b = (await request.json().catch(() => null)) as { id?: unknown; reason?: unknown } | null;
  if (!b || !Number.isInteger(b.id)) return jsonError('ข้อมูลไม่ถูกต้อง');
  const r = await reportPost(env.DB, user.id, b.id as number, typeof b.reason === 'string' ? b.reason : '');
  if (r === 'not_found') return jsonError('ไม่พบโพสต์', 404);
  if (r === 'own') return jsonError('รายงานโพสต์ของตัวเองไม่ได้ — ใช้ปุ่มลบแทน', 400);
  return new Response(JSON.stringify({ reported: true }), { headers: { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' } });
};
