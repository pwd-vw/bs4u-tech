import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getSessionUser, jsonError } from '../../../lib/adminAuth';
import { toggleLike } from '../../../lib/ugc';

export const prerender = false;

export const POST: APIRoute = async ({ request }) => {
  const user = await getSessionUser(request, env);
  if (!user) return jsonError('กรุณาเข้าสู่ระบบ', 401);
  const b = (await request.json().catch(() => null)) as { id?: unknown } | null;
  if (!b || !Number.isInteger(b.id)) return jsonError('ข้อมูลไม่ถูกต้อง');
  const r = await toggleLike(env.DB, user.id, b.id as number);
  return r ? new Response(JSON.stringify(r), { headers: { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' } }) : jsonError('ไม่พบโพสต์', 404);
};
