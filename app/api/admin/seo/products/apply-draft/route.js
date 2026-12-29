import { z } from 'zod';
import { prisma } from '@/lib/prisma';
import { requirePermission, jsonError } from '@/lib/admin';
import { invalidatePublicCache } from '@/lib/cache-tags';
import { productSeoDraftSchema } from '@/lib/ai/product-seo';

const schema = z.object({
  productId: z.string().min(1),
}).strict();

export async function POST(request) {
  try {
    await requirePermission('seo.edit');
    const { productId } = schema.parse(await request.json());
    const current = await prisma.productSEO.findUnique({
      where: { productId },
      select: { aiDraft: true },
    });
    if (!current?.aiDraft) {
      return Response.json({ error: 'There is no saved SEO draft to apply.' }, { status: 404 });
    }

    const draft = productSeoDraftSchema.parse(current.aiDraft);
    const seo = await prisma.productSEO.update({
      where: { productId },
      data: {
        metaTitle: draft.metaTitle,
        metaDescription: draft.metaDescription,
        focusKeyword: draft.focusKeyword,
        secondaryKeywords: draft.secondaryKeywords,
        searchIntent: draft.searchIntent,
        canonicalUrl: draft.canonicalUrl,
        robotsIndex: draft.robotsIndex,
        robotsFollow: draft.robotsFollow,
        ogTitle: draft.ogTitle,
        ogDescription: draft.ogDescription,
        ogImage: draft.ogImage,
        twitterTitle: draft.twitterTitle,
        twitterDescription: draft.twitterDescription,
        twitterImage: draft.twitterImage,
        schemaType: draft.schemaType,
        schemaJson: draft.schemaJson,
        seoScore: draft.seoScore,
        aiDraft: null,
      },
    });
    invalidatePublicCache('seo', 'products', 'homepage');
    return Response.json(seo);
  } catch (error) {
    return jsonError(error);
  }
}
