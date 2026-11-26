import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { adminListStories, adminSetStoryStatus } from '../../../lib/content';
import { requireCmsAdmin, unauthorized, json, jsonError, d1ErrorResponse } from '../../../lib/adminAuth';

export const prerender = false;

export const GET: APIRoute = async ({ request }) => {
  if (!(await requireCmsAdmin(request, env))) return unauthorized();
  const status = new URL(request.url).searchParams.get('status') || undefined;
  const stories = await adminListStories(env.DB, status);
  return json({ stories });
};

/** Approve or reject a pending story. Body: { id, action: 'approve' | 'reject' } */
export const POST: APIRoute = async ({ request }) => {
  if (!(await requireCmsAdmin(request, env))) return unauthorized();
  const body = await request.json().catch(() => null);
  if (!body?.id || !['approve', 'reject'].includes(body?.action)) {
    return jsonError('id and action ("approve" | "reject") are required');
  }
  try {
    await adminSetStoryStatus(env.DB, Number(body.id), body.action === 'approve' ? 'published' : 'rejected');
    return json({ ok: true });
  } catch (err) {
    return d1ErrorResponse(err);
  }
};
