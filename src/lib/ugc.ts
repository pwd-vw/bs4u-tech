// ผลงานผู้เรียน (UGC) — โพสต์เผยแพร่ทันที แอดมินระงับภายหลัง · XP อย่างเดียว (piwd-os/docs/LMS_PLAN.md ข้อ 15)
// กันสแปมเมื่อไม่มีการตรวจก่อน: ต้องล็อกอิน · ยอมรับข้อตกลงครั้งแรก · 5 โพสต์/วัน · ซ่อนอัตโนมัติเมื่อถูกรายงานครบ 3 คน
// @ts-ignore — workerd entry
import { PhotonImage } from '@cf-wasm/photon/workerd';
import { renderArticle } from './content';
import type { SessionUser } from './adminAuth';

export const POST_KINDS = { showcase: 'ผลงาน', question: 'คำถาม', tip: 'เคล็ดลับ' } as const;
export type PostKind = keyof typeof POST_KINDS;
export const MAX_POSTS_PER_DAY = 5;
export const MAX_IMAGES = 4;
export const POST_XP = 10;
export const MAX_XP_POSTS_PER_DAY = 3;
export const AUTO_HIDE_REPORTS = 3;
const MAX_IMAGE_BYTES = 8 * 1024 * 1024;
const IMAGE_TYPES = new Set(['image/jpeg', 'image/png', 'image/webp']);

export interface Post {
  id: number; user_sub: string; author_name: string; course_id: number; mission_id: number | null; kind: PostKind;
  title: string; body_md: string; images_json: string; status: string; like_count: number; report_count: number; created_at: string;
  course_slug?: string; course_title?: string; mission_slug?: string | null; mission_title?: string | null;
}

/** โฟลเดอร์รูปของผู้ใช้ — ใช้ hash ของ sub (ไม่เปิดเผย id บัญชีใน URL) */
export async function userFolder(sub: string): Promise<string> {
  const d = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(`ugc:${sub}`));
  return Array.from(new Uint8Array(d).slice(0, 8), (b) => b.toString(16).padStart(2, '0')).join('');
}

/** รับรูป → WebP (ตัด EXIF/ตำแหน่ง GPS ไปในตัว เพราะเข้ารหัสใหม่จากพิกเซล) → R2 ugc/<folder>/<uuid>.webp */
export async function storeImage(bucket: R2Bucket, baseUrl: string, sub: string, file: File): Promise<{ url: string } | { error: string }> {
  if (!IMAGE_TYPES.has(file.type)) return { error: 'รองรับเฉพาะ JPEG, PNG และ WebP' };
  if (file.size > MAX_IMAGE_BYTES) return { error: 'รูปใหญ่เกิน 8MB' };
  let webp: Uint8Array;
  try {
    const img = PhotonImage.new_from_byteslice(new Uint8Array(await file.arrayBuffer()));
    try {
      webp = img.get_bytes_webp();
    } finally {
      img.free();
    }
  } catch {
    return { error: 'ไฟล์รูปเสียหายหรืออ่านไม่ได้' };
  }
  const key = `ugc/${await userFolder(sub)}/${crypto.randomUUID()}.webp`;
  await bucket.put(key, webp, { httpMetadata: { contentType: 'image/webp', cacheControl: 'public, max-age=31536000, immutable' } });
  return { url: `${baseUrl.replace(/\/$/, '')}/${key}` };
}

/** รูปที่แนบได้ = รูปที่ผู้โพสต์อัปโหลดเองเท่านั้น */
export async function validImages(raw: unknown, baseUrl: string, sub: string): Promise<string[] | null> {
  if (raw === undefined || raw === null) return [];
  if (!Array.isArray(raw) || raw.length > MAX_IMAGES) return null;
  const prefix = `${baseUrl.replace(/\/$/, '')}/ugc/${await userFolder(sub)}/`;
  const re = /^[0-9a-f-]{36}\.webp$/;
  return raw.every((u) => typeof u === 'string' && u.startsWith(prefix) && re.test(u.slice(prefix.length))) ? (raw as string[]) : null;
}

