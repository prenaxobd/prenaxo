import { prisma } from '@/lib/prisma';
import { connection } from 'next/server';
import { requirePermission, getUserPermissions } from '@/lib/admin';
import { SITE_URL } from '@/lib/seo';
import SearchConsoleDashboard from '@/components/admin/SearchConsoleDashboard';

export default async function SearchConsolePage({ searchParams }) {
  await connection();
  const admin = await requirePermission('seo.view');
  const permissions = await getUserPermissions(admin.id);
  const [settings, products, params] = await Promise.all([
    prisma.searchConsoleIntegration.findUnique({
      where: { id: 'google-search-console' },
      select: { propertyUrl: true },
    }),
    prisma.product.findMany({
      where: { active: true },
      select: { id: true, name: true, slug: true },
      orderBy: { name: 'asc' },
      take: 500,
    }),
    searchParams,
  ]);
  const propertyUrl = settings?.propertyUrl || new URL('/', SITE_URL).toString();

  return (
    <SearchConsoleDashboard
      canEdit={permissions.has('seo.edit')}
      initialPropertyUrl={propertyUrl}
      products={products}
      callbackResult={params?.gsc || ''}
      callbackReason={params?.reason || ''}
    />
  );
}
