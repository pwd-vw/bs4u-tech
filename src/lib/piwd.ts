// เรียก piwd-os (ระบบหลังร้าน pwdvisionworks.com) — LMS ระยะ 2: กระเป๋าเหรียญ + สิทธิ์จากการซื้อ
// ผ่าน Service Binding PIWD + X-Internal-Api-Key (แบบเดียวกับที่ bs4u-auth เรียก /internal/customers/*)
// ไม่ได้ตั้ง binding/secret หรือ piwd-os ล่ม → คืน null ให้ผู้เรียกจัดการ (ด่านล็อก / แสดงยอดสะสมในเครื่อง)

export type PiwdEnv = {
  PIWD?: Fetcher;
  INTERNAL_API_KEY?: string;
  // สำหรับชุดทดสอบในเครื่องเท่านั้น (ไม่มี Service Binding) — รับเฉพาะ localhost
  PIWD_INTERNAL_URL?: string;
};

export type WalletBalance = { balance: number; earned: number; spent: number; expired: number; nextExpiry: { at: string; coins: number } | null };

const LOCAL_URL = /^http:\/\/(localhost|127\.0\.0\.1):\d+$/;

export async function piwdFetch(env: PiwdEnv, path: string, init: RequestInit = {}): Promise<Response | null> {
  if (!env.INTERNAL_API_KEY) return null;
  const headers = new Headers(init.headers);
  headers.set('X-Internal-Api-Key', env.INTERNAL_API_KEY);
  const req = { ...init, headers, signal: AbortSignal.timeout(5000) };
  try {
    if (env.PIWD) return await env.PIWD.fetch(`https://piwd.bs4u-tech.com${path}`, req);
    if (env.PIWD_INTERNAL_URL && LOCAL_URL.test(env.PIWD_INTERNAL_URL)) return await fetch(`${env.PIWD_INTERNAL_URL}${path}`, req);
  } catch {
    // เครือข่าย/timeout — ถือว่าไม่พร้อม
  }
  return null;
}

async function piwdJson<T>(env: PiwdEnv, path: string, init?: RequestInit): Promise<T | null> {
  const res = await piwdFetch(env, path, init);
  if (!res?.ok) return null;
  return (await res.json().catch(() => null)) as T | null;
}

// แคชในหน่วยความจำของ isolate — ลดการอ่าน D1 ฝั่ง piwd-os ตอนเปิดหน้าหลักสูตรซ้ำ ๆ
// มีสิทธิ์แล้วจำ 10 นาที · ยังไม่มีจำ 1 นาที (ซื้อเสร็จแล้วกลับมาเรียนได้เร็ว)
const entitlementCache = new Map<string, { skus: string[]; until: number }>();

/** SKU (จากรายการที่ส่งไป) ที่อีเมลนี้เคยซื้อ — null = ถาม piwd-os ไม่ได้ */
export async function purchasedSkus(env: PiwdEnv, email: string, skus: string[]): Promise<string[] | null> {
  const e = email.trim().toLowerCase();
  if (!e || !skus.length) return [];
  const key = `${e}|${[...skus].sort().join(',')}`;
  const hit = entitlementCache.get(key);
  if (hit && hit.until > Date.now()) return hit.skus;
  const r = await piwdJson<{ skus: string[] }>(env, `/internal/rewards/entitlements?email=${encodeURIComponent(e)}&skus=${encodeURIComponent(skus.join(','))}`);
  if (!r || !Array.isArray(r.skus)) return null;
  if (entitlementCache.size > 500) entitlementCache.clear();
  entitlementCache.set(key, { skus: r.skus, until: Date.now() + (r.skus.length ? 600_000 : 60_000) });
  return r.skus;
}

export function getWalletBalance(env: PiwdEnv, userSub: string): Promise<WalletBalance | null> {
  return piwdJson<WalletBalance>(env, `/internal/rewards/balance?sub=${encodeURIComponent(userSub)}`);
}

/**
 * ส่งรางวัลที่ยังไม่ได้ส่ง (lms_rewards.synced_at IS NULL) ของผู้เรียนคนนี้ไปเข้ากระเป๋าใน piwd-os
 * idempotent ทั้งสองฝั่ง — ส่งไม่สำเร็จจะลองใหม่ครั้งถัดไปที่ผู้เรียนผ่านภารกิจหรือเปิดหน้ารายการหลักสูตร
 */
export async function syncRewards(env: PiwdEnv, db: D1Database, userSub: string): Promise<number> {
  if (!env.INTERNAL_API_KEY) return 0;
  const { results } = await db
    .prepare(`SELECT id, email, source_ref, coins, created_at FROM lms_rewards WHERE synced_at IS NULL AND user_sub = ? ORDER BY id LIMIT 100`)
    .bind(userSub)
    .all<{ id: number; email: string; source_ref: string; coins: number; created_at: string }>();
  if (!results.length) return 0;
  const zero = results.filter((r) => r.coins <= 0).map((r) => r.id);
  const send = results.filter((r) => r.coins > 0);
  let done = [...zero];
  if (send.length) {
    const r = await piwdJson<{ stored: string[] }>(env, '/internal/rewards/award', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        entries: send.map((x) => ({ user_sub: userSub, email: x.email, source_ref: x.source_ref, coins: x.coins, reason: `หลักสูตร www.bs4u-tech.com ${x.source_ref}`, earned_at: x.created_at })),
      }),
    });
    if (r && Array.isArray(r.stored)) {
      const stored = new Set(r.stored);
      done = done.concat(send.filter((x) => stored.has(x.source_ref)).map((x) => x.id));
    }
  }
  if (done.length) {
    await db.prepare(`UPDATE lms_rewards SET synced_at = datetime('now') WHERE id IN (${done.map(() => '?').join(',')})`).bind(...done).run();
  }
  return done.length;
}
