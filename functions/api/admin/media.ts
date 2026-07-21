/**
 * Admin media API — list / upload / delete objects in the MEDIA_BUCKET R2 bucket.
 * Auth: Authorization: Bearer <ADMIN_TOKEN> (set via `wrangler pages secret put ADMIN_TOKEN`).
 * Objects are keyed as `{track}/{slug}/{filename}` so the key alone carries track + slug.
 * JPEG/PNG uploads are transcoded to WebP on the way in to keep storage small; SVG and GIF
 * are stored as-is (SVG is already tiny and vector, GIF may be animated — Photon would flatten it).
 */

// @ts-ignore — Cloudflare Workers/Pages resolve workerd entry
import { PhotonImage } from "@cf-wasm/photon/workerd";

const TRACKS = ["learn", "blog", "tutorials", "stories"] as const;
const MAX_SIZE = 8 * 1024 * 1024; // 8MB
const ALLOWED_TYPES = new Set(["image/jpeg", "image/png", "image/webp", "image/svg+xml", "image/gif"]);

function isAuthorized(request: Request, env: Env): boolean {
  if (!env.ADMIN_TOKEN) return false;
  const auth = request.headers.get("Authorization") || "";
  const token = auth.startsWith("Bearer ") ? auth.slice(7) : "";
  return token.length > 0 && token === env.ADMIN_TOKEN;
}

function unauthorized(): Response {
  return new Response(JSON.stringify({ error: "Unauthorized" }), {
    status: 401,
    headers: { "Content-Type": "application/json" },
  });
}

function slugify(input: string): string {
  return input
    .trim()
    .toLowerCase()
    .replace(/\.[^.]+$/, "") // drop any extension the user typed by mistake
    .replace(/[^a-z0-9-_]+/g, "-")
    .replace(/-+/g, "-")
    .replace(/^-|-$/g, "");
}

const TRANSCODABLE_TYPES = new Set(["image/jpeg", "image/png"]);

/** Transcodes JPEG/PNG to WebP via Photon; other types pass through untouched. */
async function prepareUpload(
  file: File
): Promise<{ bytes: Uint8Array | ArrayBuffer; contentType: string; extension: string }> {
  if (!TRANSCODABLE_TYPES.has(file.type)) {
    const ext = file.name.match(/\.[^.]+$/)?.[0]?.toLowerCase() || "";
    return { bytes: await file.arrayBuffer(), contentType: file.type, extension: ext };
  }

  const bytes = new Uint8Array(await file.arrayBuffer());
  const img = PhotonImage.new_from_byteslice(bytes);
  try {
    const webpBytes = img.get_bytes_webp();
    return { bytes: webpBytes, contentType: "image/webp", extension: ".webp" };
  } finally {
    img.free();
  }
}

function toMediaItem(obj: R2Object, baseUrl: string) {
  const [track = "", slug = "", ...rest] = obj.key.split("/");
  const filename = rest.join("/") || slug;
  const url = `${baseUrl.replace(/\/$/, "")}/${obj.key}`;
  return {
    key: obj.key,
    url,
    filename,
    track,
    slug,
    size: obj.size,
    uploaded: obj.uploaded instanceof Date ? obj.uploaded.toISOString() : obj.uploaded,
    contentType: obj.httpMetadata?.contentType || "",
    markdown: `![${filename}](${url})`,
  };
}

export const onRequestGet: PagesFunction = async (context) => {
  const { request, env } = context;
  if (!isAuthorized(request, env)) return unauthorized();

  const url = new URL(request.url);
  const track = url.searchParams.get("track") || "";
  const cursor = url.searchParams.get("cursor") || undefined;
  const prefix = track ? `${track}/` : undefined;

  const listed = await env.MEDIA_BUCKET.list({ prefix, cursor, limit: 100 });
  const items = listed.objects
    .filter((o) => !o.key.endsWith("/"))
    .map((o) => toMediaItem(o, env.MEDIA_PUBLIC_BASE_URL));

  return new Response(
    JSON.stringify({ items, cursor: listed.truncated ? listed.cursor : null, tracks: TRACKS }),
    { headers: { "Content-Type": "application/json" } }
  );
};

export const onRequestPost: PagesFunction = async (context) => {
  const { request, env } = context;
  if (!isAuthorized(request, env)) return unauthorized();

  const formData = await request.formData();
  const file = formData.get("file") as File | null;
  const track = (formData.get("track") as string) || "";
  const slugRaw = (formData.get("slug") as string) || "";
  const filenameRaw = (formData.get("filename") as string) || "";

  if (!file || !(file instanceof File)) {
    return new Response(JSON.stringify({ error: "Missing file" }), { status: 400 });
  }
  if (!TRACKS.includes(track as (typeof TRACKS)[number])) {
    return new Response(JSON.stringify({ error: `track must be one of: ${TRACKS.join(", ")}` }), { status: 400 });
  }
  const slug = slugify(slugRaw);
  if (!slug) {
    return new Response(JSON.stringify({ error: "Missing or invalid slug" }), { status: 400 });
  }
  if (file.size > MAX_SIZE) {
    return new Response(JSON.stringify({ error: "File too large (max 8MB)" }), { status: 413 });
  }
  const contentType = file.type || "application/octet-stream";
  if (!ALLOWED_TYPES.has(contentType)) {
    return new Response(JSON.stringify({ error: `Unsupported content type: ${contentType}` }), { status: 415 });
  }

  const { bytes, contentType: finalContentType, extension } = await prepareUpload(file);

  const baseName = filenameRaw ? slugify(filenameRaw) : slugify(file.name);
  if (!baseName) {
    return new Response(JSON.stringify({ error: "Invalid filename" }), { status: 400 });
  }
  const key = `${track}/${slug}/${baseName}${extension}`;

  const obj = await env.MEDIA_BUCKET.put(key, bytes, {
    httpMetadata: { contentType: finalContentType },
  });

  return new Response(JSON.stringify(toMediaItem(obj, env.MEDIA_PUBLIC_BASE_URL)), {
    status: 201,
    headers: { "Content-Type": "application/json" },
  });
};

export const onRequestDelete: PagesFunction = async (context) => {
  const { request, env } = context;
  if (!isAuthorized(request, env)) return unauthorized();

  const url = new URL(request.url);
  const key = url.searchParams.get("key");
  if (!key) {
    return new Response(JSON.stringify({ error: "Missing key" }), { status: 400 });
  }

  await env.MEDIA_BUCKET.delete(key);
  return new Response(null, { status: 204 });
};
