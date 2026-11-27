import { Marked } from 'marked';
import { safeHttpsUrl, isSafeMarkdownUrl } from './safeUrl';
import { escapeHtml } from './escapeHtml';

export interface Heading {
  id: string;
  text: string;
  depth: number;
}

const HTML_ENTITIES: Record<string, string> = { '&amp;': '&', '&lt;': '<', '&gt;': '>', '&quot;': '"', '&#39;': "'" };

/** Renders Markdown and returns the h2/h3 outline for the "หัวข้อในหน้า" sidebar. Heading ids keep Thai characters (incl. vowel/tone marks). */
export function renderArticle(md: string, pageTitle?: string): { html: string; headings: Heading[] } {
  // The page template already prints the title as the only <h1>: drop a leading "# title" that repeats it.
  const leading = md.match(/^\s*#[ \t]+(.+?)[ \t]*(?:\r?\n|$)/);
  if (leading && pageTitle && leading[1].trim() === pageTitle.trim()) md = md.slice(leading[0].length);
  const headings: Heading[] = [];
  const used = new Set<string>();
  const parser = new Marked({
    // เนื้อหามาจากฐานข้อมูล (รวม draft จาก AI agent ภายนอก) และถูกใส่หน้าเว็บด้วย set:html:
    // ไม่รับ raw HTML — คืน undefined ให้ HTML ถูกอ่านเป็นข้อความธรรมดา (แล้วถูก escape ตามปกติ)
    tokenizer: {
      html() { return undefined; },
      tag() { return undefined; },
    },
    renderer: {
      // return false = ใช้ตัว render มาตรฐาน · URL ที่ไม่ปลอดภัยเหลือเฉพาะข้อความ
      link(token) {
        return isSafeMarkdownUrl(token.href, 'link') ? false : this.parser.parseInline(token.tokens);
      },
      image(token) {
        return isSafeMarkdownUrl(token.href, 'image') ? false : escapeHtml(token.text);
      },
      heading({ tokens, depth: sourceDepth }) {
        const depth = Math.max(sourceDepth, 2); // any other "#" in the body becomes <h2>
        const inner = this.parser.parseInline(tokens);
        const text = inner.replace(/<[^>]*>/g, '').replace(/&(amp|lt|gt|quot|#39);/g, (e) => HTML_ENTITIES[e]).trim();
        const base =
          text.toLowerCase().replace(/[^\p{L}\p{M}\p{N}\s-]/gu, '').trim().replace(/\s+/g, '-') || 'section';
        let id = base;
        for (let n = 2; used.has(id); n++) id = `${base}-${n}`;
        used.add(id);
        if (depth === 2 || depth === 3) headings.push({ id, text, depth });
        return `<h${depth} id="${id}">${inner}</h${depth}>\n`;
      },
    },
  });
  const html = (parser.parse(md, { async: false }) as string)
    .replace(/<table>/g, '<div class="table-scroll"><table>')
    .replace(/<\/table>/g, '</table></div>');
  return { html, headings };
}

export function renderMarkdown(md: string): string {
  return renderArticle(md).html;
}

export interface FaqItem {
  q: string;
  a: string;
}

/** Parses the admin-authored faq_json into {q, a} pairs, shared by the JSON-LD builder and the visible <FaqSection>. */
export function parseFaqItems(faqJson: string | null | undefined): FaqItem[] {
  if (!faqJson) return [];
  try {
    const items = JSON.parse(faqJson) as FaqItem[];
    if (!Array.isArray(items)) return [];
    return items.filter((item) => item.q && item.a);
  } catch {
    return [];
  }
}

/** Builds FAQPage JSON-LD from the admin-authored faq_json for GEO/rich results — mirrors <FaqSection>, the visible counterpart schema.org expects. */
export function buildFaqJsonLd(faqJson: string | null | undefined): Record<string, unknown> | null {
  const items = parseFaqItems(faqJson);
  if (items.length === 0) return null;
  return {
    '@context': 'https://schema.org',
    '@type': 'FAQPage',
    mainEntity: items.map((item) => ({
      '@type': 'Question',
      name: item.q,
      acceptedAnswer: { '@type': 'Answer', text: item.a },
    })),
  };
}

export interface Subject {
  id: number;
  slug: string;
  name_th: string;
  name_en: string;
  description: string | null;
  sort_order: number;
  status: string;
}

export interface FoundationArticle {
  id: number;
  subject_id: number;
  slug: string;
  title: string;
  summary: string | null;
  body_md: string;
  order_index: number | null;
  colab_url: string | null;
  github_url: string | null;
  seo_title: string | null;
  seo_description: string | null;
  faq_json: string | null;
  tags: string | null;
  status: string;
}

export interface Tool {
  id: number;
  subject_id: number;
  related_foundation_id: number | null;
  slug: string;
  title: string;
  summary: string | null;
  formula_snippet: string | null;
  code_snippet: string | null;
  body_md: string | null;
  colab_url: string | null;
  seo_title: string | null;
  seo_description: string | null;
  faq_json: string | null;
  tags: string | null;
  status: string;
}

export interface BlogPost {
  id: number;
  related_foundation_id: number | null;
  slug: string;
  title: string;
  hook: string | null;
  body_md: string;
  dedup_criteria: string | null;
  seo_title: string | null;
  seo_description: string | null;
  faq_json: string | null;
  tags: string | null;
  status: string;
  published_at: string | null;
}

export interface Tutorial {
  id: number;
  slug: string;
  title: string;
  device: string;
  level: string;
  order_index: number | null;
  description: string | null;
  github_path: string | null;
  body_md: string;
  seo_title: string | null;
  seo_description: string | null;
  faq_json: string | null;
  tags: string | null;
  status: string;
}

export interface Project {
  id: number;
  slug: string;
  name: string;
  subdomain_url: string;
  description: string | null;
  status: string;
}

export interface Story {
  id: number;
  project_id: number | null;
  title: string;
  summary: string;
  metrics_json: string | null;
  source_url: string;
  is_featured: number;
  submitted_at: string | null;
  status: string;
  project_name?: string;
  project_slug?: string;
}

// ---------- Public reads ----------

/** ค่าที่ไม่ใช่ https:// ถูกตัดทิ้งก่อนส่งให้หน้าสาธารณะ/API (หน้า admin อ่านผ่าน adminList* จึงยังเห็นค่าดิบ) */
function withSafeLinks<T extends { colab_url?: string | null; github_url?: string | null }>(row: T): T {
  const safe: T = { ...row };
  if ('colab_url' in safe) safe.colab_url = safeHttpsUrl(safe.colab_url);
  if ('github_url' in safe) safe.github_url = safeHttpsUrl(safe.github_url);
  return safe;
}

export async function listSubjects(db: D1Database): Promise<Subject[]> {
  const { results } = await db
    .prepare(`SELECT * FROM subjects WHERE status = 'active' ORDER BY sort_order, name_en`)
    .all<Subject>();
  return results;
}

export async function getSubject(db: D1Database, slug: string): Promise<Subject | null> {
  return db.prepare(`SELECT * FROM subjects WHERE slug = ?`).bind(slug).first<Subject>();
}

export async function listFoundationArticles(db: D1Database, subjectSlug: string): Promise<FoundationArticle[]> {
  const { results } = await db
    .prepare(
      `SELECT fa.* FROM foundation_articles fa
       JOIN subjects s ON s.id = fa.subject_id
       WHERE s.slug = ? AND fa.status = 'published'
       ORDER BY fa.order_index`
    )
    .bind(subjectSlug)
    .all<FoundationArticle>();
  return results.map(withSafeLinks);
}

export async function getFoundationArticle(
  db: D1Database,
  subjectSlug: string,
  slug: string
): Promise<{ article: FoundationArticle; prev: FoundationArticle | null; next: FoundationArticle | null } | null> {
  const article = await db
    .prepare(
      `SELECT fa.* FROM foundation_articles fa
       JOIN subjects s ON s.id = fa.subject_id
       WHERE s.slug = ? AND fa.slug = ? AND fa.status = 'published'`
    )
    .bind(subjectSlug, slug)
    .first<FoundationArticle>();
  if (!article) return null;

  const siblings = await listFoundationArticles(db, subjectSlug);
  const idx = siblings.findIndex((a) => a.id === article.id);
  return {
    article: withSafeLinks(article),
    prev: idx > 0 ? siblings[idx - 1] : null,
    next: idx >= 0 && idx < siblings.length - 1 ? siblings[idx + 1] : null,
  };
}

export async function listTools(db: D1Database, subjectSlug: string): Promise<Tool[]> {
  const { results } = await db
    .prepare(
      `SELECT t.* FROM tools t
       JOIN subjects s ON s.id = t.subject_id
       WHERE s.slug = ? AND t.status = 'published'
       ORDER BY t.title`
    )
    .bind(subjectSlug)
    .all<Tool>();
  return results.map(withSafeLinks);
}

export async function getTool(db: D1Database, subjectSlug: string, slug: string): Promise<Tool | null> {
  const tool = await db
    .prepare(
      `SELECT t.* FROM tools t
       JOIN subjects s ON s.id = t.subject_id
       WHERE s.slug = ? AND t.slug = ? AND t.status = 'published'`
    )
    .bind(subjectSlug, slug)
    .first<Tool>();
  return tool ? withSafeLinks(tool) : null;
}

export async function listBlogPosts(db: D1Database): Promise<BlogPost[]> {
  const { results } = await db
    .prepare(`SELECT * FROM blog_posts WHERE status = 'published' ORDER BY related_foundation_id, id`)
    .all<BlogPost>();
  return results;
}

export async function getBlogPost(
  db: D1Database,
  slug: string
): Promise<{ post: BlogPost; prev: BlogPost | null; next: BlogPost | null } | null> {
  const post = await db
    .prepare(`SELECT * FROM blog_posts WHERE slug = ? AND status = 'published'`)
    .bind(slug)
    .first<BlogPost>();
  if (!post) return null;
  const siblings = await listBlogPosts(db);
  const idx = siblings.findIndex((p) => p.id === post.id);
  return {
    post,
    prev: idx > 0 ? siblings[idx - 1] : null,
    next: idx >= 0 && idx < siblings.length - 1 ? siblings[idx + 1] : null,
  };
}

// Device group order matches the /tutorials/ index page grouping (Pi 5 first, then
// Radxa, then generic edge devices) — not alphabetical, so it's spelled out explicitly.
const TUTORIAL_DEVICE_ORDER = `CASE device WHEN 'raspberry-pi5' THEN 1 WHEN 'radxa-dragon-q6a' THEN 2 ELSE 3 END`;

export async function listTutorials(db: D1Database): Promise<Tutorial[]> {
  const { results } = await db
    .prepare(`SELECT * FROM tutorials WHERE status = 'published' ORDER BY ${TUTORIAL_DEVICE_ORDER}, order_index`)
    .all<Tutorial>();
  return results;
}

export async function getTutorial(
  db: D1Database,
  slug: string
): Promise<{ tutorial: Tutorial; prev: Tutorial | null; next: Tutorial | null } | null> {
  const tutorial = await db
    .prepare(`SELECT * FROM tutorials WHERE slug = ? AND status = 'published'`)
    .bind(slug)
    .first<Tutorial>();
  if (!tutorial) return null;

  const siblings = await listTutorials(db);
  const idx = siblings.findIndex((t) => t.id === tutorial.id);
  return {
    tutorial,
    prev: idx > 0 ? siblings[idx - 1] : null,
    next: idx >= 0 && idx < siblings.length - 1 ? siblings[idx + 1] : null,
  };
}

export async function getRelatedFoundation(db: D1Database, id: number | null): Promise<FoundationArticle | null> {
  if (!id) return null;
  const row = await db.prepare(`SELECT * FROM foundation_articles WHERE id = ?`).bind(id).first<FoundationArticle>();
  return row ? withSafeLinks(row) : null;
}

export async function listPublishedStories(db: D1Database): Promise<Story[]> {
  const { results } = await db
    .prepare(
      `SELECT st.*, p.name AS project_name, p.slug AS project_slug
       FROM stories st
       LEFT JOIN projects p ON p.id = st.project_id
       WHERE st.status = 'published'
       ORDER BY st.is_featured DESC, st.submitted_at DESC`
    )
    .all<Story>();
  // แถวเก่าที่บันทึกก่อนมีการตรวจ URL: ไม่ส่งลิงก์ที่ไม่ปลอดภัยออกสู่หน้าสาธารณะ/API
  return results.map((story) => ({ ...story, source_url: safeHttpsUrl(story.source_url) ?? '' }));
}

// ---------- Spoke submission ----------

export interface StorySubmission {
  project_slug: string;
  title: string;
  summary: string;
  metrics?: Record<string, unknown>;
  source_url: string;
}

export async function insertPendingStory(db: D1Database, payload: StorySubmission): Promise<{ id: number } | null> {
  const project = await db
    .prepare(`SELECT id FROM projects WHERE slug = ?`)
    .bind(payload.project_slug)
    .first<{ id: number }>();
  if (!project) return null;

  const result = await db
    .prepare(
      `INSERT INTO stories (project_id, title, summary, metrics_json, source_url, is_featured, submitted_at, status)
       VALUES (?, ?, ?, ?, ?, 0, datetime('now'), 'pending')`
    )
    .bind(project.id, payload.title, payload.summary, payload.metrics ? JSON.stringify(payload.metrics) : null, payload.source_url)
    .run();
  return { id: result.meta.last_row_id as number };
}

// ---------- Admin: reads (incl. drafts/pending) ----------

export async function adminListSubjects(db: D1Database): Promise<Subject[]> {
  const { results } = await db.prepare(`SELECT * FROM subjects ORDER BY sort_order, name_en`).all<Subject>();
  return results;
}

export async function adminListFoundationArticles(db: D1Database): Promise<FoundationArticle[]> {
  const { results } = await db.prepare(`SELECT * FROM foundation_articles ORDER BY subject_id, order_index`).all<FoundationArticle>();
  return results;
}

export async function adminListTools(db: D1Database): Promise<Tool[]> {
  const { results } = await db.prepare(`SELECT * FROM tools ORDER BY subject_id, title`).all<Tool>();
  return results;
}

export async function adminListBlogPosts(db: D1Database): Promise<BlogPost[]> {
  const { results } = await db.prepare(`SELECT * FROM blog_posts ORDER BY id`).all<BlogPost>();
  return results;
}

export async function adminListTutorials(db: D1Database): Promise<Tutorial[]> {
  const { results } = await db.prepare(`SELECT * FROM tutorials ORDER BY ${TUTORIAL_DEVICE_ORDER}, order_index`).all<Tutorial>();
  return results;
}

export async function adminListStories(db: D1Database, status?: string): Promise<Story[]> {
  const query = status
    ? db.prepare(
        `SELECT st.*, p.name AS project_name, p.slug AS project_slug FROM stories st
         LEFT JOIN projects p ON p.id = st.project_id WHERE st.status = ? ORDER BY st.submitted_at DESC`
      ).bind(status)
    : db.prepare(
        `SELECT st.*, p.name AS project_name, p.slug AS project_slug FROM stories st
         LEFT JOIN projects p ON p.id = st.project_id ORDER BY st.submitted_at DESC`
      );
  const { results } = await query.all<Story>();
  return results;
}

// ---------- Admin: writes ----------

export async function adminUpsertSubject(db: D1Database, s: Partial<Subject> & { slug: string }) {
  if (s.id) {
    await db
      .prepare(
        `UPDATE subjects SET name_th=?, name_en=?, description=?, sort_order=?, status=? WHERE id=?`
      )
      .bind(s.name_th, s.name_en, s.description ?? null, s.sort_order ?? 0, s.status ?? 'active', s.id)
      .run();
    return { id: s.id };
  }
  const result = await db
    .prepare(
      `INSERT INTO subjects (slug, name_th, name_en, description, sort_order, status) VALUES (?, ?, ?, ?, ?, ?)`
    )
    .bind(s.slug, s.name_th, s.name_en, s.description ?? null, s.sort_order ?? 0, s.status ?? 'active')
    .run();
  return { id: result.meta.last_row_id as number };
}

export async function adminUpsertFoundationArticle(db: D1Database, a: Partial<FoundationArticle> & { subject_id: number; slug: string }) {
  if (a.id) {
    await db
      .prepare(
        `UPDATE foundation_articles SET subject_id=?, slug=?, title=?, summary=?, body_md=?, order_index=?, colab_url=?, github_url=?, seo_title=?, seo_description=?, faq_json=?, tags=?, status=?, updated_at=datetime('now') WHERE id=?`
      )
      .bind(
        a.subject_id, a.slug, a.title, a.summary ?? null, a.body_md, a.order_index ?? null,
        a.colab_url ?? null, a.github_url ?? null, a.seo_title ?? null, a.seo_description ?? null,
        a.faq_json ?? null, a.tags ?? null, a.status ?? 'draft', a.id
      )
      .run();
    return { id: a.id };
  }
  const result = await db
    .prepare(
      `INSERT INTO foundation_articles (subject_id, slug, title, summary, body_md, order_index, colab_url, github_url, seo_title, seo_description, faq_json, tags, status, created_at, updated_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'), datetime('now'))`
    )
    .bind(
      a.subject_id, a.slug, a.title, a.summary ?? null, a.body_md, a.order_index ?? null,
      a.colab_url ?? null, a.github_url ?? null, a.seo_title ?? null, a.seo_description ?? null,
      a.faq_json ?? null, a.tags ?? null, a.status ?? 'draft'
    )
    .run();
  return { id: result.meta.last_row_id as number };
}

export async function adminDeleteFoundationArticle(db: D1Database, id: number) {
  await db.prepare(`DELETE FROM foundation_articles WHERE id = ?`).bind(id).run();
}

export async function adminUpsertTool(db: D1Database, t: Partial<Tool> & { subject_id: number; slug: string }) {
  if (t.id) {
    await db
      .prepare(
        `UPDATE tools SET subject_id=?, related_foundation_id=?, slug=?, title=?, summary=?, formula_snippet=?, code_snippet=?, body_md=?, colab_url=?, seo_title=?, seo_description=?, faq_json=?, tags=?, status=? WHERE id=?`
      )
      .bind(
        t.subject_id, t.related_foundation_id ?? null, t.slug, t.title, t.summary ?? null, t.formula_snippet ?? null,
        t.code_snippet ?? null, t.body_md ?? null, t.colab_url ?? null, t.seo_title ?? null,
        t.seo_description ?? null, t.faq_json ?? null, t.tags ?? null, t.status ?? 'draft', t.id
      )
      .run();
    return { id: t.id };
  }
  const result = await db
    .prepare(
      `INSERT INTO tools (subject_id, related_foundation_id, slug, title, summary, formula_snippet, code_snippet, body_md, colab_url, seo_title, seo_description, faq_json, tags, status)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`
    )
    .bind(
      t.subject_id, t.related_foundation_id ?? null, t.slug, t.title, t.summary ?? null, t.formula_snippet ?? null,
      t.code_snippet ?? null, t.body_md ?? null, t.colab_url ?? null, t.seo_title ?? null,
      t.seo_description ?? null, t.faq_json ?? null, t.tags ?? null, t.status ?? 'draft'
    )
    .run();
  return { id: result.meta.last_row_id as number };
}

export async function adminDeleteTool(db: D1Database, id: number) {
  await db.prepare(`DELETE FROM tools WHERE id = ?`).bind(id).run();
}

export async function adminUpsertBlogPost(db: D1Database, b: Partial<BlogPost> & { slug: string }) {
  if (b.id) {
    await db
      .prepare(
        `UPDATE blog_posts SET related_foundation_id=?, slug=?, title=?, hook=?, body_md=?, dedup_criteria=?, seo_title=?, seo_description=?, faq_json=?, tags=?, status=?, published_at=? WHERE id=?`
      )
      .bind(
        b.related_foundation_id ?? null, b.slug, b.title, b.hook ?? null, b.body_md,
        b.dedup_criteria ?? null, b.seo_title ?? null, b.seo_description ?? null,
        b.faq_json ?? null, b.tags ?? null, b.status ?? 'draft', b.published_at ?? null, b.id
      )
      .run();
    return { id: b.id };
  }
  const result = await db
    .prepare(
      `INSERT INTO blog_posts (related_foundation_id, slug, title, hook, body_md, dedup_criteria, seo_title, seo_description, faq_json, tags, status, published_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`
    )
    .bind(
      b.related_foundation_id ?? null, b.slug, b.title, b.hook ?? null, b.body_md,
      b.dedup_criteria ?? null, b.seo_title ?? null, b.seo_description ?? null,
      b.faq_json ?? null, b.tags ?? null, b.status ?? 'draft', b.published_at ?? null
    )
    .run();
  return { id: result.meta.last_row_id as number };
}

export async function adminDeleteBlogPost(db: D1Database, id: number) {
  await db.prepare(`DELETE FROM blog_posts WHERE id = ?`).bind(id).run();
}

export async function adminUpsertTutorial(db: D1Database, t: Partial<Tutorial> & { slug: string; device: string }) {
  if (t.id) {
    await db
      .prepare(
        `UPDATE tutorials SET slug=?, title=?, device=?, level=?, order_index=?, description=?, github_path=?, body_md=?, seo_title=?, seo_description=?, faq_json=?, tags=?, status=?, updated_at=datetime('now') WHERE id=?`
      )
      .bind(
        t.slug, t.title, t.device, t.level ?? 'beginner', t.order_index ?? null, t.description ?? null,
        t.github_path ?? null, t.body_md, t.seo_title ?? null, t.seo_description ?? null,
        t.faq_json ?? null, t.tags ?? null, t.status ?? 'draft', t.id
      )
      .run();
    return { id: t.id };
  }
  const result = await db
    .prepare(
      `INSERT INTO tutorials (slug, title, device, level, order_index, description, github_path, body_md, seo_title, seo_description, faq_json, tags, status, created_at, updated_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'), datetime('now'))`
    )
    .bind(
      t.slug, t.title, t.device, t.level ?? 'beginner', t.order_index ?? null, t.description ?? null,
      t.github_path ?? null, t.body_md, t.seo_title ?? null, t.seo_description ?? null,
      t.faq_json ?? null, t.tags ?? null, t.status ?? 'draft'
    )
    .run();
  return { id: result.meta.last_row_id as number };
}

export async function adminDeleteTutorial(db: D1Database, id: number) {
  await db.prepare(`DELETE FROM tutorials WHERE id = ?`).bind(id).run();
}

export async function adminGetStorySourceUrl(db: D1Database, id: number): Promise<string | null> {
  const row = await db.prepare(`SELECT source_url FROM stories WHERE id = ?`).bind(id).first<{ source_url: string }>();
  return row?.source_url ?? null;
}

export async function adminSetStoryStatus(db: D1Database, id: number, status: 'published' | 'rejected') {
  await db.prepare(`UPDATE stories SET status = ? WHERE id = ?`).bind(status, id).run();
}
