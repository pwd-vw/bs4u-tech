// ความคืบหน้าการอ่านบทความ (บทความพื้นฐาน / Tutorial / บล็อก) — ใช้กลไกเดียวกับหลักสูตร: XP รวมใน lms_rewards
// อ่านจบ = +READ_XP XP ครั้งแรกเท่านั้น ไม่ให้เหรียญ (เหรียญเฉพาะหลักสูตรที่มีจุดตรวจ)
export const READ_XP = 5;
export const LEARN_KINDS = { foundation: 'foundation_articles', tutorial: 'tutorials', blog: 'blog_posts' } as const;
export type LearnKind = keyof typeof LEARN_KINDS;
export const isLearnKind = (k: unknown): k is LearnKind => typeof k === 'string' && k in LEARN_KINDS;

export async function getReadIds(db: D1Database, userSub: string, kind: LearnKind, ids: number[]): Promise<number[]> {
  if (!ids.length) return [];
  const { results } = await db
    .prepare(`SELECT item_id FROM lms_reads WHERE user_sub = ? AND kind = ? AND item_id IN (${ids.map(() => '?').join(',')})`)
    .bind(userSub, kind, ...ids)
    .all<{ item_id: number }>();
  return results.map((r) => r.item_id);
}

/** ทำเครื่องหมายว่าอ่านจบ — เฉพาะบทความที่เผยแพร่ · คืน xp ที่ได้ครั้งนี้ (0 = เคยอ่านแล้ว) หรือ null ถ้าไม่พบบทความ */
export async function markRead(db: D1Database, user: { id: string; email: string }, kind: LearnKind, id: number): Promise<number | null> {
  const item = await db.prepare(`SELECT id FROM ${LEARN_KINDS[kind]} WHERE id = ? AND status = 'published'`).bind(id).first();
  if (!item) return null;
  const [read] = await db.batch([
    db.prepare(`INSERT OR IGNORE INTO lms_reads (user_sub, kind, item_id) VALUES (?, ?, ?)`).bind(user.id, kind, id),
    db.prepare(`INSERT OR IGNORE INTO lms_rewards (user_sub, email, source_ref, xp, coins) VALUES (?, ?, ?, ?, 0)`).bind(user.id, user.email, `read:${kind}:${id}`, READ_XP),
  ]);
  return read.meta.changes ? READ_XP : 0;
}
