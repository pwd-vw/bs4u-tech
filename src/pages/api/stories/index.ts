import type { APIRoute } from 'astro';
import { getDb } from '../../../lib/db';
import { listPublishedStories } from '../../../lib/content';
import { json } from '../../../lib/adminAuth';

export const prerender = false;

export const GET: APIRoute = async ({ locals }) => {
  const stories = await listPublishedStories(getDb(locals));
  return json({ stories });
};
