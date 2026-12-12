import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getSessionUser, jsonError } from '../../../lib/adminAuth';
import { restartCourse } from '../../../lib/courses';

export const prerender = false;

// เริ่มหลักสูตรใหม่ — ล้างเครื่องหมายผ่านของผู้เรียนเอง (ประวัติรางวัลคงอยู่ จึงไม่ได้เหรียญซ้ำ)
export const POST: APIRoute = async ({ request }) => {
  const user = await getSessionUser(request, env);
  if (!user) return jsonError('กรุณาเข้าสู่ระบบ', 401);
  const body = (await request.json().catch(() => null)) as { course_id?: unknown } | null;
  if (!body || !Number.isInteger(body.course_id)) return jsonError('ข้อมูลไม่ถูกต้อง');
  const cleared = await restartCourse(env.DB, user.id, body.course_id as number);
  return new Response(JSON.stringify({ cleared }), { headers: { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' } });
};
