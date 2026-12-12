/**
 * External AI-agent -> Hub draft submission (บล็อกเดิม → โพสต์ "จากทีมงาน" ใน /showcase ตั้งแต่ LMS ระยะ C)
 * POST /api/agent/blog/submit, Authorization: Bearer <CONTENT_AGENT_TOKEN>
 * Body: { slug, title, body_md, hook?, seo_title?, seo_description?, faq_json?, tags?, course_id?, mission_id? }
 * ลงเป็น status='draft' เสมอ — แอดมินกดเผยแพร่ที่ /admin/posts/ (แท็บ "ร่างจากทีมงาน/AI")
 * สร้างได้อย่างเดียว: slug ซ้ำ = 409 · ฟิลด์ id/status ใน body ไม่มีผล
 */
import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { isAuthorized, unauthorized, jsonError, json, d1ErrorResponse } from '../../../../lib/adminAuth';
import { createTeamDraft } from '../../../../lib/ugc';

export const prerender = false;

export const POST: APIRoute = async ({ request }) => {
  if (!isAuthorized(request, env.CONTENT_AGENT_TOKEN)) return unauthorized();
  const body = await request.json().catch(() => null);
  if (!body || typeof body !== 'object') return jsonError('slug, title, and body_md are required');
  try {
    const r = await createTeamDraft(env.DB, body);
    if (!r.ok) return jsonError(r.error, r.status);
    return json({ id: r.id, slug: r.slug, status: 'draft', url: `/showcase/${r.id}/` }, 201);
  } catch (err) {
    return d1ErrorResponse(err);
  }
};
