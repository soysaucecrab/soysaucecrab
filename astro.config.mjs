// @ts-check
import { defineConfig } from 'astro/config';
import markdoc from '@astrojs/markdoc';
import sitemap from '@astrojs/sitemap';
import react from '@astrojs/react';
import keystatic from '@keystatic/astro';

// Keystatic (local mode) is an authoring tool — load it only during `astro dev`
// so the production build stays fully static (no SSR routes, no adapter).
const dev = process.env.npm_lifecycle_event === 'dev';

// Static personal site for zinu.kim, deployed on Cloudflare Pages.
export default defineConfig({
  site: 'https://zinu.kim',
  output: 'static',
  trailingSlash: 'ignore',
  build: { format: 'directory' },
  integrations: [markdoc(), sitemap(), ...(dev ? [react(), keystatic()] : [])],
  // Let Astro's Vite plugin resolve `astro:env/server` for Keystatic's API
  // route instead of esbuild pre-bundling it (dev-only Keystatic).
  vite: { optimizeDeps: { exclude: ['@keystatic/astro'] } },
});
