import { z } from 'zod';
import { prisma } from '@/lib/prisma';
import { requirePermission } from '@/lib/admin';
import { enforceAIRateLimit } from '@/lib/ai/rate-limit';
import {
  SEARCH_CONSOLE_SETTINGS_ID,
  getSearchAnalyticsDateRange,
  searchConsoleErrorResponse,
} from '@/lib/search-console/common';
import {
  getSearchConsoleAccessToken,
  querySearchAnalytics,
} from '@/lib/search-console/google';

export const runtime = 'nodejs';

const daysSchema = z.coerce.number().int().min(7).max(90).default(28);

export async function GET(request) {
  try {
    const admin = await requirePermission('seo.view');
    await enforceAIRateLimit(admin.id, 'search-console-performance');
    const days = daysSchema.parse(
      new URL(request.url).searchParams.get('days') || undefined
    );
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
    const dateRange = getSearchAnalyticsDateRange(days);
    const result = await querySearchAnalytics(
      accessToken,
      settings.propertyUrl,
      {
        ...dateRange,
        dimensions: ['query'],
        rowLimit: 250,
        dataState: 'final',
      }
    );
    return Response.json(
      {
        propertyUrl: settings.propertyUrl,
        ...dateRange,
        rows: Array.isArray(result?.rows) ? result.rows : [],
      },
      { headers: { 'Cache-Control': 'no-store' } }
    );
  } catch (error) {
    return searchConsoleErrorResponse(error);
  }
}
