import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getSessionUser, jsonError } from '../../../lib/adminAuth';
import { isLearnKind, markRead } from '../../../lib/learn';

export const prerender = false;

// POST /api/learn/read { kind, id } — ทำเครื่องหมายว่าอ่านจบ (+XP ครั้งแรก ไม่ให้เหรียญ)
export const POST: APIRoute = async ({ request }) => {
  const user = await getSessionUser(request, env);
  if (!user?.email) return jsonError('กรุณาเข้าสู่ระบบ', 401);
  const b = (await request.json().catch(() => null)) as { kind?: unknown; id?: unknown } | null;
  if (!b || !isLearnKind(b.kind) || !Number.isInteger(b.id)) return jsonError('ข้อมูลไม่ถูกต้อง');
  const xp = await markRead(env.DB, user, b.kind, b.id as number);
  if (xp === null) return jsonError('ไม่พบบทความ', 404);
  return new Response(JSON.stringify({ read: true, xp }), { headers: { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' } });
};
