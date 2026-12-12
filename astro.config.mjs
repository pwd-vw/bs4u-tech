import { defineConfig } from 'astro/config';
import cloudflare from '@astrojs/cloudflare';

// https://astro.build/config
export default defineConfig({
  output: 'server',
  adapter: cloudflare({ imageService: 'passthrough' }),
  site: 'https://www.bs4u-tech.com',
  integrations: [],
  redirects: {
    '/learn': '/courses/computer-vision/',
    '/tools/image-filter': '/tools/computer-vision/image-filter',
    '/blog/21-opencv-python-basics-image-processing': '/courses/computer-vision/21-opencv-python-basics-image-processing/',
  },
});
