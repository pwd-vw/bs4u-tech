declare global {
  interface R2Object {
    key: string;
    size: number;
    uploaded: Date;
    httpMetadata?: { contentType?: string };
    httpEtag: string;
  }

  interface R2Objects {
    objects: R2Object[];
    truncated: boolean;
    cursor?: string;
  }

  interface R2Bucket {
    put(
      key: string,
      value: ArrayBuffer | ArrayBufferView | ReadableStream | Blob | string,
      options?: { httpMetadata?: { contentType?: string } }
    ): Promise<R2Object>;
    get(key: string): Promise<{ body: ReadableStream; httpMetadata?: { contentType?: string } } | null>;
    delete(key: string | string[]): Promise<void>;
    list(options?: { prefix?: string; cursor?: string; limit?: number }): Promise<R2Objects>;
  }

  interface Env {
    MEDIA_BUCKET: R2Bucket;
    MEDIA_PUBLIC_BASE_URL: string;
    ADMIN_TOKEN: string;
  }

  type PagesFunction<E = Env> = (
    context: { request: Request; env: E; params: Record<string, string>; [k: string]: unknown }
  ) => Promise<Response> | Response;
}
export {};
