import type { APIContext } from 'astro';
// Astro v6 removed Astro.locals.runtime.env — bindings now come from the
// Workers runtime's own module instead. The `_locals` param is kept (unused)
// so every call site (getDb(Astro.locals) / getDb(locals)) stays unchanged.
import { env } from 'cloudflare:workers';

export function getEnv(_locals?: APIContext['locals'] | App.Locals) {
  return env;
}

export function getDb(_locals?: APIContext['locals'] | App.Locals): D1Database {
  return env.DB;
}
