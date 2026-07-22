// Shared Bearer-token auth for every /api/admin/* endpoint. Same pattern as the
// old functions/api/admin/media.ts (ADMIN_TOKEN secret), now reused by every
// admin CRUD endpoint instead of being copy-pasted per file.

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
