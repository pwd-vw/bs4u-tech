/// <reference path="../.astro/types.d.ts" />
/// <reference types="@cloudflare/workers-types" />
import type { Runtime } from '@astrojs/cloudflare';

interface CloudflareEnv {
  DB: D1Database;
  MEDIA_BUCKET: R2Bucket;
  MEDIA_PUBLIC_BASE_URL: string;
  ADMIN_TOKEN: string;
  SPOKE_SHARED_TOKEN: string;
}

declare global {
  namespace App {
    interface Locals extends Runtime<CloudflareEnv> {}
  }
}
