// กระดานถาม-ตอบสมาชิก (/forum) — migrations/0020_forum.sql
// อ่านและโพสต์ได้เฉพาะสมาชิกที่ล็อกอิน · เผยแพร่ทันที แอดมินระงับภายหลัง · ไม่มี XP/เหรียญจากการโพสต์
// กันสแปม/ข้อมูลส่วนบุคคล: ยอมรับข้อตกลงครั้งแรก (lms_ugc_terms) · จำกัดจำนวนต่อวัน · ห้ามเบอร์โทร/อีเมลในข้อความ · รายงานครบ 3 คนซ่อนอัตโนมัติ
import type { SessionUser } from './adminAuth';
import { isCmsAdmin } from './adminAuth';
import { ensureProfile } from './profile';

export const FORUM_CATEGORIES = {
  game: { label: 'เกม ด่าน และภารกิจ', short: 'เกม/ด่าน', icon: 'map', hint: 'ติดด่านไหน เช็กพอยต์ บอสท้ายด่าน วิธีทำภารกิจ' },
  coins: { label: 'เหรียญและการแลกส่วนลด', short: 'เหรียญ', icon: 'coins', hint: 'ได้เหรียญอย่างไร ใช้เป็นส่วนลด เหรียญหมดอายุ' },
  xp: { label: 'XP เลเวล และบัตรเมกเกอร์', short: 'XP/เลเวล', icon: 'zap', hint: 'XP ไม่ขึ้น เลเวล ทำเนียบ บัตรเมกเกอร์' },
  orders: { label: 'การสั่งซื้อสินค้า', short: 'สั่งซื้อ', icon: 'tag', hint: 'วิธีสั่งซื้อ ชำระเงิน จัดส่ง เลือกอุปกรณ์ให้ตรงแล็บ' },
  general: { label: 'พูดคุยทั่วไปและข้อเสนอแนะ', short: 'ทั่วไป', icon: 'message', hint: 'แลกเปลี่ยนไอเดีย แนะนำฟีเจอร์ อยากให้มีแล็บอะไร' },
} as const;
export type ForumCategory = keyof typeof FORUM_CATEGORIES;
export const isCategory = (v: unknown): v is ForumCategory => typeof v === 'string' && Object.hasOwn(FORUM_CATEGORIES, v);

export const MAX_TOPICS_PER_DAY = 5;
export const MAX_REPLIES_PER_DAY = 30;
export const AUTO_HIDE_REPORTS = 3;
export const PAGE_SIZE = 20;
const TITLE_MAX = 140;
const BODY_MAX = 5000;

export type Fail = { ok: false; status: number; error: string };
const fail = (status: number, error: string): Fail => ({ ok: false, status, error });

