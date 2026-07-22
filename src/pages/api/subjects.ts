import type { APIRoute } from 'astro';
import { getDb } from '../../lib/db';
import { listSubjects } from '../../lib/content';
import { json } from '../../lib/adminAuth';

export const prerender = false;

export const GET: APIRoute = async ({ locals }) => {
  const subjects = await listSubjects(getDb(locals));
  return json({ subjects });
};
