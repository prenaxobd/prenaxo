import { prisma } from '@/lib/prisma';
import { requirePermission } from '@/lib/admin';
import {
  SEARCH_CONSOLE_SETTINGS_ID,
  searchConsoleErrorResponse,
} from '@/lib/search-console/common';

export const runtime = 'nodejs';

export async function POST() {
  try {
    await requirePermission('seo.edit');
    await prisma.searchConsoleIntegration.updateMany({
      where: { id: SEARCH_CONSOLE_SETTINGS_ID },
      data: {
        encryptedRefreshToken: null,
        grantedScope: null,
        connectionStatus: 'NOT_CONFIGURED',
        lastConnectionTestAt: null,
        lastConnectionError: null,
      },
    });
    return Response.json({ ok: true }, { headers: { 'Cache-Control': 'no-store' } });
  } catch (error) {
    return searchConsoleErrorResponse(error);
  }
}
