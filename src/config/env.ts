import { plainToInstance, Type } from 'class-transformer';
import {
  IsIn,
  IsInt,
  IsUrl,
  Matches,
  Max,
  Min,
  MinLength,
  validateSync,
} from 'class-validator';

const SECRET_NAMES = [
  'JWT_ACCESS_SECRET',
  'JWT_REFRESH_SECRET',
  'PIN_PEPPER',
  'AUDIT_HMAC_KEY',
] as const;

const SECRET_LENGTH = {
  message: '$property must be a random value of at least 32 characters',
};

export class Env {
  @IsIn(['development', 'test', 'production'])
  NODE_ENV: 'development' | 'test' | 'production' = 'development';

  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(65535)
  PORT: number = 4000;

  /** The one website allowed to call this API from a browser. */
  @IsUrl({ require_tld: false, require_protocol: true })
  FRONTEND_ORIGIN: string;

  /** How many proxies stand in front of the app: 0 locally, set when deployed. */
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(5)
  TRUST_PROXY_HOPS: number = 0;

  @Matches(/^postgres(ql)?:\/\//, {
    message: '$property must start with postgresql://',
  })
  DATABASE_URL: string;

  @MinLength(32, SECRET_LENGTH)
  JWT_ACCESS_SECRET: string;

  @MinLength(32, SECRET_LENGTH)
  JWT_REFRESH_SECRET: string;

  @MinLength(32, SECRET_LENGTH)
  PIN_PEPPER: string;

  @MinLength(32, SECRET_LENGTH)
  AUDIT_HMAC_KEY: string;
}

const ENV_NAMES = [
  'NODE_ENV',
  'PORT',
  'FRONTEND_ORIGIN',
  'TRUST_PROXY_HOPS',
  'DATABASE_URL',
  ...SECRET_NAMES,
] as const satisfies readonly (keyof Env)[];

/** Stops the app at startup when a setting is wrong. Never puts values in the message. */
export function validateEnv(raw: Record<string, unknown>): Env {
  const known = Object.fromEntries(
    ENV_NAMES.filter((name) => raw[name] !== undefined && raw[name] !== '').map(
      (name) => [name, raw[name]],
    ),
  );
  const env = plainToInstance(Env, known);

  const problems = validateSync(env).flatMap((error) =>
    known[error.property] === undefined
      ? [`${error.property} is missing`]
      : Object.values(error.constraints ?? {}),
  );
  const secrets = SECRET_NAMES.map((name) => env[name]).filter(Boolean);
  if (new Set(secrets).size !== secrets.length) {
    problems.push(`${SECRET_NAMES.join(', ')} must all be different`);
  }

  if (problems.length > 0) {
    throw new Error(
      `Check your .env file:\n${problems.map((problem) => `  - ${problem}`).join('\n')}`,
    );
  }
  // CORS compares text exactly, and browsers never send a trailing slash.
  env.FRONTEND_ORIGIN = new URL(env.FRONTEND_ORIGIN).origin;
  return env;
}
