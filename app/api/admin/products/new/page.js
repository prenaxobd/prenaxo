import { prisma } from '@/lib/prisma';

import ProductForm from '@/components/admin/ProductForm';
import { getUserPermissions, requireAdmin } from '@/lib/admin';

export const dynamic = 'force-dynamic';

export default async function NewProductPage() {
  const admin = await requireAdmin();
  const canEditSeo = (await getUserPermissions(admin.id)).has('seo.edit');
  const [categories, brands] =
    await Promise.all([
      prisma.category.findMany({
        where: {
          active: true,
        },
        orderBy: {
          name: 'asc',
        },
        select: {
          id: true,
          name: true,
        },
      }),

      prisma.brand.findMany({
        where: {
          active: true,
        },
        orderBy: {
          name: 'asc',
        },
        select: {
          id: true,
          name: true,
        },
      }),
    ]);

  return (
    <ProductForm
      mode="create"
      categories={categories}
      brands={brands}
      canEditSeo={canEditSeo}
    />
  );
}