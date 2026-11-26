/**
 * External AI-agent -> Hub draft submission for foundation articles.
 * POST /api/agent/foundations/submit, Authorization: Bearer <CONTENT_AGENT_TOKEN>
 * Body: { subject_slug, slug, title, body_md, summary?, order_index?, colab_url?,
 *         github_url?, seo_title?, seo_description?, faq_json?, tags? }
 * Always lands as status='draft' — an admin must publish it from /admin/content
 * before it appears on the public site. Create-only: any id/status in the body
 * is ignored so a bearer-token caller can never overwrite or publish existing rows.
 */
import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getDb } from '../../../../lib/db';
import { getSubject, adminUpsertFoundationArticle } from '../../../../lib/content';
import { isAuthorized, unauthorized, jsonError, json, d1ErrorResponse } from '../../../../lib/adminAuth';

export const prerender = false;

export const POST: APIRoute = async ({ request, locals }) => {
  if (!isAuthorized(request, env.CONTENT_AGENT_TOKEN)) return unauthorized();

  const body = await request.json().catch(() => null);
  if (!body?.subject_slug || !body?.slug || !body?.title || !body?.body_md) {
    return jsonError('subject_slug, slug, title, and body_md are required');
  }

  const db = getDb(locals);
  const subject = await getSubject(db, body.subject_slug);
  if (!subject) return jsonError(`Unknown subject_slug: ${body.subject_slug}`, 404);

  try {
    const result = await adminUpsertFoundationArticle(db, {
      subject_id: subject.id,
      slug: body.slug,
      title: body.title,
      body_md: body.body_md,
      summary: body.summary,
      order_index: body.order_index,
      colab_url: body.colab_url,
      github_url: body.github_url,
      seo_title: body.seo_title,
      seo_description: body.seo_description,
      faq_json: body.faq_json,
      tags: body.tags,
      status: 'draft',
    });
    return json({ ...result, status: 'draft' }, 201);
  } catch (err) {
    return d1ErrorResponse(err);
  }
};
