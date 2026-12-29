import { z } from 'zod';
import { prisma } from '@/lib/prisma';
import { requirePermission, jsonError } from '@/lib/admin';
import { assessProductSeo, productSeoDraftSchema } from '@/lib/ai/product-seo';

const schema = z.object({
  productId: z.string().min(1),
  draft: productSeoDraftSchema,
}).strict();

export async function PUT(request) {
  try {
    await requirePermission('seo.edit');
    const input = schema.parse(await request.json());
    const draft = {
      ...input.draft,
      ...assessProductSeo(input.draft),
    };
    const product = await prisma.product.findUnique({
      where: { id: input.productId },
      select: { id: true },
    });
    if (!product) {
      return Response.json({ error: 'Product not found.' }, { status: 404 });
    }

    const row = await prisma.productSEO.upsert({
      where: { productId: product.id },
      create: { productId: product.id, aiDraft: draft },
      update: { aiDraft: draft },
      select: { updatedAt: true },
    });
    return Response.json({
      saved: true,
      draft,
      updatedAt: row.updatedAt.toISOString(),
    });
  } catch (error) {
    return jsonError(error);
  }
}
