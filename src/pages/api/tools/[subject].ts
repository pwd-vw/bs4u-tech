import type { APIRoute } from 'astro';
import { getDb } from '../../../lib/db';
import { listTools } from '../../../lib/content';
import { json } from '../../../lib/adminAuth';

export const prerender = false;

export const GET: APIRoute = async ({ params, locals }) => {
  const tools = await listTools(getDb(locals), params.subject!);
  return json({ tools });
};
