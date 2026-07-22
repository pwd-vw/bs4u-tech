import type { APIRoute } from 'astro';
import { getDb } from '../../../lib/db';
import { listFoundationArticles } from '../../../lib/content';
import { json } from '../../../lib/adminAuth';

export const prerender = false;

export const GET: APIRoute = async ({ params, locals }) => {
  const articles = await listFoundationArticles(getDb(locals), params.subject!);
  return json({ articles });
};
