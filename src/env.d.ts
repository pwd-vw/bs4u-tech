/// <reference path="../.astro/types.d.ts" />
/// <reference types="@cloudflare/workers-types" />
import type { Runtime } from '@astrojs/cloudflare';

interface CloudflareEnv {
  DB: D1Database;
  MEDIA_BUCKET: R2Bucket;
  MEDIA_PUBLIC_BASE_URL: string;
  SPOKE_SHARED_TOKEN: string;
  // Shared with auth.bs4u-tech.com (bs4u-auth) — verifies the bs4u_session
  // cookie so CMS admin access can be granted via super_admin / admin_scopes there.
  JWT_SECRET: string;
  // Bearer secret for external AI-agent sessions submitting draft content via
  // /api/agent/{foundations,tools,blog,tutorials}/submit. Scoped to content
  // creation only (always lands as status='draft') — separate from ADMIN_TOKEN/
  // JWT_SECRET/SPOKE_SHARED_TOKEN so it can be revoked independently.
  CONTENT_AGENT_TOKEN: string;
  // LMS ระยะ 2 — piwd-os (Service Binding) + shared secret ของ /internal/* (src/lib/piwd.ts)
  PIWD: Fetcher;
  INTERNAL_API_KEY: string;
}

declare global {
  namespace App {
    interface Locals extends Runtime<CloudflareEnv> {}
  }
}
