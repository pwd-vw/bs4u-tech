import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getSessionUser, jsonError } from '../../../lib/adminAuth';
import { getLearnerStats } from '../../../lib/courses';
import { getWalletBalance, type PiwdEnv } from '../../../lib/piwd';

export const prerender = false;

// ยอดเหรียญ/เลเวลของผู้ที่ล็อกอิน — ใช้แสดงป้ายเหรียญในแถบเมนูทุกหน้า (หน้า prerender เติมฝั่ง client)
export const GET: APIRoute = async ({ request }) => {
  const user = await getSessionUser(request, env);
  if (!user) return jsonError('Unauthorized', 401);
  const [stats, wallet] = await Promise.all([getLearnerStats(env.DB, user.id), getWalletBalance(env as PiwdEnv, user.id)]);
  return new Response(
    JSON.stringify({ coins: wallet ? wallet.balance : stats.coins, wallet: !!wallet, nextExpiry: wallet?.nextExpiry ?? null, xp: stats.xp, level: stats.level }),
    { headers: { 'Content-Type': 'application/json', 'Cache-Control': 'private, no-store' } }
  );
};
