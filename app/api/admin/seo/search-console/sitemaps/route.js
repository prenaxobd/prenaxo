import { prisma } from '@/lib/prisma';
import { requirePermission } from '@/lib/admin';
import { enforceAIRateLimit } from '@/lib/ai/rate-limit';
import {
  SEARCH_CONSOLE_SETTINGS_ID,
  searchConsoleErrorResponse,
} from '@/lib/search-console/common';
import {
  getSearchConsoleAccessToken,
  listSitemaps,
} from '@/lib/search-console/google';

export const runtime = 'nodejs';

export async function GET() {
  try {
    const admin = await requirePermission('seo.view');
    await enforceAIRateLimit(admin.id, 'search-console-sitemaps');
    const settings = await prisma.searchConsoleIntegration.findUnique({
      where: { id: SEARCH_CONSOLE_SETTINGS_ID },
    });
    if (!settings?.encryptedRefreshToken) {
      return Response.json(
        { error: 'Connect a Google account with access to the Search Console property first.' },
        { status: 409, headers: { 'Cache-Control': 'no-store' } }
      );
    }
    const accessToken = await getSearchConsoleAccessToken();
    const sitemaps = await listSitemaps(accessToken, settings.propertyUrl);
    return Response.json(
      { propertyUrl: settings.propertyUrl, sitemaps },
      { headers: { 'Cache-Control': 'no-store' } }
    );
  } catch (error) {
    return searchConsoleErrorResponse(error);
  }
}
