import 'server-only';
import { prisma } from '@/lib/prisma';
import {
  SEARCH_CONSOLE_READONLY_SCOPE,
  SEARCH_CONSOLE_SETTINGS_ID,
  SearchConsoleError,
  getSearchConsoleRedirectUri,
} from './common';
import { decryptRefreshToken, encryptRefreshToken } from './encryption';

const TOKEN_ENDPOINT = 'https://oauth2.googleapis.com/token';
const SITES_ENDPOINT = 'https://www.googleapis.com/webmasters/v3/sites';
const API_TIMEOUT_MS = 15_000;
let cachedAccessToken = null;

function getOAuthCredentials() {
  const clientId = process.env.GOOGLE_CLIENT_ID?.trim();
  const clientSecret = process.env.GOOGLE_CLIENT_SECRET?.trim();
  if (!clientId || !clientSecret) {
    throw new SearchConsoleError(
      'OAUTH_NOT_CONFIGURED',
      'Configure GOOGLE_CLIENT_ID and GOOGLE_CLIENT_SECRET on the server.',
      503
    );
  }
  return { clientId, clientSecret };
}

async function postTokenForm(form) {
  let response;
  try {
    response = await fetch(TOKEN_ENDPOINT, {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams(form),
      cache: 'no-store',
      signal: AbortSignal.timeout(API_TIMEOUT_MS),
    });
  } catch {
    throw new SearchConsoleError(
      'NETWORK_ERROR',
      'Could not reach Google OAuth. Check the server network and try again.',
      503
    );
  }

  let payload;
  try {
    payload = await response.json();
  } catch {
    throw new SearchConsoleError(
      'GOOGLE_API_ERROR',
      'Google OAuth returned an invalid response.',
      502
    );
  }

  if (!response.ok) {
    const errorCode = payload?.error;
    if (errorCode === 'invalid_grant') {
      throw new SearchConsoleError(
        'REAUTH_REQUIRED',
        'Google authorization expired or was revoked. Reconnect the Search Console account.',
        401
      );
    }
    throw new SearchConsoleError(
      'GOOGLE_API_ERROR',
      'Google OAuth could not authorize this connection. Check the OAuth client and redirect URI.',
      502
    );
  }
  return payload;
}

export function assertReadOnlyScope(scope) {
  const scopes = String(scope || '').split(/\s+/).filter(Boolean);
  const hasReadOnly = scopes.includes(SEARCH_CONSOLE_READONLY_SCOPE);
  const hasWriteScope = scopes.some(
    value =>
      value.startsWith('https://www.googleapis.com/auth/webmasters') &&
      value !== SEARCH_CONSOLE_READONLY_SCOPE
  );
  if (!hasReadOnly || hasWriteScope) {
    throw new SearchConsoleError(
      'UNEXPECTED_OAUTH_SCOPE',
      'Google did not grant the required read-only Search Console permission.',
      403
    );
  }
  return SEARCH_CONSOLE_READONLY_SCOPE;
}

export async function exchangeAuthorizationCode(code) {
  const { clientId, clientSecret } = getOAuthCredentials();
  const payload = await postTokenForm({
    code,
    client_id: clientId,
    client_secret: clientSecret,
    redirect_uri: getSearchConsoleRedirectUri(),
    grant_type: 'authorization_code',
  });
  const scope = assertReadOnlyScope(payload.scope);
  if (typeof payload.refresh_token !== 'string' || !payload.refresh_token) {
    throw new SearchConsoleError(
      'REFRESH_TOKEN_MISSING',
      'Google did not return a refresh token. Reconnect and approve offline access.'
    );
  }
  if (typeof payload.access_token !== 'string' || !payload.access_token) {
    throw new SearchConsoleError(
      'OAUTH_ACCESS_TOKEN_MISSING',
      'Google did not return an access token for verification.',
      502
    );
  }
  return {
    encryptedRefreshToken: encryptRefreshToken(payload.refresh_token),
    accessToken: payload.access_token,
    scope,
  };
}

export function assertSearchConsoleOAuthConfigured() {
  getOAuthCredentials();
  getSearchConsoleRedirectUri();
}

