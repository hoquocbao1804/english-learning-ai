import { cpSync } from 'node:fs';
import { resolve } from 'node:path';
import { defineConfig } from 'vite';

const src = resolve(import.meta.dirname, 'src');
const dist = resolve(import.meta.dirname, 'dist');
const pages = [
  'index', 'home', 'login', 'register', 'forgot-password', 'oauth-callback', 'onboarding',
  'dashboard', 'features', 'lessons', 'learning', 'exercise', 'practice', 'vocabulary',
  'documents', 'ai-chat', 'reviews', 'profile', 'admin'
];

export default defineConfig({
  root: 'src',
  server: { port: 5173 },
  build: {
    outDir: dist,
    emptyOutDir: true,
    rollupOptions: {
      input: Object.fromEntries(pages.map(p => [p, resolve(src, `${p}.html`)]))
    }
  },
  // JS thuong va partials duoc nap luc chay nen phai copy nguyen sang dist
  plugins: [{
    name: 'copy-static-assets',
    closeBundle() {
      cpSync(resolve(src, 'assets'), resolve(dist, 'assets'), { recursive: true });
    }
  }]
});
