import type { APIRoute } from 'astro';
import { getDb } from '../../../lib/db';
import { listSubjects, adminUpsertSubject } from '../../../lib/content';
import { isAuthorized, unauthorized, json, jsonError } from '../../../lib/adminAuth';

export const prerender = false;

export const GET: APIRoute = async ({ request, locals }) => {
  const env = locals.runtime.env;
  if (!isAuthorized(request, env.ADMIN_TOKEN)) return unauthorized();
  const subjects = await listSubjects(env.DB);
  return json({ subjects });
};

export const POST: APIRoute = async ({ request, locals }) => {
  const env = locals.runtime.env;
  if (!isAuthorized(request, env.ADMIN_TOKEN)) return unauthorized();
  const body = await request.json().catch(() => null);
  if (!body?.slug || !body?.name_th || !body?.name_en) {
    return jsonError('slug, name_th, and name_en are required');
  }
  const result = await adminUpsertSubject(getDb(locals), body);
  return json(result, body.id ? 200 : 201);
};

export const DELETE: APIRoute = async ({ request, locals }) => {
  const env = locals.runtime.env;
  if (!isAuthorized(request, env.ADMIN_TOKEN)) return unauthorized();
  const id = new URL(request.url).searchParams.get('id');
  if (!id) return jsonError('Missing id');
  await env.DB.prepare('UPDATE subjects SET status = ? WHERE id = ?').bind('archived', id).run();
  return new Response(null, { status: 204 });
};
