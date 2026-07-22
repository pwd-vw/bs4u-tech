import type { APIRoute } from 'astro';
import { getDb } from '../../../lib/db';
import { listBlogPosts } from '../../../lib/content';
import { json } from '../../../lib/adminAuth';

export const prerender = false;

export const GET: APIRoute = async ({ locals }) => {
  const posts = await listBlogPosts(getDb(locals));
  return json({ posts });
};
