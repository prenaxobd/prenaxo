import { describe, expect, it } from 'vitest';
import { selectHomepageBrands } from './homepage-brands';

describe('selectHomepageBrands', () => {
  it('uses featured active brands when available', () => {
    const brands = [
      { id: '1', name: 'Aroma', active: true, featured: true },
      { id: '2', name: 'Local', active: true, featured: false },
      { id: '3', name: 'Archived', active: false, featured: true },
    ];

    expect(selectHomepageBrands(brands).map((brand) => brand.name)).toEqual(['Aroma']);
  });

  it('falls back to every active brand when none are featured', () => {
    const brands = [
      { id: '2', name: 'Zebra', active: true, featured: false },
      { id: '1', name: 'Aroma', active: true, featured: false },
      { id: '3', name: 'Archived', active: false, featured: false },
    ];

    expect(selectHomepageBrands(brands).map((brand) => brand.name)).toEqual([
      'Aroma',
      'Zebra',
    ]);
  });
});
