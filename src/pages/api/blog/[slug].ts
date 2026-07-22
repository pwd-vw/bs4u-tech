import type { APIRoute } from 'astro';
import { getDb } from '../../../lib/db';
import { getBlogPost } from '../../../lib/content';
import { json, jsonError } from '../../../lib/adminAuth';

export const prerender = false;

export const GET: APIRoute = async ({ params, locals }) => {
  const result = await getBlogPost(getDb(locals), params.slug!);
  if (!result) return jsonError('Not found', 404);
  return json(result);
};
