import { z } from 'zod';
import { prisma } from '@/lib/prisma';
import { requirePermission } from '@/lib/admin';
import { enforceAIRateLimit } from '@/lib/ai/rate-limit';
import { SITE_URL } from '@/lib/seo';
import {
  SEARCH_CONSOLE_SETTINGS_ID,
  searchConsoleErrorResponse,
} from '@/lib/search-console/common';
import {
  getSearchConsoleAccessToken,
  inspectUrl,
} from '@/lib/search-console/google';

export const runtime = 'nodejs';

const inputSchema = z.object({ productId: z.string().min(1).max(191) }).strict();

export async function POST(request) {
  try {
    const admin = await requirePermission('seo.view');
    await enforceAIRateLimit(admin.id, 'search-console-inspect');
    const { productId } = inputSchema.parse(await request.json());
    const [settings, product] = await Promise.all([
      prisma.searchConsoleIntegration.findUnique({
        where: { id: SEARCH_CONSOLE_SETTINGS_ID },
      }),
      prisma.product.findFirst({
        where: { id: productId, active: true },
        select: { id: true, name: true, slug: true },
      }),
    ]);
    if (!settings?.encryptedRefreshToken) {
      return Response.json(
        { error: 'Connect a Google account with access to the Search Console property first.' },
        { status: 409, headers: { 'Cache-Control': 'no-store' } }
      );
    }
    if (!product) {
      return Response.json(
        { error: 'Choose an active product to inspect.' },
        { status: 404, headers: { 'Cache-Control': 'no-store' } }
      );
    }

    const inspectionUrl = new URL(
      `/product/${encodeURIComponent(product.slug)}`,
      `${SITE_URL}/`
    ).toString();
    const accessToken = await getSearchConsoleAccessToken();
    const result = await inspectUrl(
      accessToken,
      settings.propertyUrl,
      inspectionUrl
    );
    return Response.json(
      { product: { id: product.id, name: product.name }, inspectionUrl, result },
      { headers: { 'Cache-Control': 'no-store' } }
    );
  } catch (error) {
    return searchConsoleErrorResponse(error);
  }
}
