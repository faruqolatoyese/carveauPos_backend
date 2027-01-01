import { defineConfig } from 'vitest/config';

export default defineConfig({
  resolve: { tsconfigPaths: true },
  test: {
    globals: true,
    root: './',
    include: ['**/*.e2e-spec.ts'],
    // Fixed values, so tests never depend on or touch what is in .env.
    env: {
      FRONTEND_ORIGIN: 'http://localhost:3000',
      DATABASE_URL:
        'postgresql://carveau:carveau_dev_password@localhost:5433/carveau_dev?schema=public',
      JWT_ACCESS_SECRET: 'test-only-access-secret-0123456789',
      JWT_REFRESH_SECRET: 'test-only-refresh-secret-0123456789',
      PIN_PEPPER: 'test-only-pin-pepper-0123456789abc',
      AUDIT_HMAC_KEY: 'test-only-audit-key-0123456789abcd',
    },
  },
});
