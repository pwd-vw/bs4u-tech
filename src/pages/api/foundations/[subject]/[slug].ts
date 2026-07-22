import type { APIRoute } from 'astro';
import { getDb } from '../../../../lib/db';
import { getFoundationArticle } from '../../../../lib/content';
import { json, jsonError } from '../../../../lib/adminAuth';

export const prerender = false;

export const GET: APIRoute = async ({ params, locals }) => {
  const result = await getFoundationArticle(getDb(locals), params.subject!, params.slug!);
  if (!result) return jsonError('Not found', 404);
  return json(result);
};
