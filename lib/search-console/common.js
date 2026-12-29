import 'server-only';

export const SEARCH_CONSOLE_SETTINGS_ID = 'google-search-console';
export const SEARCH_CONSOLE_READONLY_SCOPE =
  'https://www.googleapis.com/auth/webmasters.readonly';
export const SEARCH_CONSOLE_CALLBACK_PATH =
  '/api/admin/seo/search-console/callback';

export class SearchConsoleError extends Error {
  constructor(code, message, status = 400) {
    super(message);
    this.name = 'SearchConsoleError';
    this.code = code;
    this.status = status;
  }
}

export function normalizeSearchConsoleProperty(value) {
  const property = String(value || '').trim();
  if (!property || property.length > 191) {
    throw new SearchConsoleError(
      'INVALID_PROPERTY',
      'Enter a valid Search Console property URL or sc-domain property.'
    );
  }

  if (property.startsWith('sc-domain:')) {
    const domain = property.slice('sc-domain:'.length);
    if (
      !domain ||
      domain.length > 180 ||
      !/^(?=.{1,180}$)[A-Za-z0-9](?:[A-Za-z0-9.-]*[A-Za-z0-9])?$/.test(domain) ||
      domain.includes('..')
    ) {
      throw new SearchConsoleError(
        'INVALID_PROPERTY',
        'Enter a valid Search Console property URL or sc-domain property.'
      );
    }
    return `sc-domain:${domain.toLowerCase()}`;
  }

  let url;
  try {
    url = new URL(property);
  } catch {
    throw new SearchConsoleError(
      'INVALID_PROPERTY',
      'Enter a valid Search Console property URL or sc-domain property.'
    );
  }

  if (
    !['http:', 'https:'].includes(url.protocol) ||
    url.username ||
    url.password ||
    url.search ||
    url.hash
  ) {
    throw new SearchConsoleError(
      'INVALID_PROPERTY',
      'Enter a valid Search Console property URL or sc-domain property.'
    );
  }

  const normalized = url.toString();
  if (normalized.length > 191) {
    throw new SearchConsoleError(
      'INVALID_PROPERTY',
      'The Search Console property URL is too long.'
    );
  }
  return normalized;
}

export function getSearchAnalyticsDateRange(days, now = new Date()) {
  const count = Number(days);
  if (!Number.isInteger(count) || count < 7 || count > 90) {
    throw new SearchConsoleError(
      'INVALID_DATE_RANGE',
      'Choose a date range between 7 and 90 days.'
    );
  }

  const dateParts = new Intl.DateTimeFormat('en-US', {
    timeZone: 'America/Los_Angeles',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).formatToParts(now);
  const dateValues = Object.fromEntries(dateParts.map(part => [part.type, part.value]));
  const end = new Date(Date.UTC(
    Number(dateValues.year),
    Number(dateValues.month) - 1,
    Number(dateValues.day) - 3
  ));
  const start = new Date(end);
  start.setUTCDate(start.getUTCDate() - count + 1);
  const toDate = date => date.toISOString().slice(0, 10);
  return { startDate: toDate(start), endDate: toDate(end) };
}

export function getSearchConsoleRedirectUri() {
  const baseUrl = process.env.NEXTAUTH_URL?.trim();
  if (!baseUrl) {
    throw new SearchConsoleError(
      'OAUTH_NOT_CONFIGURED',
      'Set NEXTAUTH_URL before connecting Google Search Console.',
      503
    );
  }

  try {
    const url = new URL(SEARCH_CONSOLE_CALLBACK_PATH, baseUrl);
    if (
      process.env.NODE_ENV === 'production' &&
      url.protocol !== 'https:'
    ) {
      throw new Error('HTTPS_REQUIRED');
    }
    return url.toString();
  } catch {
    throw new SearchConsoleError(
      'OAUTH_NOT_CONFIGURED',
      'NEXTAUTH_URL must be a valid HTTPS URL in production.',
      503
    );
  }
}

export function searchConsoleErrorResponse(error) {
  const code = error?.code || error?.message;
  const statusByCode = {
    AUTHENTICATION_REQUIRED: 401,
    ADMIN_REQUIRED: 403,
    PERMISSION_REQUIRED: 403,
    SEARCH_CONSOLE_NOT_CONNECTED: 409,
    REAUTH_REQUIRED: 401,
    OAUTH_NOT_CONFIGURED: 503,
    ENCRYPTION_KEY_NOT_CONFIGURED: 503,
    ENCRYPTION_KEY_INVALID: 503,
    GOOGLE_QUOTA_EXCEEDED: 429,
    GOOGLE_RATE_LIMITED: 429,
    NETWORK_ERROR: 503,
    GOOGLE_API_ERROR: 502,
    AI_RATE_LIMITED: 429,
    INVALID_PROPERTY: 400,
    INVALID_DATE_RANGE: 400,
    PROPERTY_ACCESS_DENIED: 403,
    UNEXPECTED_OAUTH_SCOPE: 403,
  };
  const validationError = error?.name === 'ZodError' && Array.isArray(error.issues);
  const status = validationError ? 400 : error?.status || statusByCode[code] || 500;
  const errorMessage = error instanceof SearchConsoleError
    ? error.message
    : validationError
      ? error.issues.map(issue => issue.message).filter(Boolean).join(' ')
      : code === 'AUTHENTICATION_REQUIRED'
        ? 'Authentication required.'
        : code === 'ADMIN_REQUIRED' || code === 'PERMISSION_REQUIRED'
          ? 'You do not have permission to perform this action.'
          : code === 'AI_RATE_LIMITED'
            ? 'Too many Search Console requests. Wait one minute and try again.'
            : status >= 500
              ? 'Google Search Console could not complete this request.'
              : 'The request could not be completed.';

  return Response.json(
    {
      error: errorMessage || 'The request could not be completed.',
      code: typeof code === 'string' ? code : 'SEARCH_CONSOLE_ERROR',
    },
    { status, headers: { 'Cache-Control': 'no-store' } }
  );
}
