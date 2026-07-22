import type { APIRoute } from 'astro';
import { getDb } from '../../../lib/db';
import { adminListTools, adminUpsertTool, adminDeleteTool } from '../../../lib/content';
import { isAuthorized, unauthorized, json, jsonError, d1ErrorResponse } from '../../../lib/adminAuth';

export const prerender = false;

export const GET: APIRoute = async ({ request, locals }) => {
  const env = locals.runtime.env;
  if (!isAuthorized(request, env.ADMIN_TOKEN)) return unauthorized();
  const tools = await adminListTools(env.DB);
  return json({ tools });
};

export const POST: APIRoute = async ({ request, locals }) => {
  const env = locals.runtime.env;
  if (!isAuthorized(request, env.ADMIN_TOKEN)) return unauthorized();
  const body = await request.json().catch(() => null);
  if (!body?.subject_id || !body?.slug || !body?.title) {
    return jsonError('subject_id, slug, and title are required');
  }
  try {
    const result = await adminUpsertTool(getDb(locals), body);
    return json(result, body.id ? 200 : 201);
  } catch (err) {
    return d1ErrorResponse(err);
  }
};

export const DELETE: APIRoute = async ({ request, locals }) => {
  const env = locals.runtime.env;
  if (!isAuthorized(request, env.ADMIN_TOKEN)) return unauthorized();
  const id = new URL(request.url).searchParams.get('id');
  if (!id) return jsonError('Missing id');
  await adminDeleteTool(env.DB, Number(id));
  return new Response(null, { status: 204 });
};
