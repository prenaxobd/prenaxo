import { prisma } from '@/lib/prisma';
import { requirePermission } from '@/lib/admin';
import { enforceAIRateLimit } from '@/lib/ai/rate-limit';
import {
  SEARCH_CONSOLE_SETTINGS_ID,
  searchConsoleErrorResponse,
} from '@/lib/search-console/common';
import {
  getSearchConsoleAccessToken,
  verifyPropertyAccess,
} from '@/lib/search-console/google';

export const runtime = 'nodejs';

export async function POST() {
  try {
    const admin = await requirePermission('seo.edit');
    await enforceAIRateLimit(admin.id, 'search-console-test');
    const settings = await prisma.searchConsoleIntegration.findUnique({
      where: { id: SEARCH_CONSOLE_SETTINGS_ID },
    });
    const accessToken = await getSearchConsoleAccessToken();
    await verifyPropertyAccess(accessToken, settings.propertyUrl);
    const testedAt = new Date();
    await prisma.searchConsoleIntegration.update({
      where: { id: SEARCH_CONSOLE_SETTINGS_ID },
      data: {
        connectionStatus: 'CONNECTED',
        lastConnectionTestAt: testedAt,
        lastConnectionError: null,
      },
    });
    return Response.json(
      { ok: true, propertyUrl: settings.propertyUrl, testedAt },
      { headers: { 'Cache-Control': 'no-store' } }
    );
  } catch (error) {
    if (
      error?.code === 'REAUTH_REQUIRED' ||
      error?.code === 'PROPERTY_ACCESS_DENIED'
    ) {
      await prisma.searchConsoleIntegration.updateMany({
        where: { id: SEARCH_CONSOLE_SETTINGS_ID },
        data: {
          connectionStatus: 'ERROR',
          lastConnectionTestAt: new Date(),
          lastConnectionError: error.message,
        },
      });
    }
    return searchConsoleErrorResponse(error);
  }
}
