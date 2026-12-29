import { randomBytes } from 'node:crypto';
import { NextResponse } from 'next/server';
import { requirePermission } from '@/lib/admin';
import { enforceAIRateLimit } from '@/lib/ai/rate-limit';
import {
  SEARCH_CONSOLE_CALLBACK_PATH,
  SEARCH_CONSOLE_READONLY_SCOPE,
  SearchConsoleError,
  getSearchConsoleRedirectUri,
  normalizeSearchConsoleProperty,
  searchConsoleErrorResponse,
} from '@/lib/search-console/common';
import { isSearchConsoleEncryptionKeyConfigured } from '@/lib/search-console/encryption';
import { assertSearchConsoleOAuthConfigured } from '@/lib/search-console/google';

export const runtime = 'nodejs';

const STATE_COOKIE = 'gsc_oauth_state';
const PROPERTY_COOKIE = 'gsc_oauth_property';

export async function POST(request) {
  try {
    const admin = await requirePermission('seo.edit');
    await enforceAIRateLimit(admin.id, 'search-console-connect');
    const form = await request.formData();
    const propertyUrl = normalizeSearchConsoleProperty(form.get('propertyUrl'));
    assertSearchConsoleOAuthConfigured();
    if (!isSearchConsoleEncryptionKeyConfigured()) {
      throw new SearchConsoleError(
        process.env.GOOGLE_SEARCH_CONSOLE_ENCRYPTION_KEY
          ? 'ENCRYPTION_KEY_INVALID'
          : 'ENCRYPTION_KEY_NOT_CONFIGURED',
        process.env.GOOGLE_SEARCH_CONSOLE_ENCRYPTION_KEY
          ? 'GOOGLE_SEARCH_CONSOLE_ENCRYPTION_KEY must encode exactly 32 bytes.'
          : 'Configure GOOGLE_SEARCH_CONSOLE_ENCRYPTION_KEY on the server before connecting.',
        503
      );
    }

    const state = randomBytes(32).toString('base64url');
    const authorizationUrl = new URL('https://accounts.google.com/o/oauth2/v2/auth');
    authorizationUrl.search = new URLSearchParams({
      client_id: process.env.GOOGLE_CLIENT_ID.trim(),
      redirect_uri: getSearchConsoleRedirectUri(),
      response_type: 'code',
      scope: SEARCH_CONSOLE_READONLY_SCOPE,
      access_type: 'offline',
      prompt: 'consent',
      state,
    }).toString();

    const response = NextResponse.redirect(authorizationUrl, { status: 303 });
    const cookieOptions = {
      httpOnly: true,
      secure: process.env.NODE_ENV === 'production',
      sameSite: 'lax',
      maxAge: 600,
      path: SEARCH_CONSOLE_CALLBACK_PATH,
    };
    response.cookies.set(STATE_COOKIE, state, cookieOptions);
    response.cookies.set(
      PROPERTY_COOKIE,
      Buffer.from(propertyUrl, 'utf8').toString('base64url'),
      cookieOptions
    );
    return response;
  } catch (error) {
    return searchConsoleErrorResponse(error);
  }
}
