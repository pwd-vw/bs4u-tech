import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getSessionUser, jsonError } from '../../../lib/adminAuth';
import { getReadIds, isLearnKind } from '../../../lib/learn';

export const prerender = false;

// GET /api/learn/progress?kind=foundation&ids=1,2,3 → { read: [ids] } — ต้องล็อกอิน
export const GET: APIRoute = async ({ request }) => {
  const user = await getSessionUser(request, env);
  if (!user) return jsonError('Unauthorized', 401);
  const u = new URL(request.url);
  const kind = u.searchParams.get('kind');
  if (!isLearnKind(kind)) return jsonError('kind ไม่ถูกต้อง');
  const ids = [...new Set((u.searchParams.get('ids') ?? '').split(',').map(Number).filter((n) => Number.isInteger(n) && n > 0))].slice(0, 300);
  return new Response(JSON.stringify({ read: await getReadIds(env.DB, user.id, kind, ids) }), {
    headers: { 'Content-Type': 'application/json', 'Cache-Control': 'private, no-store' },
  });
};
