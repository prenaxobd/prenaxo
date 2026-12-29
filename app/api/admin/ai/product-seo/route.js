import { z } from 'zod';
import { prisma } from '@/lib/prisma';
import { getUserPermissions, requireAdmin } from '@/lib/admin';
import { SITE_URL, cleanText } from '@/lib/seo';
import { aiErrorResponse } from '@/lib/ai/errors';
import { enforceAIRateLimit } from '@/lib/ai/rate-limit';
import { assessProductSeo, buildProductSeoPrompt, parseProductSeoModelOutput } from '@/lib/ai/product-seo';
import { generateAIContent } from '@/lib/ai/service';
import {
  SEARCH_CONSOLE_SETTINGS_ID,
  SearchConsoleError,
  getSearchAnalyticsDateRange,
  searchConsoleErrorResponse,
} from '@/lib/search-console/common';
import {
  getSearchConsoleAccessToken,
  querySearchAnalytics,
} from '@/lib/search-console/google';

export const runtime = 'nodejs';

const productContextSchema = z.object({
  name: z.string().trim().min(2).max(191),
  slug: z.string().trim().max(191),
  category: z.string().trim().max(191).optional().default(''),
  brand: z.string().trim().max(191).optional().default(''),
  shortDescription: z.string().max(3000).optional().default(''),
  description: z.string().max(8000).optional().default(''),
  sku: z.string().trim().max(191).optional().default(''),
  regularPrice: z.number().nonnegative().nullable().optional().default(null),
  salePrice: z.number().nonnegative().nullable().optional().default(null),
  attributes: z.array(z.string().trim().min(1).max(191)).max(32).optional().default([]),
  images: z.array(z.string().trim().min(1).max(191)).max(8).optional().default([]),
}).strict();

const requestSchema = z.object({
  productId: z.string().min(1).optional(),
  product: productContextSchema.optional(),
}).strict().refine(input => input.productId || input.product, {
  message: 'Provide a saved product or product information.',
});

function normalizeProductContext(product) {
  return {
    name: cleanText(product.name),
    slug: cleanText(product.slug),
    category: cleanText(product.category),
    brand: cleanText(product.brand),
    shortDescription: cleanText(product.shortDescription).slice(0, 1000),
    description: cleanText(product.description).slice(0, 2500),
    sku: cleanText(product.sku),
    regularPrice: product.regularPrice == null ? null : Number(product.regularPrice),
    salePrice: product.salePrice == null ? null : Number(product.salePrice),
    attributes: product.attributes.map(attribute => cleanText(attribute).slice(0, 100)).filter(Boolean).slice(0, 16),
    images: product.images.map(image => cleanText(image).slice(0, 300)).filter(Boolean).slice(0, 4),
  };
}

function createProductSchema(product, canonicalUrl, imageUrl) {
  const description = product.shortDescription || cleanText(product.description);
  return {
    '@context': 'https://schema.org',
    '@type': 'Product',
    name: product.name,
    ...(description ? { description } : {}),
    ...(product.sku ? { sku: product.sku } : {}),
    ...(imageUrl ? { image: [imageUrl] } : {}),
    ...(product.brand ? { brand: { '@type': 'Brand', name: product.brand } } : {}),
    ...(product.category ? { category: product.category } : {}),
    ...(canonicalUrl ? { url: canonicalUrl } : {}),
  };
}

function toFiniteNumber(value) {
  if (value === null || value === undefined || value === '') return null;
  const number = Number(value);
  return Number.isFinite(number) ? number : null;
}