// เบอร์มือถือไทย / อีเมล — ห้ามโพสต์ในที่ที่สมาชิกคนอื่นเห็น (PDPA) ให้ติดต่อทีมงานทาง LINE OA แทน
const PHONE = /(?<![\d.])(?:\+?66[-\s]?|0)[689]\d(?:[-\s]?\d){7}(?!\d)/;
const EMAIL = /[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/i;
export function personalDataError(text: string): string | null {
  if (PHONE.test(text)) return 'กรุณาลบเบอร์โทรศัพท์ออก — ข้อความในกระดานสมาชิกคนอื่นเห็นได้ เรื่องเฉพาะตัว (เช่นคำสั่งซื้อของคุณ) ติดต่อทีมงานทาง LINE OA @104emsoo';
  if (EMAIL.test(text)) return 'กรุณาลบอีเมลออก — ข้อความในกระดานสมาชิกคนอื่นเห็นได้ เรื่องเฉพาะตัวติดต่อทีมงานทาง LINE OA @104emsoo';
  return null;
}

export interface Topic {
  id: number; user_sub: string; author_name: string; is_team: number; category: ForumCategory; title: string; body_md: string;
  status: string; hidden_reason: string | null; is_pinned: number; is_locked: number; solved_reply_id: number | null;
  reply_count: number; team_replied: number; report_count: number; last_activity_at: string; created_at: string;
  author_handle?: string | null; author_public?: number | null; unread?: number;
}
export interface Reply {
  id: number; topic_id: number; user_sub: string; author_name: string; is_team: number; body_md: string; status: string;
  hidden_reason: string | null; helpful_count: number; created_at: string; author_handle?: string | null; author_public?: number | null; helped?: number;
}

const likeEscape = (s: string) => s.replace(/[\\%_]/g, (c) => `\\${c}`);

export type TopicFilter = 'all' | 'unanswered' | 'solved' | 'mine';

/** รายการกระทู้ — ปักหมุดก่อน แล้วตามความเคลื่อนไหวล่าสุด · unread = กระทู้ที่เราตั้ง/ตอบ มีความเคลื่อนไหวหลังเปิดดูครั้งล่าสุด */
export async function listTopics(
  db: D1Database, viewer: SessionUser, opts: { category?: ForumCategory; filter?: TopicFilter; q?: string; page?: number } = {},
): Promise<{ topics: Topic[]; hasMore: boolean }> {
  const where = [`t.status = 'published'`];
  const binds: unknown[] = [viewer.id];
  if (opts.category) { where.push('t.category = ?'); binds.push(opts.category); }
  if (opts.filter === 'unanswered') where.push('t.reply_count = 0');
  if (opts.filter === 'solved') where.push('t.solved_reply_id IS NOT NULL');
  if (opts.filter === 'mine') { where.push(`(t.user_sub = ?1 OR EXISTS (SELECT 1 FROM forum_replies x WHERE x.topic_id = t.id AND x.user_sub = ?1 AND x.status = 'published'))`); }
  const q = opts.q?.trim().slice(0, 80);
  if (q) { where.push(`(t.title LIKE ? ESCAPE '\\' OR t.body_md LIKE ? ESCAPE '\\')`); binds.push(`%${likeEscape(q)}%`, `%${likeEscape(q)}%`); }
  const page = Math.max(1, Math.min(opts.page ?? 1, 500));
  const { results } = await db
    .prepare(
      `SELECT t.id, t.user_sub, t.author_name, t.is_team, t.category, t.title, t.status, t.is_pinned, t.is_locked, t.solved_reply_id,
              t.reply_count, t.team_replied, t.last_activity_at, t.created_at,
              CASE WHEN (t.user_sub = ?1 OR EXISTS (SELECT 1 FROM forum_replies x WHERE x.topic_id = t.id AND x.user_sub = ?1 AND x.status = 'published'))
                    AND t.last_activity_at > COALESCE(r.seen_at, '') THEN 1 ELSE 0 END unread
         FROM forum_topics t LEFT JOIN forum_reads r ON r.topic_id = t.id AND r.user_sub = ?1
        WHERE ${where.join(' AND ')}
        ORDER BY ${q || opts.filter ? '' : 't.is_pinned DESC, '}t.last_activity_at DESC, t.id DESC
        LIMIT ? OFFSET ?`,
    )
    .bind(...binds, PAGE_SIZE + 1, (page - 1) * PAGE_SIZE)
    .all<Topic>();
  return { topics: results.slice(0, PAGE_SIZE), hasMore: results.length > PAGE_SIZE };
}

/** จำนวนกระทู้ที่มีคำตอบใหม่สำหรับฉัน (ป้ายในหน้า /forum และ /me) */
export async function unreadCount(db: D1Database, userSub: string): Promise<number> {
  const r = await db
    .prepare(
      `SELECT COUNT(*) n FROM forum_topics t LEFT JOIN forum_reads r ON r.topic_id = t.id AND r.user_sub = ?1
        WHERE t.status = 'published' AND t.last_activity_at > COALESCE(r.seen_at, '')
          AND (t.user_sub = ?1 OR EXISTS (SELECT 1 FROM forum_replies x WHERE x.topic_id = t.id AND x.user_sub = ?1 AND x.status = 'published'))`,
    )
    .bind(userSub)
    .first<{ n: number }>();
  return r?.n ?? 0;
}

const PROFILE_JOIN = 'LEFT JOIN lms_profiles pr ON pr.user_sub = {a}.user_sub';

export async function getTopic(db: D1Database, id: number): Promise<Topic | null> {
  return db
    .prepare(`SELECT t.*, pr.handle author_handle, pr.is_public author_public FROM forum_topics t ${PROFILE_JOIN.replace('{a}', 't')} WHERE t.id = ?`)
    .bind(id)
    .first<Topic>();
}

/** คำตอบในกระทู้ (เก่าก่อน) — คำตอบที่ถูกระงับ: เจ้าของคำตอบและแอดมินยังเห็น */
export async function listReplies(db: D1Database, topicId: number, viewer: SessionUser): Promise<Reply[]> {
  const admin = isCmsAdmin(viewer);
  const { results } = await db
    .prepare(
      `SELECT p.id, p.topic_id, p.user_sub, p.author_name, p.is_team, p.body_md, p.status, p.hidden_reason, p.helpful_count, p.created_at,
              pr.handle author_handle, pr.is_public author_public,
              EXISTS (SELECT 1 FROM forum_helpful h WHERE h.reply_id = p.id AND h.user_sub = ?2) helped
         FROM forum_replies p ${PROFILE_JOIN.replace('{a}', 'p')}
        WHERE p.topic_id = ?1 AND (p.status = 'published' OR (p.status = 'hidden' AND (?3 = 1 OR p.user_sub = ?2)))
        ORDER BY p.id LIMIT 500`,
    )
    .bind(topicId, viewer.id, admin ? 1 : 0)
    .all<Reply>();
  return results;
}

export async function markRead(db: D1Database, topicId: number, userSub: string): Promise<void> {
  await db
    .prepare(`INSERT INTO forum_reads (topic_id, user_sub, seen_at) VALUES (?, ?, datetime('now')) ON CONFLICT (topic_id, user_sub) DO UPDATE SET seen_at = excluded.seen_at`)
    .bind(topicId, userSub)
    .run();
}

async function termsGate(db: D1Database, user: SessionUser, accept: unknown): Promise<{ needInsert: boolean } | Fail> {
  const terms = await db.prepare(`SELECT 1 ok FROM lms_ugc_terms WHERE user_sub = ?`).bind(user.id).first();
  if (!terms && accept !== true) return fail(400, 'กรุณายอมรับข้อตกลงการโพสต์ก่อน');
  return { needInsert: !terms };
}

const cleanBody = (v: unknown) => (typeof v === 'string' ? v.replace(/\r\n/g, '\n').trim().slice(0, BODY_MAX) : '');

export type CreateTopicInput = { category?: unknown; title?: unknown; body_md?: unknown; accept_terms?: unknown };

export async function createTopic(db: D1Database, user: SessionUser, b: CreateTopicInput): Promise<{ ok: true; id: number } | Fail> {
  if (!isCategory(b.category)) return fail(400, 'กรุณาเลือกหมวด');
  const title = typeof b.title === 'string' ? b.title.replace(/\s+/g, ' ').trim().slice(0, TITLE_MAX) : '';
  const body = cleanBody(b.body_md);
  if (title.length < 5) return fail(400, 'กรุณาตั้งหัวข้ออย่างน้อย 5 ตัวอักษร');
  if (body.length < 10) return fail(400, 'กรุณาเล่ารายละเอียดอย่างน้อย 10 ตัวอักษร');
  const pd = personalDataError(`${title}\n${body}`);
  if (pd) return fail(400, pd);
  const gate = await termsGate(db, user, b.accept_terms);
  if ('ok' in gate) return gate;
  const today = await db.prepare(`SELECT COUNT(*) n FROM forum_topics WHERE user_sub = ? AND created_at >= datetime('now', '-1 day')`).bind(user.id).first<{ n: number }>();
  if ((today?.n ?? 0) >= MAX_TOPICS_PER_DAY) return fail(429, `ตั้งกระทู้ได้ไม่เกิน ${MAX_TOPICS_PER_DAY} กระทู้ต่อวัน`);
  const author = (await ensureProfile(db, user)).display_name;
  const r = await db
    .prepare(`INSERT INTO forum_topics (user_sub, author_name, is_team, category, title, body_md) VALUES (?, ?, ?, ?, ?, ?)`)
    .bind(user.id, author, isCmsAdmin(user) ? 1 : 0, b.category, title, body)
    .run();
  const id = Number(r.meta.last_row_id);
  const stmts = [db.prepare(`INSERT OR REPLACE INTO forum_reads (topic_id, user_sub, seen_at) VALUES (?, ?, datetime('now', '+1 second'))`).bind(id, user.id)];
  if (gate.needInsert) stmts.push(db.prepare(`INSERT OR IGNORE INTO lms_ugc_terms (user_sub) VALUES (?)`).bind(user.id));
  await db.batch(stmts);
  return { ok: true, id };
}

/** นับคำตอบที่เผยแพร่ใหม่ + ทีมงานตอบแล้วหรือยัง */
const refreshTopic = (db: D1Database, topicId: number) =>
  db
    .prepare(
      `UPDATE forum_topics SET
         reply_count = (SELECT COUNT(*) FROM forum_replies WHERE topic_id = ?1 AND status = 'published'),
         team_replied = EXISTS (SELECT 1 FROM forum_replies WHERE topic_id = ?1 AND status = 'published' AND is_team = 1),
         updated_at = datetime('now')
       WHERE id = ?1`,
    )
    .bind(topicId);

export type CreateReplyInput = { topic_id?: unknown; body_md?: unknown; accept_terms?: unknown };

export async function createReply(db: D1Database, user: SessionUser, b: CreateReplyInput): Promise<{ ok: true; id: number } | Fail> {
  if (!Number.isInteger(b.topic_id)) return fail(400, 'ข้อมูลไม่ถูกต้อง');
  const body = cleanBody(b.body_md);
  if (body.length < 2) return fail(400, 'กรุณาพิมพ์คำตอบ');
  const pd = personalDataError(body);
  if (pd) return fail(400, pd);
  const topic = await db.prepare(`SELECT id, is_locked FROM forum_topics WHERE id = ? AND status = 'published'`).bind(b.topic_id).first<{ id: number; is_locked: number }>();
  if (!topic) return fail(404, 'ไม่พบกระทู้');
  const admin = isCmsAdmin(user);
  if (topic.is_locked && !admin) return fail(403, 'กระทู้นี้ปิดรับคำตอบแล้ว');
  const gate = await termsGate(db, user, b.accept_terms);
  if ('ok' in gate) return gate;
  const today = await db.prepare(`SELECT COUNT(*) n FROM forum_replies WHERE user_sub = ? AND created_at >= datetime('now', '-1 day')`).bind(user.id).first<{ n: number }>();
  if ((today?.n ?? 0) >= MAX_REPLIES_PER_DAY) return fail(429, `ตอบได้ไม่เกิน ${MAX_REPLIES_PER_DAY} ครั้งต่อวัน`);
  const author = (await ensureProfile(db, user)).display_name;
  const r = await db
    .prepare(`INSERT INTO forum_replies (topic_id, user_sub, author_name, is_team, body_md) VALUES (?, ?, ?, ?, ?)`)
    .bind(topic.id, user.id, author, admin ? 1 : 0, body)
    .run();
  const id = Number(r.meta.last_row_id);
  const stmts = [
    refreshTopic(db, topic.id),
    db.prepare(`UPDATE forum_topics SET last_activity_at = datetime('now') WHERE id = ?`).bind(topic.id),
    // คนตอบเห็นคำตอบตัวเองแล้ว — ไม่ต้องขึ้น "ใหม่" ให้ตัวเอง
    db.prepare(`INSERT OR REPLACE INTO forum_reads (topic_id, user_sub, seen_at) VALUES (?, ?, datetime('now', '+1 second'))`).bind(topic.id, user.id),
  ];
  if (gate.needInsert) stmts.push(db.prepare(`INSERT OR IGNORE INTO lms_ugc_terms (user_sub) VALUES (?)`).bind(user.id));
  await db.batch(stmts);
  return { ok: true, id };
}

/** ลบกระทู้/คำตอบของตัวเอง (soft delete) */
export async function deleteOwn(db: D1Database, user: SessionUser, target: 'topic' | 'reply', id: number): Promise<boolean> {
  if (target === 'topic') {
    const r = await db.prepare(`UPDATE forum_topics SET status = 'deleted', updated_at = datetime('now') WHERE id = ? AND user_sub = ? AND status != 'deleted'`).bind(id, user.id).run();
    return r.meta.changes > 0;
  }
  const reply = await db.prepare(`SELECT topic_id FROM forum_replies WHERE id = ? AND user_sub = ? AND status != 'deleted'`).bind(id, user.id).first<{ topic_id: number }>();
  if (!reply) return false;
  await db.batch([
    db.prepare(`UPDATE forum_replies SET status = 'deleted', updated_at = datetime('now') WHERE id = ?`).bind(id),
    db.prepare(`UPDATE forum_topics SET solved_reply_id = NULL WHERE id = ? AND solved_reply_id = ?`).bind(reply.topic_id, id),
    refreshTopic(db, reply.topic_id),
  ]);
  return true;
}

/** เลือก/ยกเลิกคำตอบที่แก้ปัญหาได้ — เจ้าของกระทู้หรือแอดมิน */
export async function setSolved(db: D1Database, user: SessionUser, topicId: number, replyId: number | null): Promise<'ok' | 'not_found' | 'forbidden'> {
  const topic = await db.prepare(`SELECT user_sub FROM forum_topics WHERE id = ? AND status = 'published'`).bind(topicId).first<{ user_sub: string }>();
  if (!topic) return 'not_found';
  if (topic.user_sub !== user.id && !isCmsAdmin(user)) return 'forbidden';
  if (replyId !== null) {
    const ok = await db.prepare(`SELECT 1 ok FROM forum_replies WHERE id = ? AND topic_id = ? AND status = 'published'`).bind(replyId, topicId).first();
    if (!ok) return 'not_found';
  }
  await db.prepare(`UPDATE forum_topics SET solved_reply_id = ?, updated_at = datetime('now') WHERE id = ?`).bind(replyId, topicId).run();
  return 'ok';
}

/** "มีประโยชน์" สลับเปิด/ปิด — กดคำตอบของตัวเองไม่ได้ */
export async function toggleHelpful(db: D1Database, userSub: string, replyId: number): Promise<{ helped: boolean; count: number } | 'not_found' | 'own'> {
  const reply = await db.prepare(`SELECT user_sub FROM forum_replies WHERE id = ? AND status = 'published'`).bind(replyId).first<{ user_sub: string }>();
  if (!reply) return 'not_found';
  if (reply.user_sub === userSub) return 'own';
  const had = await db.prepare(`SELECT 1 ok FROM forum_helpful WHERE reply_id = ? AND user_sub = ?`).bind(replyId, userSub).first();
  await db.batch([
    had
      ? db.prepare(`DELETE FROM forum_helpful WHERE reply_id = ? AND user_sub = ?`).bind(replyId, userSub)
      : db.prepare(`INSERT OR IGNORE INTO forum_helpful (reply_id, user_sub) VALUES (?, ?)`).bind(replyId, userSub),
    db.prepare(`UPDATE forum_replies SET helpful_count = (SELECT COUNT(*) FROM forum_helpful WHERE reply_id = ?1) WHERE id = ?1`).bind(replyId),
  ]);
  const row = await db.prepare(`SELECT helpful_count FROM forum_replies WHERE id = ?`).bind(replyId).first<{ helpful_count: number }>();
  return { helped: !had, count: row?.helpful_count ?? 0 };
}

const TABLE = { topic: 'forum_topics', reply: 'forum_replies' } as const;

/** รายงาน — คนละครั้ง · ครบ AUTO_HIDE_REPORTS คน ซ่อนอัตโนมัติรอแอดมินตรวจ · โพสต์ทีมงานรายงานไม่ได้ */
export async function report(db: D1Database, userSub: string, target: 'topic' | 'reply', id: number, reason: string): Promise<'ok' | 'not_found' | 'own'> {
  const t = TABLE[target];
  const row = await db.prepare(`SELECT user_sub, is_team${target === 'reply' ? ', topic_id' : ''} FROM ${t} WHERE id = ? AND status = 'published'`).bind(id).first<{ user_sub: string; is_team: number; topic_id?: number }>();
  if (!row || row.is_team) return 'not_found';
  if (row.user_sub === userSub) return 'own';
  const stmts = [
    db.prepare(`INSERT OR IGNORE INTO forum_reports (target, target_id, user_sub, reason) VALUES (?, ?, ?, ?)`).bind(target, id, userSub, reason.trim().slice(0, 200) || 'ไม่ระบุ'),
    db.prepare(`UPDATE ${t} SET report_count = (SELECT COUNT(*) FROM forum_reports WHERE target = ? AND target_id = ?) WHERE id = ?`).bind(target, id, id),
    db.prepare(`UPDATE ${t} SET status = 'hidden', hidden_by = 'auto-report', hidden_reason = 'ถูกรายงานครบ ${AUTO_HIDE_REPORTS} คน — รอแอดมินตรวจ', updated_at = datetime('now') WHERE id = ? AND status = 'published' AND report_count >= ${AUTO_HIDE_REPORTS}`).bind(id),
  ];
  if (row.topic_id) stmts.push(refreshTopic(db, row.topic_id));
  await db.batch(stmts);
  return 'ok';
}

export type ModerateAction = 'hide' | 'restore' | 'pin' | 'unpin' | 'lock' | 'unlock';

/** แอดมิน: ระงับ/คืน (คืนแล้วล้างรายงาน) · ปักหมุด · ปิดรับคำตอบ (เฉพาะกระทู้) */
export async function moderate(db: D1Database, admin: SessionUser, target: 'topic' | 'reply', id: number, action: ModerateAction, reason?: string): Promise<boolean> {
  const t = TABLE[target];
  let stmt: D1PreparedStatement;
  if (action === 'hide') {
    stmt = db.prepare(`UPDATE ${t} SET status = 'hidden', hidden_by = ?, hidden_reason = ?, updated_at = datetime('now') WHERE id = ? AND status != 'deleted'`).bind(admin.email, (reason ?? '').trim().slice(0, 200) || 'ผิดกฎการโพสต์', id);
  } else if (action === 'restore') {
    stmt = db.prepare(`UPDATE ${t} SET status = 'published', hidden_by = NULL, hidden_reason = NULL, report_count = 0, updated_at = datetime('now') WHERE id = ? AND status = 'hidden'`).bind(id);
  } else if (target === 'topic') {
    const col = action === 'pin' || action === 'unpin' ? 'is_pinned' : 'is_locked';
    stmt = db.prepare(`UPDATE forum_topics SET ${col} = ?, updated_at = datetime('now') WHERE id = ? AND status != 'deleted'`).bind(action === 'pin' || action === 'lock' ? 1 : 0, id);
  } else {
    return false;
  }
  const r = await stmt.run();
  if (!r.meta.changes) return false;
  if (action === 'restore') await db.prepare(`DELETE FROM forum_reports WHERE target = ? AND target_id = ?`).bind(target, id).run();
  if (target === 'reply' && (action === 'hide' || action === 'restore')) {
    const reply = await db.prepare(`SELECT topic_id FROM forum_replies WHERE id = ?`).bind(id).first<{ topic_id: number }>();
    if (reply) await refreshTopic(db, reply.topic_id).run();
  }
  return true;
}

export const fmtWhen = (ts: string) =>
  new Date(ts.replace(' ', 'T') + 'Z').toLocaleString('th-TH', { day: 'numeric', month: 'short', hour: '2-digit', minute: '2-digit', timeZone: 'Asia/Bangkok' });

export const forumLogin = (path: string) => `https://auth.bs4u-tech.com/login?redirect=${encodeURIComponent(`https://www.bs4u-tech.com${path}`)}`;
