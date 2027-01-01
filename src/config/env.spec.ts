import { validateEnv } from './env.js';

const valid = {
  FRONTEND_ORIGIN: 'http://localhost:3000/',
  DATABASE_URL: 'postgresql://user:db-password@localhost:5433/db',
  JWT_ACCESS_SECRET: 'a'.repeat(32),
  JWT_REFRESH_SECRET: 'b'.repeat(32),
  PIN_PEPPER: 'c'.repeat(32),
  AUDIT_HMAC_KEY: 'd'.repeat(32),
};

describe('validateEnv', () => {
  it('converts numbers, fills in defaults and cleans the origin', () => {
    expect(validateEnv({ ...valid, PORT: '4100' })).toMatchObject({
      NODE_ENV: 'development',
      PORT: 4100,
      TRUST_PROXY_HOPS: 0,
      FRONTEND_ORIGIN: 'http://localhost:3000',
    });
  });

  it('returns only the settings it knows', () => {
    expect(validateEnv({ ...valid, OTHER: 'x' })).not.toHaveProperty('OTHER');
  });

  it('names every missing setting at once', () => {
    expect(() =>
      validateEnv({ ...valid, DATABASE_URL: '', PIN_PEPPER: undefined }),
    ).toThrow(/DATABASE_URL is missing\n.*PIN_PEPPER is missing/);
  });

  it('refuses a secret used twice', () => {
    expect(() =>
      validateEnv({ ...valid, PIN_PEPPER: valid.JWT_ACCESS_SECRET }),
    ).toThrow('must all be different');
  });

  it('never shows the value of a bad setting', () => {
    let message = '';
    try {
      validateEnv({
        ...valid,
        PIN_PEPPER: 'my-short-secret',
        DATABASE_URL: 'mysql://user:db-password@host',
      });
    } catch (error) {
      message = (error as Error).message;
    }
    expect(message).toContain('PIN_PEPPER');
    expect(message).toContain('DATABASE_URL');
    expect(message).not.toMatch(/my-short-secret|db-password/);
  });
});
