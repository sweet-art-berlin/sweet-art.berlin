import { paraglideVitePlugin } from '@inlang/paraglide-js';
import adapter from '@sveltejs/adapter-static';
import { sveltekit } from '@sveltejs/kit/vite';
import { svelteDevtools } from '@sveltejs/vite-devtools-svelte';
import { playwright } from '@vitest/browser-playwright';
import { defineConfig } from 'vitest/config';

export default defineConfig({
  plugins: [
    svelteDevtools(),

    paraglideVitePlugin({
      project: './project.inlang',
      outdir: './src/lib/paraglide',
      emitTsDeclarations: true,
      strategy: ['baseLocale']
    }),

    sveltekit({
      compilerOptions: {
        runes: ({ filename }) =>
          filename.split(/[/\\]/).includes('node_modules') ? undefined : true,
        experimental: { async: true }
      },

      prerender: {
        entries: ['*']
      },

      adapter: adapter({
        pages: process.env.SITE_BUILD_DIR ?? 'build',
        assets: process.env.SITE_BUILD_DIR ?? 'build',
        precompress: true
      }),

      experimental: {
        remoteFunctions: true,
        forkPreloads: true
      }
    })
  ],

  test: {
    expect: { requireAssertions: true },
    projects: [
      {
        extends: './vite.config.js',
        test: {
          name: 'client',
          browser: {
            enabled: true,
            provider: playwright(),
            instances: [{ browser: 'chromium', headless: true }]
          },
          include: ['src/**/*.svelte.{test,spec}.{js,ts}'],
          exclude: ['src/lib/server/**']
        }
      },
      {
        extends: './vite.config.js',
        test: {
          name: 'server',
          environment: 'node',
          include: ['src/**/*.{test,spec}.{js,ts}'],
          exclude: ['src/**/*.svelte.{test,spec}.{js,ts}']
        }
      }
    ]
  },

  devtools: {
    apply: 'serve',
    clientAuth: true
  }
});
