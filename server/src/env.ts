export interface Env {
  DB: D1Database;

  /** Secrets (wrangler secret put ...). */
  ANTHROPIC_API_KEY: string;
  SESSION_SECRET: string;
  /** JSON key of a Google service account with access to the Play Developer API. */
  GOOGLE_SERVICE_ACCOUNT?: string;

  /** Plain settings (wrangler.jsonc). */
  MODEL: string;
  PACKAGE_NAME: string;
  PLUS_PRODUCTS: string;
  FREE_ANALYSES_PER_MONTH: string;
  FREE_PLANS_PER_MONTH: string;
  FREE_PHOTOS_PER_MONTH: string;
  PLUS_ANALYSES_PER_DAY: string;
  PLUS_PLANS_PER_DAY: string;
  PLUS_PHOTOS_PER_DAY: string;
  FREE_CALLS_PER_IP_PER_DAY: string;
  GLOBAL_FREE_CALLS_PER_DAY: string;
  GLOBAL_PLUS_CALLS_PER_DAY: string;

  /** "1" lets test builds of the app use Plus without a purchase. Never in production. */
  ALLOW_TEST_PLUS?: string;

  /** Only for local tests. */
  ANTHROPIC_BASE_URL?: string;
  GOOGLE_API_BASE?: string;
  GOOGLE_TOKEN_URL?: string;
}

export class HttpError extends Error {
  constructor(
    readonly status: number,
    readonly code: string,
    message?: string,
  ) {
    super(message ?? code);
  }
}
