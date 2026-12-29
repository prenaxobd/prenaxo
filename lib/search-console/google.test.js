import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { prisma } from '@/lib/prisma';
import { decryptRefreshToken, encryptRefreshToken } from './encryption';
import {
  assertReadOnlyScope,
  exchangeAuthorizationCode,
  getSearchConsoleAccessToken,
} from './google';

vi.mock('server-only', () => ({}));
vi.mock('@/lib/prisma', () => ({
  prisma: {
    searchConsoleIntegration: {
      findUnique: vi.fn(),
      update: vi.fn(),
      updateMany: vi.fn(),
    },
  },
}));

describe('Search Console OAuth scope', () => {
  beforeEach(() => {
    vi.clearAllMocks();
    process.env.GOOGLE_CLIENT_ID = 'client-id';
    process.env.GOOGLE_CLIENT_SECRET = 'client-secret';
    process.env.GOOGLE_SEARCH_CONSOLE_ENCRYPTION_KEY =
      Buffer.alloc(32, 9).toString('base64');
    process.env.NEXTAUTH_URL = 'https://prenaxo.com';
  });

  afterEach(() => {
    vi.unstubAllGlobals();
    vi.restoreAllMocks();
  });

  it('accepts only the read-only Search Console grant', () => {
    expect(assertReadOnlyScope(
      'https://www.googleapis.com/auth/webmasters.readonly'
    )).toBe('https://www.googleapis.com/auth/webmasters.readonly');
    expect(() => assertReadOnlyScope(
      'https://www.googleapis.com/auth/webmasters'
    )).toThrow('Google did not grant the required read-only Search Console permission.');
    expect(() => assertReadOnlyScope(
      'https://www.googleapis.com/auth/webmasters.readonly https://www.googleapis.com/auth/webmasters'
    )).toThrow('Google did not grant the required read-only Search Console permission.');
  });

  it('exchanges the code and encrypts the refresh token before persistence', async () => {
    vi.stubGlobal('fetch', vi.fn().mockResolvedValue(new Response(
      JSON.stringify({
        access_token: 'access-token',
        refresh_token: 'refresh-token',
        scope: 'https://www.googleapis.com/auth/webmasters.readonly',
      }),
      { status: 200, headers: { 'Content-Type': 'application/json' } }
    )));

    const connection = await exchangeAuthorizationCode('authorization-code');
    expect(connection.scope).toBe('https://www.googleapis.com/auth/webmasters.readonly');
    expect(connection.accessToken).toBe('access-token');
    expect(connection.encryptedRefreshToken).not.toContain('refresh-token');
    expect(decryptRefreshToken(connection.encryptedRefreshToken)).toBe('refresh-token');

    const [, options] = fetch.mock.calls[0];
    const requestBody = new URLSearchParams(options.body);
    expect(requestBody.get('grant_type')).toBe('authorization_code');
    expect(requestBody.get('redirect_uri')).toBe(
      'https://prenaxo.com/api/admin/seo/search-console/callback'
    );
    expect(requestBody.has('scope')).toBe(false);
  });

  it('refreshes access tokens server-side and reuses a short-lived cached token', async () => {
    const encryptedRefreshToken = encryptRefreshToken('stored-refresh-token');
    prisma.searchConsoleIntegration.findUnique.mockResolvedValue({
      encryptedRefreshToken,
    });
    vi.stubGlobal('fetch', vi.fn().mockResolvedValue(new Response(
      JSON.stringify({ access_token: 'server-access-token', expires_in: 3600 }),
      { status: 200, headers: { 'Content-Type': 'application/json' } }
    )));

    await expect(getSearchConsoleAccessToken()).resolves.toBe('server-access-token');
    await expect(getSearchConsoleAccessToken()).resolves.toBe('server-access-token');

    expect(fetch).toHaveBeenCalledTimes(1);
    const requestBody = new URLSearchParams(fetch.mock.calls[0][1].body);
    expect(requestBody.get('grant_type')).toBe('refresh_token');
    expect(requestBody.get('refresh_token')).toBe('stored-refresh-token');
    expect(prisma.searchConsoleIntegration.updateMany).not.toHaveBeenCalled();
  });

  it('marks a revoked refresh token as requiring admin reconnection', async () => {
    prisma.searchConsoleIntegration.findUnique.mockResolvedValue({
      encryptedRefreshToken: encryptRefreshToken('revoked-refresh-token'),
    });
    vi.stubGlobal('fetch', vi.fn().mockResolvedValue(new Response(
      JSON.stringify({ error: 'invalid_grant' }),
      { status: 400, headers: { 'Content-Type': 'application/json' } }
    )));

    await expect(getSearchConsoleAccessToken()).rejects.toMatchObject({
      code: 'REAUTH_REQUIRED',
    });
    expect(prisma.searchConsoleIntegration.updateMany).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({ connectionStatus: 'ERROR' }),
      })
    );
  });
});
