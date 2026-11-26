// CMS admin auth for every /api/admin/* endpoint, delegated to auth.bs4u-tech.com
// (bs4u-auth). It issues the bs4u_session cookie (Domain=.bs4u-tech.com, HttpOnly)
// carrying role + admin_scopes; access here requires role === 'super_admin' or
// admin_scopes containing 'www'. Replaces the old shared ADMIN_TOKEN bearer secret.

const SESSION_COOKIE = 'bs4u_session';

function getCookie(request: Request, name: string): string | null {
  const header = request.headers.get('Cookie') ?? '';
  for (const part of header.split(';')) {
    const [k, ...v] = part.trim().split('=');
    if (k.trim() === name) return v.join('=');
  }
  return null;
}

function b64uDecode(s: string): Uint8Array<ArrayBuffer> {
  const p = s.replace(/-/g, '+').replace(/_/g, '/') + '=='.slice(0, (4 - s.length % 4) % 4);
  return Uint8Array.from(atob(p), c => c.charCodeAt(0)) as Uint8Array<ArrayBuffer>;
}

async function jwtVerify(token: string, secret: string): Promise<Record<string, unknown> | null> {
  try {
    const [header, body, sig] = token.split('.');
    if (!header || !body || !sig) return null;
    const enc = new TextEncoder();
    const key = await crypto.subtle.importKey('raw', enc.encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['verify']);
    const ok = await crypto.subtle.verify('HMAC', key, b64uDecode(sig), enc.encode(`${header}.${body}`));
    if (!ok) return null;
    const payload = JSON.parse(new TextDecoder().decode(b64uDecode(body))) as Record<string, unknown>;
    if (typeof payload.exp === 'number' && payload.exp < Math.floor(Date.now() / 1000)) return null;
    return payload;
  } catch { return null; }
}

export interface SessionUser {
  id: string; email: string; name: string; role: string; admin_scopes: string[];
}

export async function getSessionUser(request: Request, env: { JWT_SECRET: string }): Promise<SessionUser | null> {
  const token = getCookie(request, SESSION_COOKIE);
  if (!token) return null;
  const payload = await jwtVerify(token, env.JWT_SECRET);
  if (!payload?.sub) return null;
  return {
    id: payload.sub as string,
    email: payload.email as string,
    name: payload.name as string,
    role: (payload.role as string) ?? 'free',
    admin_scopes: Array.isArray(payload.admin_scopes) ? payload.admin_scopes as string[] : [],
  };
}

export function isCmsAdmin(user: SessionUser): boolean {
  return user.role === 'super_admin' || user.admin_scopes.includes('www');
}

// Used by /api/admin/* route handlers (Bearer-token-free — same-origin cookie check).
export async function requireCmsAdmin(request: Request, env: { JWT_SECRET: string }): Promise<boolean> {
  const user = await getSessionUser(request, env);
  return !!user && isCmsAdmin(user);
}

// Generic shared-secret Bearer auth — unrelated to the CMS admin session above.
// Used for machine-to-machine calls (e.g. Spoke → Hub story submission via
// SPOKE_SHARED_TOKEN), where there's no logged-in bs4u-auth user at all.
export function isAuthorized(request: Request, expectedToken: string | undefined): boolean {
  if (!expectedToken) return false;
  const auth = request.headers.get('Authorization') || '';
  const token = auth.startsWith('Bearer ') ? auth.slice(7) : '';
  return token.length > 0 && token === expectedToken;
}

export function unauthorized(): Response {
  return new Response(JSON.stringify({ error: 'Unauthorized' }), {
    status: 401,
    headers: { 'Content-Type': 'application/json' },
  });
}

export function jsonError(message: string, status = 400): Response {
  return new Response(JSON.stringify({ error: message }), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

export function json(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

// D1 throws raw SQLite errors (e.g. "D1_ERROR: UNIQUE constraint failed: subjects.slug")
// that would otherwise surface as an opaque 500 with no body. Translate the common
// cases into a message the admin UI can show in its alert().
export function d1ErrorResponse(err: unknown): Response {
  const message = err instanceof Error ? err.message : String(err);
  if (message.includes('UNIQUE constraint failed')) {
    const column = message.split('UNIQUE constraint failed:')[1]?.trim();
    return jsonError(`ข้อมูลซ้ำกับที่มีอยู่แล้ว (${column || 'ค่านี้ต้องไม่ซ้ำ'})`, 409);
  }
  if (message.includes('FOREIGN KEY constraint failed')) {
    return jsonError('อ้างอิงรายการที่ไม่มีอยู่จริง (ตรวจสอบ subject/foundation ที่เลือก)', 400);
  }
  return jsonError(`บันทึกไม่สำเร็จ: ${message}`, 500);
}
