import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getSessionUser } from '../../../lib/adminAuth';
import { getLearnerStats } from '../../../lib/courses';
import { getWalletBalance, type PiwdEnv } from '../../../lib/piwd';
import { ensureProfile } from '../../../lib/profile';

export const prerender = false;

// ยอดเหรียญ/เลเวลของผู้ที่ล็อกอิน — ใช้แสดงป้ายเหรียญในแถบเมนูทุกหน้า (หน้า prerender เติมฝั่ง client)
// หน้าโปรไฟล์ auth.bs4u-tech.com เรียกข้ามโดเมนย่อยได้ (cookie .bs4u-tech.com) — อนุญาตเฉพาะ origin นี้
const CORS_ORIGINS = new Set(['https://auth.bs4u-tech.com']);
const cors = (request: Request): Record<string, string> => {
  const origin = request.headers.get('Origin') ?? '';
  return CORS_ORIGINS.has(origin) ? { 'Access-Control-Allow-Origin': origin, 'Access-Control-Allow-Credentials': 'true', Vary: 'Origin' } : { Vary: 'Origin' };
};

export const GET: APIRoute = async ({ request }) => {
  const user = await getSessionUser(request, env);
  if (!user) return new Response(JSON.stringify({ error: 'Unauthorized' }), { status: 401, headers: { 'Content-Type': 'application/json', ...cors(request) } });
  const [stats, wallet] = await Promise.all([getLearnerStats(env.DB, user.id), getWalletBalance(env as PiwdEnv, user.id)]);
  // มี XP แต่ยังไม่มีบัตรเมกเกอร์ (ได้ XP ก่อนมีระบบโปรไฟล์ / ยังไม่เคยเปิด /me/) → สร้างให้ เพื่อขึ้นทำเนียบ
  if (stats.xp > 0 && user.email) await ensureProfile(env.DB, user).catch(() => null);
  return new Response(
    JSON.stringify({ coins: wallet ? wallet.balance : stats.coins, wallet: !!wallet, nextExpiry: wallet?.nextExpiry ?? null, xp: stats.xp, level: stats.level }),
    { headers: { 'Content-Type': 'application/json', 'Cache-Control': 'private, no-store', ...cors(request) } }
  );
};
