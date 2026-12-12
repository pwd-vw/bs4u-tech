import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getSessionUser, jsonError } from '../../../lib/adminAuth';
import { storeImage } from '../../../lib/ugc';

export const prerender = false;

// อัปโหลดรูปประกอบโพสต์ (multipart: file) → WebP ใน ugc/<โฟลเดอร์ผู้ใช้>/ — จำกัด 20 รูป/ชั่วโมง/คน
export const POST: APIRoute = async ({ request }) => {
  const user = await getSessionUser(request, env);
  if (!user) return jsonError('กรุณาเข้าสู่ระบบ', 401);
  const fd = await request.formData().catch(() => null);
  const file = fd?.get('file');
  if (!(file instanceof File)) return jsonError('ไม่พบไฟล์');
  const recent = await env.DB.prepare(`SELECT COUNT(*) n FROM lms_ugc_uploads WHERE user_sub = ? AND created_at >= datetime('now', '-1 hour')`).bind(user.id).first<{ n: number }>();
  if ((recent?.n ?? 0) >= 20) return jsonError('อัปโหลดรูปได้ไม่เกิน 20 รูปต่อชั่วโมง', 429);
  const r = await storeImage(env.MEDIA_BUCKET, env.MEDIA_PUBLIC_BASE_URL, user.id, file);
  if ('error' in r) return jsonError(r.error, 415);
  await env.DB.prepare(`INSERT INTO lms_ugc_uploads (user_sub, url) VALUES (?, ?)`).bind(user.id, r.url).run();
  return new Response(JSON.stringify(r), { status: 201, headers: { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' } });
};