export async function POST(request) {
  try {
    const input = requestSchema.parse(await request.json());
    const admin = await requireAdmin();
    let product;

    if (input.productId) {
      product = await prisma.product.findUnique({
        where: { id: input.productId },
        select: {
          name: true,
          slug: true,
          sku: true,
          regularPrice: true,
          salePrice: true,
          shortDescription: true,
          description: true,
          brand: true,
          brandRelation: { select: { name: true } },
          category: { select: { name: true } },
          images: { orderBy: { sortOrder: 'asc' }, select: { url: true } },
          attributeValues: {
            include: {
              attributeValue: {
                include: { attribute: true },
              },
            },
          },
        },
      });
      if (!product) {
        return Response.json({ error: 'Product not found.' }, { status: 404 });
      }
      product = normalizeProductContext({
        ...product,
        brand: product.brandRelation?.name || product.brand,
        category: product.category?.name,
        images: product.images.map(image => image.url),
        attributes: product.attributeValues.map(({ attributeValue }) => (
          `${attributeValue.attribute.name}: ${attributeValue.name}`
        )),
      });
    } else {
      product = normalizeProductContext(input.product);
    }

    const productUrl = product.slug
      ? new URL(`/product/${encodeURIComponent(product.slug)}`, SITE_URL).toString()
      : null;
    const permissions = await getUserPermissions(admin.id);
    const searchConsoleSettings = await prisma.searchConsoleIntegration.findUnique({
      where: { id: SEARCH_CONSOLE_SETTINGS_ID },
      select: { propertyUrl: true, encryptedRefreshToken: true },
    });
    let searchConsole = { available: false, status: 'not_connected', queries: [] };

    if (searchConsoleSettings?.encryptedRefreshToken && permissions.has('seo.view')) {
      if (!productUrl) {
        searchConsole = { available: false, status: 'product_url_missing', queries: [] };
      } else {
        try {
          await enforceAIRateLimit(admin.id, 'search-console-product-seo');
          const dateRange = getSearchAnalyticsDateRange(28);
          const accessToken = await getSearchConsoleAccessToken();
          const response = await querySearchAnalytics(
            accessToken,
            searchConsoleSettings.propertyUrl,
            {
              ...dateRange,
              dimensions: ['query'],
              dimensionFilterGroups: [{
                groupType: 'and',
                filters: [{
                  dimension: 'page',
                  operator: 'equals',
                  expression: productUrl,
                }],
              }],
              rowLimit: 10,
              dataState: 'final',
            }
          );
          searchConsole = {
            available: true,
            status: 'connected',
            ...dateRange,
            queries: (Array.isArray(response?.rows) ? response.rows : [])
              .map(row => ({
                query: cleanText(row.keys?.[0]).slice(0, 120),
                clicks: toFiniteNumber(row.clicks),
                impressions: toFiniteNumber(row.impressions),
                ctr: toFiniteNumber(row.ctr),
                position: toFiniteNumber(row.position),
              }))
              .filter(row => row.query),
          };
        } catch (error) {
          if (error instanceof SearchConsoleError) {
            return searchConsoleErrorResponse(error);
          }
          if (error?.message === 'AI_RATE_LIMITED') {
            return searchConsoleErrorResponse(new SearchConsoleError(
              'GOOGLE_RATE_LIMITED',
              'Too many Search Console requests. Wait one minute and try again.',
              429
            ));
          }
          throw error;
        }
      }
    } else if (searchConsoleSettings?.encryptedRefreshToken) {
      searchConsole = { available: false, status: 'permission_required', queries: [] };
    }

    const result = await generateAIContent({
      adminId: admin.id,
      feature: 'productSeo',
      prompt: buildProductSeoPrompt(product, searchConsole),
      maxOutputTokens: 1400,
    });
    const generated = parseProductSeoModelOutput(result.text);
    const imageUrl = product.images[0] || null;
    const draft = {
      ...generated,
      ogImage: imageUrl,
      canonicalUrl: productUrl,
      robotsIndex: 'INDEX',
      robotsFollow: 'FOLLOW',
      twitterImage: imageUrl,
      schemaType: 'Product',
      schemaJson: createProductSchema(product, productUrl, imageUrl),
    };
    const assessment = assessProductSeo(draft);

    return Response.json({
      draft: {
        ...draft,
        ...assessment,
      },
      searchConsole,
      usage: result.usage,
    }, {
      headers: { 'Cache-Control': 'no-store' },
    });
  } catch (error) {
    return aiErrorResponse(error);
  }
}
