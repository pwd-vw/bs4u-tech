/**
 * Spoke → Hub story submission (claude.md section 6).
 * POST /api/stories/submit, Authorization: Bearer <SPOKE_SHARED_TOKEN>
 * Body: { project_slug, title, summary, metrics?, source_url }
 * Lands as status='pending' — an admin must approve it (see /admin/stories)
 * before it shows up on the public /stories page.
 */
import type { APIRoute } from 'astro';
import { getDb } from '../../../lib/db';
import { insertPendingStory, type StorySubmission } from '../../../lib/content';
import { isAuthorized, unauthorized, jsonError, json } from '../../../lib/adminAuth';

export const prerender = false;

export const POST: APIRoute = async ({ request, locals }) => {
  const env = locals.runtime.env;
  if (!isAuthorized(request, env.SPOKE_SHARED_TOKEN)) return unauthorized();

  let body: Partial<StorySubmission>;
  try {
    body = await request.json();
  } catch {
    return jsonError('Invalid JSON body');
  }

  const { project_slug, title, summary, source_url, metrics } = body;
  if (!project_slug || !title || !summary || !source_url) {
    return jsonError('project_slug, title, summary, and source_url are required');
  }

  const result = await insertPendingStory(getDb(locals), {
    project_slug,
    title,
    summary,
    source_url,
    metrics: metrics as Record<string, unknown> | undefined,
  });
  if (!result) return jsonError(`Unknown project_slug: ${project_slug}`, 404);

  return json({ id: result.id, status: 'pending' }, 201);
};