/** Markdown ของผู้ใช้: ไม่มี HTML (ตัวแสดงผลตัดทิ้งอยู่แล้ว) · ไม่มีรูปฝังจากภายนอก · ลิงก์เป็น nofollow ugc */
export function renderPostBody(md: string): string {
  const noImages = md.replace(/!\[/g, '[');
  return renderArticle(noImages).html.replace(/<a href=/g, '<a rel="nofollow ugc noopener" target="_blank" href=');
}

export const parseImages = (s: string): string[] => {
  try {
    const v = JSON.parse(s);
    return Array.isArray(v) ? v.filter((x) => typeof x === 'string') : [];
  } catch {
    return [];
  }
};

const POST_SELECT = `SELECT p.*, c.slug course_slug, c.title course_title, m.slug mission_slug, m.title mission_title
  FROM lms_posts p JOIN lms_courses c ON c.id = p.course_id LEFT JOIN lms_missions m ON m.id = p.mission_id`;

/** โพสต์ที่เผยแพร่ (ล่าสุดก่อน) กรองตามหลักสูตร/ภารกิจ — before = id สำหรับหน้าถัดไป */
export async function listPosts(db: D1Database, opts: { courseId?: number; missionId?: number; before?: number; limit?: number } = {}): Promise<Post[]> {
  const where = [`p.status = 'published'`, `c.status = 'published'`];
  const binds: unknown[] = [];
  if (opts.courseId) { where.push('p.course_id = ?'); binds.push(opts.courseId); }
  if (opts.missionId) { where.push('p.mission_id = ?'); binds.push(opts.missionId); }
  if (opts.before) { where.push('p.id < ?'); binds.push(opts.before); }
  const { results } = await db.prepare(`${POST_SELECT} WHERE ${where.join(' AND ')} ORDER BY p.id DESC LIMIT ?`).bind(...binds, Math.min(opts.limit ?? 12, 50)).all<Post>();
  return results;
}

export async function getPost(db: D1Database, id: number): Promise<Post | null> {
  return db.prepare(`${POST_SELECT} WHERE p.id = ?`).bind(id).first<Post>();
}

export type CreatePostInput = { course_id?: unknown; mission_id?: unknown; kind?: unknown; title?: unknown; body_md?: unknown; images?: unknown; accept_terms?: unknown };

export async function createPost(
  db: D1Database, user: SessionUser, b: CreatePostInput, imageBase: string,
): Promise<{ ok: true; id: number; xp: number } | { ok: false; status: number; error: string }> {
  const kind = typeof b.kind === 'string' && b.kind in POST_KINDS ? (b.kind as PostKind) : 'showcase';
  const title = typeof b.title === 'string' ? b.title.trim().slice(0, 120) : '';
  const body = typeof b.body_md === 'string' ? b.body_md.trim().slice(0, 5000) : '';
  if (!Number.isInteger(b.course_id)) return { ok: false, status: 400, error: 'ไม่พบหลักสูตร' };
  if (title.length < 3) return { ok: false, status: 400, error: 'กรุณาใส่หัวข้ออย่างน้อย 3 ตัวอักษร' };
  const images = await validImages(b.images, imageBase, user.id);
  if (images === null) return { ok: false, status: 400, error: `แนบรูปได้ไม่เกิน ${MAX_IMAGES} รูป และต้องอัปโหลดผ่านฟอร์มนี้` };
  if (!body && !images.length) return { ok: false, status: 400, error: 'กรุณาใส่รายละเอียดหรือแนบรูปอย่างน้อย 1 รูป' };
  const course = await db.prepare(`SELECT id FROM lms_courses WHERE id = ? AND status IN ('published', 'experiment')`).bind(b.course_id).first<{ id: number }>();
  if (!course) return { ok: false, status: 404, error: 'ไม่พบหลักสูตร' };
  let missionId: number | null = null;
  if (b.mission_id !== undefined && b.mission_id !== null && b.mission_id !== '') {
    const m = await db.prepare(`SELECT id FROM lms_missions WHERE id = ? AND course_id = ? AND status = 'published'`).bind(b.mission_id, course.id).first<{ id: number }>();
    if (!m) return { ok: false, status: 400, error: 'ไม่พบภารกิจ' };
    missionId = m.id;
  }
  const terms = await db.prepare(`SELECT 1 ok FROM lms_ugc_terms WHERE user_sub = ?`).bind(user.id).first();
  if (!terms && b.accept_terms !== true) return { ok: false, status: 400, error: 'กรุณายอมรับข้อตกลงการโพสต์ก่อน' };
  const today = await db.prepare(`SELECT COUNT(*) n FROM lms_posts WHERE user_sub = ? AND created_at >= datetime('now', '-1 day')`).bind(user.id).first<{ n: number }>();
  if ((today?.n ?? 0) >= MAX_POSTS_PER_DAY) return { ok: false, status: 429, error: `โพสต์ได้ไม่เกิน ${MAX_POSTS_PER_DAY} โพสต์ต่อวัน` };
  const author = (user.name || user.email.split('@')[0] || 'ผู้เรียน').slice(0, 60);
  const r = await db
    .prepare(`INSERT INTO lms_posts (user_sub, author_name, course_id, mission_id, kind, title, body_md, images_json) VALUES (?, ?, ?, ?, ?, ?, ?, ?)`)
    .bind(user.id, author, course.id, missionId, kind, title, body, JSON.stringify(images))
    .run();
  const id = Number(r.meta.last_row_id);
  const stmts = [];
  if (!terms) stmts.push(db.prepare(`INSERT OR IGNORE INTO lms_ugc_terms (user_sub) VALUES (?)`).bind(user.id));
  // XP สำหรับ 3 โพสต์แรกของวัน (กันปั๊ม XP) — ไม่มีเหรียญ
  const xp = (today?.n ?? 0) < MAX_XP_POSTS_PER_DAY ? POST_XP : 0;
  if (xp) stmts.push(db.prepare(`INSERT OR IGNORE INTO lms_rewards (user_sub, email, source_ref, xp, coins) VALUES (?, ?, ?, ?, 0)`).bind(user.id, user.email, `post:${id}`, xp));
  if (stmts.length) await db.batch(stmts);
  return { ok: true, id, xp };
}

/** ถูกใจ/ยกเลิก (สลับ) — คืนจำนวนล่าสุด */
export async function toggleLike(db: D1Database, userSub: string, postId: number): Promise<{ liked: boolean; count: number } | null> {
  const post = await db.prepare(`SELECT id FROM lms_posts WHERE id = ? AND status = 'published'`).bind(postId).first();
  if (!post) return null;
  const had = await db.prepare(`SELECT 1 ok FROM lms_post_likes WHERE post_id = ? AND user_sub = ?`).bind(postId, userSub).first();
  await db.batch([
    had
      ? db.prepare(`DELETE FROM lms_post_likes WHERE post_id = ? AND user_sub = ?`).bind(postId, userSub)
      : db.prepare(`INSERT OR IGNORE INTO lms_post_likes (post_id, user_sub) VALUES (?, ?)`).bind(postId, userSub),
    db.prepare(`UPDATE lms_posts SET like_count = (SELECT COUNT(*) FROM lms_post_likes WHERE post_id = ?1) WHERE id = ?1`).bind(postId),
  ]);
  const row = await db.prepare(`SELECT like_count FROM lms_posts WHERE id = ?`).bind(postId).first<{ like_count: number }>();
  return { liked: !had, count: row?.like_count ?? 0 };
}

/** รายงานโพสต์ — คนละครั้ง · ครบ AUTO_HIDE_REPORTS คน ซ่อนอัตโนมัติรอแอดมินตรวจ */
export async function reportPost(db: D1Database, userSub: string, postId: number, reason: string): Promise<'ok' | 'not_found' | 'own'> {
  const post = await db.prepare(`SELECT user_sub FROM lms_posts WHERE id = ? AND status = 'published'`).bind(postId).first<{ user_sub: string }>();
  if (!post) return 'not_found';
  if (post.user_sub === userSub) return 'own';
  await db.batch([
    db.prepare(`INSERT OR IGNORE INTO lms_post_reports (post_id, user_sub, reason) VALUES (?, ?, ?)`).bind(postId, userSub, reason.trim().slice(0, 200) || 'ไม่ระบุ'),
    db.prepare(`UPDATE lms_posts SET report_count = (SELECT COUNT(*) FROM lms_post_reports WHERE post_id = ?1) WHERE id = ?1`).bind(postId),
    db.prepare(`UPDATE lms_posts SET status = 'hidden', hidden_by = 'auto-report', hidden_reason = 'ถูกรายงานครบ ${AUTO_HIDE_REPORTS} คน — รอแอดมินตรวจ', updated_at = datetime('now') WHERE id = ? AND status = 'published' AND report_count >= ${AUTO_HIDE_REPORTS}`).bind(postId),
  ]);
  return 'ok';
}
