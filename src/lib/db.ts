import type { APIContext } from 'astro';

export function getEnv(locals: APIContext['locals'] | App.Locals) {
  return locals.runtime.env;
}

export function getDb(locals: APIContext['locals'] | App.Locals): D1Database {
  return locals.runtime.env.DB;
}
