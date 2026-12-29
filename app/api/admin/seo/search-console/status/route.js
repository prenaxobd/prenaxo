import { prisma } from '@/lib/prisma';
import { requirePermission } from '@/lib/admin';
import { SITE_URL } from '@/lib/seo';
import {
  SEARCH_CONSOLE_SETTINGS_ID,
  searchConsoleErrorResponse,
} from '@/lib/search-console/common';
import { isSearchConsoleEncryptionKeyConfigured } from '@/lib/search-console/encryption';

export const runtime = 'nodejs';

export async function GET() {
  try {
    await requirePermission('seo.view');
    const settings = await prisma.searchConsoleIntegration.findUnique({
      where: { id: SEARCH_CONSOLE_SETTINGS_ID },
      select: {
        propertyUrl: true,
        encryptedRefreshToken: true,
        grantedScope: true,
        connectionStatus: true,
        lastConnectionTestAt: true,
        lastConnectionError: true,
      },
    });

    return Response.json({
      propertyUrl: settings?.propertyUrl || new URL('/', SITE_URL).toString(),
      connected: Boolean(settings?.encryptedRefreshToken),
      connectionStatus: settings?.connectionStatus || 'NOT_CONFIGURED',
      grantedScope: settings?.grantedScope || null,
      lastConnectionTestAt: settings?.lastConnectionTestAt || null,
      lastConnectionError: settings?.lastConnectionError || null,
      encryptionConfigured: isSearchConsoleEncryptionKeyConfigured(),
      oauthConfigured: Boolean(
        process.env.GOOGLE_CLIENT_ID?.trim() &&
        process.env.GOOGLE_CLIENT_SECRET?.trim() &&
        process.env.NEXTAUTH_URL?.trim()
      ),
    }, { headers: { 'Cache-Control': 'no-store' } });
  } catch (error) {
    return searchConsoleErrorResponse(error);
  }
}
