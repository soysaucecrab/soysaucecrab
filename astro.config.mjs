// @ts-check
import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';

// Static personal site for zinu.kim, deployed on Cloudflare.
// (The blog lives in its own repo at blog.zinu.kim.)
export default defineConfig({
  site: 'https://zinu.kim',
  output: 'static',
  trailingSlash: 'ignore',
  build: { format: 'directory' },
  integrations: [sitemap()],
});
