/**
 * Spoke → Hub story submission (claude.md section 6).
 * POST /api/stories/submit, Authorization: Bearer <SPOKE_SHARED_TOKEN>
 * Body: { project_slug, title, summary, metrics?, source_url } — source_url ต้องเป็น https://
 * Lands as status='pending' — an admin must approve it (see /admin/stories)
 * before it shows up on the public /stories page.
 */
import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getDb } from '../../../lib/db';
import { insertPendingStory, type StorySubmission } from '../../../lib/content';
import { isAuthorized, unauthorized, jsonError, json } from '../../../lib/adminAuth';
import { safeHttpsUrl } from '../../../lib/safeUrl';

const isText = (v: unknown): v is string => typeof v === 'string' && v.trim().length > 0;

export const prerender = false;

export const POST: APIRoute = async ({ request }) => {
  if (!isAuthorized(request, env.SPOKE_SHARED_TOKEN)) return unauthorized();

  let body: Partial<StorySubmission>;
  try {
    body = await request.json();
  } catch {
    return jsonError('Invalid JSON body');
  }
  if (!body || typeof body !== 'object') return jsonError('Invalid JSON body');

  const { project_slug, title, summary, source_url, metrics } = body;
  if (!project_slug || !title || !summary || !source_url) {
    return jsonError('project_slug, title, summary, and source_url are required');
  }
  if (!isText(project_slug) || !isText(title) || !isText(summary)) {
    return jsonError('project_slug, title, and summary must be non-empty strings');
  }
  if (metrics !== undefined && metrics !== null && (typeof metrics !== 'object' || Array.isArray(metrics))) {
    return jsonError('metrics must be an object');
  }
  const safeSourceUrl = safeHttpsUrl(source_url);
  if (!safeSourceUrl) return jsonError('source_url must be an absolute https:// URL');

  const result = await insertPendingStory(getDb(), {
    project_slug,
    title,
    summary,
    source_url: safeSourceUrl,
    metrics: metrics as Record<string, unknown> | undefined,
  });
  if (!result) return jsonError(`Unknown project_slug: ${project_slug}`, 404);

  return json({ id: result.id, status: 'pending' }, 201);
};
