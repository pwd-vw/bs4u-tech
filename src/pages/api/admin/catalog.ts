import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
import { requireCmsAdmin, unauthorized, json, jsonError } from '../../../lib/adminAuth';
import { piwdFetch, type PiwdEnv } from '../../../lib/piwd';

export const prerender = false;

// ตัวเลือกสินค้าในหน้าแอดมินหลักสูตร — ถาม piwd-os (/internal/catalog/*) ผ่าน Service Binding
// GET ?categories=1 → หมวดหมู่ · GET ?q=&category= → สินค้าที่เผยแพร่ (sku, name, slug, price, stock)
export const GET: APIRoute = async ({ request }) => {
  if (!(await requireCmsAdmin(request, env))) return unauthorized();
  const u = new URL(request.url);
  const path = u.searchParams.has('categories')
    ? '/internal/catalog/categories'
    : `/internal/catalog/products?q=${encodeURIComponent((u.searchParams.get('q') ?? '').slice(0, 80))}&category=${encodeURIComponent((u.searchParams.get('category') ?? '').slice(0, 64))}`;
  const res = await piwdFetch(env as PiwdEnv, path);
  if (!res?.ok) return jsonError('เชื่อมต่อระบบสินค้า (piwd-os) ไม่ได้', 502);
  return json(await res.json());
};
