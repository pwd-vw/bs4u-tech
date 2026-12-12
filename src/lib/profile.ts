// โปรไฟล์ผู้เรียนสาธารณะ (LMS ระยะ D) — ไม่แสดงอีเมล ใช้ handle จาก hash ของ sub
import type { SessionUser } from './adminAuth';
import { learnerLevel } from './courses';
import { userFolder } from './ugc';

export interface Profile { user_sub: string; handle: string; display_name: string; bio: string | null; is_public: number }
export const FEATURED_XP = 20;

const defaultName = (u: SessionUser) => (u.name || u.email.split('@')[0] || 'ผู้เรียน').trim().slice(0, 60);

/** สร้างโปรไฟล์ครั้งแรก (ชื่อจากบัญชี Google) — มีอยู่แล้วคืนของเดิม */
export async function ensureProfile(db: D1Database, user: SessionUser): Promise<Profile> {
  const found = await db.prepare(`SELECT * FROM lms_profiles WHERE user_sub = ?`).bind(user.id).first<Profile>();
  if (found) return found;
  const handle = await userFolder(user.id);
  await db.prepare(`INSERT OR IGNORE INTO lms_profiles (user_sub, handle, display_name) VALUES (?, ?, ?)`).bind(user.id, handle, defaultName(user)).run();
  return (await db.prepare(`SELECT * FROM lms_profiles WHERE user_sub = ?`).bind(user.id).first<Profile>())!;
}

export async function getProfileByHandle(db: D1Database, handle: string): Promise<Profile | null> {
  if (!/^[0-9a-f]{16}$/.test(handle)) return null;
  return db.prepare(`SELECT * FROM lms_profiles WHERE handle = ?`).bind(handle).first<Profile>();
}

/** XP/เลเวล · หลักสูตรที่จบ (โบนัสจบหลักสูตรแบบ live) · จำนวนโพสต์ที่เผยแพร่ · ผลงานเด่น */
export async function profileStats(db: D1Database, userSub: string) {
  const [xp, done, posts] = await db.batch([
    db.prepare(`SELECT COALESCE(SUM(xp), 0) xp FROM lms_rewards WHERE user_sub = ?`).bind(userSub),
    db.prepare(
      `SELECT c.slug, c.title, c.board, r.created_at FROM lms_rewards r JOIN lms_courses c ON 'course:' || c.id = r.source_ref
        WHERE r.user_sub = ? ORDER BY r.created_at`
    ).bind(userSub),
    db.prepare(`SELECT COUNT(*) n, COALESCE(SUM(is_featured), 0) featured FROM lms_posts WHERE user_sub = ? AND status = 'published'`).bind(userSub),
  ]);
  const totalXp = (xp.results[0] as { xp: number }).xp;
  const p = posts.results[0] as { n: number; featured: number };
  return { xp: totalXp, level: learnerLevel(totalXp), completed: done.results as { slug: string; title: string; board: string; created_at: string }[], posts: p.n, featured: p.featured };
}

/** แก้ชื่อที่แสดง / แนะนำตัว / การเปิดเผย — ชื่อใหม่ใช้กับโพสต์เดิมทั้งหมดด้วย */
export async function updateProfile(db: D1Database, user: SessionUser, b: { display_name?: unknown; bio?: unknown; is_public?: unknown }): Promise<{ ok: true } | { ok: false; error: string }> {
  await ensureProfile(db, user);
  const name = typeof b.display_name === 'string' ? b.display_name.trim().replace(/\s+/g, ' ').slice(0, 60) : '';
  if (name.length < 2) return { ok: false, error: 'ชื่อที่แสดงต้องมีอย่างน้อย 2 ตัวอักษร' };
  if (/@/.test(name)) return { ok: false, error: 'ชื่อที่แสดงห้ามเป็นอีเมล' };
  const bio = typeof b.bio === 'string' && b.bio.trim() ? b.bio.trim().slice(0, 300) : null;
  const pub = b.is_public === false ? 0 : 1;
  await db.batch([
    db.prepare(`UPDATE lms_profiles SET display_name = ?, bio = ?, is_public = ?, updated_at = datetime('now') WHERE user_sub = ?`).bind(name, bio, pub, user.id),
    db.prepare(`UPDATE lms_posts SET author_name = ? WHERE user_sub = ? AND is_team = 0`).bind(name, user.id),
  ]);
  return { ok: true };
}

/** อันดับ XP — เฉพาะโปรไฟล์สาธารณะ */
export async function leaderboard(db: D1Database, limit = 20) {
  const { results } = await db
    .prepare(
      `SELECT pr.handle, pr.display_name, COALESCE(SUM(r.xp), 0) xp,
              (SELECT COUNT(*) FROM lms_posts p WHERE p.user_sub = pr.user_sub AND p.status = 'published') posts
         FROM lms_profiles pr LEFT JOIN lms_rewards r ON r.user_sub = pr.user_sub
        WHERE pr.is_public = 1 GROUP BY pr.user_sub HAVING xp > 0 ORDER BY xp DESC LIMIT ?`
    )
    .bind(limit)
    .all<{ handle: string; display_name: string; xp: number; posts: number }>();
  return results.map((r) => ({ ...r, level: learnerLevel(r.xp) }));
}
