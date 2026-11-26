import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { getDb } from '../../../lib/db';
import { adminListTutorials, adminUpsertTutorial, adminDeleteTutorial } from '../../../lib/content';
import { requireCmsAdmin, unauthorized, json, jsonError, d1ErrorResponse } from '../../../lib/adminAuth';

export const prerender = false;

export const GET: APIRoute = async ({ request }) => {
  if (!(await requireCmsAdmin(request, env))) return unauthorized();
  const tutorials = await adminListTutorials(env.DB);
  return json({ tutorials });
};

export const POST: APIRoute = async ({ request, locals }) => {
  if (!(await requireCmsAdmin(request, env))) return unauthorized();
  const body = await request.json().catch(() => null);
  if (!body?.slug || !body?.title || !body?.device || !body?.body_md) {
    return jsonError('slug, title, device, and body_md are required');
  }
  try {
    const result = await adminUpsertTutorial(getDb(locals), body);
    return json(result, body.id ? 200 : 201);
  } catch (err) {
    return d1ErrorResponse(err);
  }
};

export const DELETE: APIRoute = async ({ request }) => {
  if (!(await requireCmsAdmin(request, env))) return unauthorized();
  const id = new URL(request.url).searchParams.get('id');
  if (!id) return jsonError('Missing id');
  await adminDeleteTutorial(env.DB, Number(id));
  return new Response(null, { status: 204 });
};
