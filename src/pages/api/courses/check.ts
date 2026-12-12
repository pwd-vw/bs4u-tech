import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getSessionUser, jsonError } from '../../../lib/adminAuth';
import { submitAnswer } from '../../../lib/courses';
import { syncRewards, type PiwdEnv } from '../../../lib/piwd';

export const prerender = false;

// ส่งคำตอบจุดตรวจของภารกิจ — ต้องล็อกอิน (bs4u_session) · ตรวจเฉลยฝั่งเซิร์ฟเวอร์ · ให้รางวัลครั้งแรกที่ผ่านเท่านั้น
export const POST: APIRoute = async ({ request }) => {
  const user = await getSessionUser(request, env);
  if (!user?.email) return jsonError('กรุณาเข้าสู่ระบบก่อนส่งคำตอบ', 401);
  const body = (await request.json().catch(() => null)) as { mission_id?: unknown; answer?: unknown } | null;
  if (!body || !Number.isInteger(body.mission_id)) return jsonError('ข้อมูลไม่ถูกต้อง');
  const r = await submitAnswer(env.DB, user, body.mission_id as number, body.answer);
  if (!r.ok) return jsonError(r.error, r.status);
  // ผ่านและได้รางวัลใหม่ → ส่งเข้ากระเป๋าเหรียญ piwd-os ทันที (ไม่สำเร็จจะลองใหม่ภายหลัง ไม่กระทบผลตรวจ)
  if (r.passed && !r.already) await syncRewards(env as PiwdEnv, env.DB, user.id).catch(() => 0);
  const { ok: _ok, ...rest } = r;
  return new Response(JSON.stringify(rest), { headers: { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' } });
};
