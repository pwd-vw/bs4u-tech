import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getSessionUser, jsonError } from '../../../lib/adminAuth';
import { updateProfile } from '../../../lib/profile';

export const prerender = false;

// POST { display_name, bio?, is_public } — แก้โปรไฟล์ผู้เรียนของตัวเอง
export const POST: APIRoute = async ({ request }) => {
  const user = await getSessionUser(request, env);
  if (!user?.email) return jsonError('กรุณาเข้าสู่ระบบ', 401);
  const b = (await request.json().catch(() => null)) as Record<string, unknown> | null;
  if (!b) return jsonError('ข้อมูลไม่ถูกต้อง');
  const r = await updateProfile(env.DB, user, b);
  return r.ok ? new Response(JSON.stringify({ ok: true }), { headers: { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' } }) : jsonError(r.error);
};
