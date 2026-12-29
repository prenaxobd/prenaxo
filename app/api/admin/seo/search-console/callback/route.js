import { timingSafeEqual } from 'node:crypto';
import { cookies } from 'next/headers';
import { NextResponse } from 'next/server';
import { requirePermission } from '@/lib/admin';
import { prisma } from '@/lib/prisma';
import {
  SEARCH_CONSOLE_SETTINGS_ID,
  SearchConsoleError,
  normalizeSearchConsoleProperty,
} from '@/lib/search-console/common';
import {
  exchangeAuthorizationCode,
  verifyPropertyAccess,
} from '@/lib/search-console/google';

export const runtime = 'nodejs';

const STATE_COOKIE = 'gsc_oauth_state';
const PROPERTY_COOKIE = 'gsc_oauth_property';

function getSettingsUrl(result, code) {
  const baseUrl = process.env.NEXTAUTH_URL;
  if (!baseUrl) throw new Error('NEXTAUTH_URL_NOT_CONFIGURED');
  const url = new URL('/admin/seo/search-console', baseUrl);
  if (result) url.searchParams.set('gsc', result);
  if (code) url.searchParams.set('reason', code);
  return url;
}

function clearFlowCookies(response) {
  const options = {
    httpOnly: true,
    secure: process.env.NODE_ENV === 'production',
    sameSite: 'lax',
    path: '/api/admin/seo/search-console/callback',
    maxAge: 0,
  };
  response.cookies.set(STATE_COOKIE, '', options);
  response.cookies.set(PROPERTY_COOKIE, '', options);
  return response;
}

function redirectResult(result, code) {
  return clearFlowCookies(NextResponse.redirect(getSettingsUrl(result, code)));
}

function sameState(expected, actual) {
  if (
    typeof expected !== 'string' ||
    typeof actual !== 'string' ||
    expected.length !== actual.length
  ) return false;
  return timingSafeEqual(Buffer.from(expected), Buffer.from(actual));
}

export async function GET(request) {
  const query = new URL(request.url).searchParams;
  const cookieStore = await cookies();
  const cookieState = cookieStore.get(STATE_COOKIE)?.value;
  const state = query.get('state');
  if (!sameState(cookieState, state)) {
    return redirectResult('error', 'invalid_state');
  }

  try {
    await requirePermission('seo.edit');
    const providerError = query.get('error');
    if (providerError) {
      return redirectResult(
        'error',
        providerError === 'access_denied' ? 'access_denied' : 'oauth_failed'
      );
    }

    const code = query.get('code');
    if (!code || code.length > 4096) {
      throw new SearchConsoleError(
        'OAUTH_CODE_MISSING',
        'Google did not return an authorization code.'
      );
    }

    const encodedProperty = cookieStore.get(PROPERTY_COOKIE)?.value;
    if (!encodedProperty) {
      throw new SearchConsoleError(
        'INVALID_PROPERTY',
        'The Search Console property selection expired. Start the connection again.'
      );
    }
    const decodedProperty = Buffer.from(encodedProperty, 'base64url').toString('utf8');
    if (Buffer.from(decodedProperty, 'utf8').toString('base64url') !== encodedProperty) {
      throw new SearchConsoleError(
        'INVALID_PROPERTY',
        'The Search Console property selection is invalid.'
      );
    }
    const propertyUrl = normalizeSearchConsoleProperty(decodedProperty);
    const connection = await exchangeAuthorizationCode(code);
    await verifyPropertyAccess(connection.accessToken, propertyUrl);

    await prisma.searchConsoleIntegration.upsert({
      where: { id: SEARCH_CONSOLE_SETTINGS_ID },
      create: {
        id: SEARCH_CONSOLE_SETTINGS_ID,
        propertyUrl,
        encryptedRefreshToken: connection.encryptedRefreshToken,
        grantedScope: connection.scope,
        connectionStatus: 'CONNECTED',
        lastConnectionTestAt: new Date(),
        lastConnectionError: null,
      },
      update: {
        propertyUrl,
        encryptedRefreshToken: connection.encryptedRefreshToken,
        grantedScope: connection.scope,
        connectionStatus: 'CONNECTED',
        lastConnectionTestAt: new Date(),
        lastConnectionError: null,
      },
    });
    return redirectResult('connected', null);
  } catch (error) {
    const reason = error?.code === 'PROPERTY_ACCESS_DENIED'
      ? 'property_access'
      : error?.code === 'REFRESH_TOKEN_MISSING'
        ? 'refresh_token'
        : error?.code === 'REAUTH_REQUIRED'
          ? 'authorization_expired'
          : 'oauth_failed';
    return redirectResult('error', reason);
  }
}
