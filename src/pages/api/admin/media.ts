/**
 * Admin media API — list / upload / delete objects in the MEDIA_BUCKET R2 bucket.
 * Auth: bs4u-auth shared session cookie (super_admin role, or 'www' admin_scopes) — see requireCmsAdmin.
 * Objects are keyed as `{track}/{slug}/{filename}` so the key alone carries track + slug.
 * JPEG/PNG uploads are transcoded to WebP on the way in to keep storage small; SVG and GIF
 * are stored as-is (SVG is already tiny and vector, GIF may be animated — Photon would flatten it).
 */
import type { APIRoute } from 'astro';
import { env } from 'cloudflare:workers';
// @ts-ignore — Cloudflare Workers/Pages resolve workerd entry
import { PhotonImage } from '@cf-wasm/photon/workerd';
import { requireCmsAdmin, unauthorized, jsonError, json } from '../../../lib/adminAuth';

export const prerender = false;

const TRACKS = ['foundations', 'tools', 'blog', 'tutorials', 'stories', 'courses'] as const;
const MAX_SIZE = 8 * 1024 * 1024; // 8MB
const ALLOWED_TYPES = new Set(['image/jpeg', 'image/png', 'image/webp', 'image/svg+xml', 'image/gif']);
const TRANSCODABLE_TYPES = new Set(['image/jpeg', 'image/png']);
// นามสกุลไฟล์กำหนดจากชนิดที่ตรวจแล้ว ไม่ใช้นามสกุลจากชื่อไฟล์ของผู้อัปโหลด
const KEPT_EXTENSIONS: Record<string, string> = { 'image/webp': '.webp', 'image/gif': '.gif', 'image/svg+xml': '.svg' };

function slugify(input: string): string {
  return input
    .trim()
    .toLowerCase()
    .replace(/\.[^.]+$/, '')
    .replace(/[^a-z0-9-_]+/g, '-')
    .replace(/-+/g, '-')
    .replace(/^-|-$/g, '');
}

/** Transcodes JPEG/PNG to WebP via Photon; other types pass through untouched. */
async function prepareUpload(
  file: File
): Promise<{ bytes: Uint8Array | ArrayBuffer; contentType: string; extension: string }> {
  if (!TRANSCODABLE_TYPES.has(file.type)) {
    return { bytes: await file.arrayBuffer(), contentType: file.type, extension: KEPT_EXTENSIONS[file.type] ?? '' };
  }
  const bytes = new Uint8Array(await file.arrayBuffer());
  const img = PhotonImage.new_from_byteslice(bytes);
  try {
    const webpBytes = img.get_bytes_webp();
    return { bytes: webpBytes, contentType: 'image/webp', extension: '.webp' };
  } finally {
    img.free();
  }
}

function toMediaItem(obj: R2Object, baseUrl: string) {
  const [track = '', slug = '', ...rest] = obj.key.split('/');
  const filename = rest.join('/') || slug;
  const url = `${baseUrl.replace(/\/$/, '')}/${obj.key}`;
  return {
    key: obj.key,
    url,
    filename,
    track,
    slug,
    size: obj.size,
    uploaded: obj.uploaded instanceof Date ? obj.uploaded.toISOString() : obj.uploaded,
    contentType: obj.httpMetadata?.contentType || '',
    markdown: `![${filename}](${url})`,
  };
}

export const GET: APIRoute = async ({ request }) => {
  if (!(await requireCmsAdmin(request, env))) return unauthorized();

  const url = new URL(request.url);
  const track = url.searchParams.get('track') || '';
  const cursor = url.searchParams.get('cursor') || undefined;
  const prefix = track ? `${track}/` : undefined;

  const listed = await env.MEDIA_BUCKET.list({ prefix, cursor, limit: 100 });
  const items = listed.objects.filter((o) => !o.key.endsWith('/')).map((o) => toMediaItem(o, env.MEDIA_PUBLIC_BASE_URL));

  return json({ items, cursor: listed.truncated ? (listed as any).cursor : null, tracks: TRACKS });
};

export const POST: APIRoute = async ({ request }) => {
  if (!(await requireCmsAdmin(request, env))) return unauthorized();

  const formData = await request.formData();
  const file = formData.get('file') as File | null;
  const track = (formData.get('track') as string) || '';
  const slugRaw = (formData.get('slug') as string) || '';
  const filenameRaw = (formData.get('filename') as string) || '';

  if (!file || !(file instanceof File)) return jsonError('Missing file');
  if (!TRACKS.includes(track as (typeof TRACKS)[number])) {
    return jsonError(`track must be one of: ${TRACKS.join(', ')}`);
  }
  const slug = slugify(slugRaw);
  if (!slug) return jsonError('Missing or invalid slug');
  if (file.size > MAX_SIZE) return jsonError('File too large (max 8MB)', 413);
  const contentType = file.type || 'application/octet-stream';
  if (!ALLOWED_TYPES.has(contentType)) return jsonError(`Unsupported content type: ${contentType}`, 415);

  const { bytes, contentType: finalContentType, extension } = await prepareUpload(file);
  const baseName = filenameRaw ? slugify(filenameRaw) : slugify(file.name);
  if (!baseName) return jsonError('Invalid filename');
  const key = `${track}/${slug}/${baseName}${extension}`;

  // SVG ฝังสคริปต์ได้ และ asset.bs4u-tech.com อยู่ใน *.bs4u-tech.com: บังคับดาวน์โหลดเมื่อเปิดตรง
  // (แท็ก <img> ยังแสดงผลได้ตามปกติ และไม่รันสคริปต์ใน SVG)
  const contentDisposition = finalContentType === 'image/svg+xml' ? 'attachment' : undefined;
  const obj = await env.MEDIA_BUCKET.put(key, bytes, {
    httpMetadata: { contentType: finalContentType, ...(contentDisposition ? { contentDisposition } : {}) },
  });
  return json(toMediaItem(obj, env.MEDIA_PUBLIC_BASE_URL), 201);
};

export const DELETE: APIRoute = async ({ request }) => {
  if (!(await requireCmsAdmin(request, env))) return unauthorized();

  const url = new URL(request.url);
  const key = url.searchParams.get('key');
  if (!key) return jsonError('Missing key');

  await env.MEDIA_BUCKET.delete(key);
  return new Response(null, { status: 204 });
};
