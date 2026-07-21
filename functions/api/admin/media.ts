/**
 * Admin media API — list / upload / delete objects in the MEDIA_BUCKET R2 bucket.
 * Auth: Authorization: Bearer <ADMIN_TOKEN> (set via `wrangler pages secret put ADMIN_TOKEN`).
 * Objects are keyed as `{track}/{slug}/{filename}` so the key alone carries track + slug.
 */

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
    .replace(/[^a-z0-9-_]+/g, "-")
    .replace(/-+/g, "-")
    .replace(/^-|-$/g, "");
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

  const safeFilename = slugify(file.name.replace(/\.[^.]+$/, "")) + (file.name.match(/\.[^.]+$/)?.[0]?.toLowerCase() || "");
  const key = `${track}/${slug}/${safeFilename || file.name}`;

  const obj = await env.MEDIA_BUCKET.put(key, await file.arrayBuffer(), {
    httpMetadata: { contentType },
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
