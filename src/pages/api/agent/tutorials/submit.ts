/**
 * External AI-agent -> Hub draft submission for hardware tutorials.
 * POST /api/agent/tutorials/submit, Authorization: Bearer <CONTENT_AGENT_TOKEN>
 * Body: { slug, title, device, body_md, level?, order_index?, description?,
 *         github_path?, seo_title?, seo_description?, faq_json?, tags? }
 * Always lands as status='draft' — an admin must publish it from /admin/content
 * before it appears on the public site. Create-only: any id/status in the body
 * is ignored so a bearer-token caller can never overwrite or publish existing rows.
 */
import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getDb } from '../../../../lib/db';
import { adminUpsertTutorial } from '../../../../lib/content';
import { isAuthorized, unauthorized, jsonError, json, d1ErrorResponse } from '../../../../lib/adminAuth';

export const prerender = false;

export const POST: APIRoute = async ({ request, locals }) => {
  if (!isAuthorized(request, env.CONTENT_AGENT_TOKEN)) return unauthorized();

  const body = await request.json().catch(() => null);
  if (!body?.slug || !body?.title || !body?.device || !body?.body_md) {
    return jsonError('slug, title, device, and body_md are required');
  }

  try {
    const result = await adminUpsertTutorial(getDb(locals), {
      slug: body.slug,
      title: body.title,
      device: body.device,
      body_md: body.body_md,
      level: body.level,
      order_index: body.order_index,
      description: body.description,
      github_path: body.github_path,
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