async function requestGoogleJson(url, accessToken, options = {}) {
  let response;
  try {
    response = await fetch(url, {
      ...options,
      headers: {
        Authorization: `Bearer ${accessToken}`,
        Accept: 'application/json',
        ...(options.headers || {}),
      },
      cache: 'no-store',
      signal: AbortSignal.timeout(API_TIMEOUT_MS),
    });
  } catch {
    throw new SearchConsoleError(
      'NETWORK_ERROR',
      'Could not reach Google Search Console. Check the server network and try again.',
      503
    );
  }

  let payload;
  try {
    payload = await response.json();
  } catch {
    throw new SearchConsoleError(
      'GOOGLE_API_ERROR',
      'Google Search Console returned an invalid response.',
      502
    );
  }

  if (!response.ok) {
    const googleStatus = payload?.error?.status;
    if (response.status === 401) {
      throw new SearchConsoleError(
        'REAUTH_REQUIRED',
        'Google authorization expired or was revoked. Reconnect the Search Console account.',
        401
      );
    }
    if (
      response.status === 429 ||
      googleStatus === 'RESOURCE_EXHAUSTED' ||
      googleStatus === 'RATE_LIMIT_EXCEEDED'
    ) {
      throw new SearchConsoleError(
        googleStatus === 'RESOURCE_EXHAUSTED'
          ? 'GOOGLE_QUOTA_EXCEEDED'
          : 'GOOGLE_RATE_LIMITED',
        'Google Search Console rate or quota limit reached. Wait and try again.',
        429
      );
    }
    if (response.status === 403) {
      throw new SearchConsoleError(
        'PROPERTY_ACCESS_DENIED',
        'This Google account does not have permission to read the configured Search Console property.',
        403
      );
    }
    throw new SearchConsoleError(
      'GOOGLE_API_ERROR',
      'Google Search Console could not complete the request.',
      502
    );
  }
  return payload;
}

export async function listAuthorizedSites(accessToken) {
  const payload = await requestGoogleJson(SITES_ENDPOINT, accessToken);
  return Array.isArray(payload?.siteEntry) ? payload.siteEntry : [];
}

export async function verifyPropertyAccess(accessToken, propertyUrl) {
  const sites = await listAuthorizedSites(accessToken);
  if (!sites.some(site => site.siteUrl === propertyUrl)) {
    throw new SearchConsoleError(
      'PROPERTY_ACCESS_DENIED',
      'The connected Google account does not have access to this exact Search Console property.',
      403
    );
  }
}

export async function getSearchConsoleAccessToken() {
  const settings = await prisma.searchConsoleIntegration.findUnique({
    where: { id: SEARCH_CONSOLE_SETTINGS_ID },
  });
  if (!settings?.encryptedRefreshToken) {
    throw new SearchConsoleError(
      'SEARCH_CONSOLE_NOT_CONNECTED',
      'Connect a Google account with access to the Search Console property first.',
      409
    );
  }

  const encryptedRefreshToken = settings.encryptedRefreshToken;
  if (
    cachedAccessToken?.encryptedRefreshToken === encryptedRefreshToken &&
    cachedAccessToken.expiresAt > Date.now() + 30_000
  ) {
    return cachedAccessToken.value;
  }

  const refreshToken = decryptRefreshToken(encryptedRefreshToken);
  const { clientId, clientSecret } = getOAuthCredentials();
  try {
    const payload = await postTokenForm({
      client_id: clientId,
      client_secret: clientSecret,
      refresh_token: refreshToken,
      grant_type: 'refresh_token',
    });
    if (typeof payload.access_token !== 'string' || !payload.access_token) {
      throw new SearchConsoleError(
        'GOOGLE_API_ERROR',
        'Google OAuth did not return an access token.',
        502
      );
    }

    const expiresIn = Number(payload.expires_in);
    cachedAccessToken = {
      encryptedRefreshToken,
      value: payload.access_token,
      expiresAt: Date.now() + (Number.isFinite(expiresIn) ? expiresIn : 3600) * 1000,
    };

    if (payload.refresh_token) {
      const updatedCiphertext = encryptRefreshToken(payload.refresh_token);
      await prisma.searchConsoleIntegration.update({
        where: { id: SEARCH_CONSOLE_SETTINGS_ID },
        data: { encryptedRefreshToken: updatedCiphertext },
      });
      cachedAccessToken.encryptedRefreshToken = updatedCiphertext;
    }
    return payload.access_token;
  } catch (error) {
    if (error?.code === 'REAUTH_REQUIRED') {
      await prisma.searchConsoleIntegration.updateMany({
        where: { id: SEARCH_CONSOLE_SETTINGS_ID },
        data: {
          connectionStatus: 'ERROR',
          lastConnectionError: error.message,
        },
      });
    }
    throw error;
  }
}

export async function querySearchAnalytics(accessToken, propertyUrl, input) {
  const url = `${SITES_ENDPOINT}/${encodeURIComponent(propertyUrl)}/searchAnalytics/query`;
  return requestGoogleJson(url, accessToken, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(input),
  });
}

export async function listSitemaps(accessToken, propertyUrl) {
  const url = `${SITES_ENDPOINT}/${encodeURIComponent(propertyUrl)}/sitemaps`;
  const payload = await requestGoogleJson(url, accessToken);
  return Array.isArray(payload?.sitemap) ? payload.sitemap : [];
}

export async function inspectUrl(accessToken, propertyUrl, inspectionUrl) {
  return requestGoogleJson(
    'https://searchconsole.googleapis.com/v1/urlInspection/index:inspect',
    accessToken,
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        inspectionUrl,
        siteUrl: propertyUrl,
        languageCode: 'en-US',
      }),
    }
  );
}
