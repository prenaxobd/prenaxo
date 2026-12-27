'use client';

import { Suspense, useEffect, useRef } from 'react';
import { usePathname, useSearchParams } from 'next/navigation';
import { initializeMetaPixel, pageview } from '@/lib/meta-pixel';

function MetaPixelRouteTracker() {
  const pathname = usePathname();
  const searchParams = useSearchParams();
  const previousRoute = useRef('');

  useEffect(() => {
    if (!pathname) return;

    const query = searchParams?.toString();
    const route = query ? `${pathname}?${query}` : pathname;
    if (route === previousRoute.current) return;
    previousRoute.current = route;

    initializeMetaPixel();
    pageview();
  }, [pathname, searchParams]);

  return null;
}

export default function MetaPixel() {
  return (
    <Suspense fallback={null}>
      <MetaPixelRouteTracker />
    </Suspense>
  );
}
