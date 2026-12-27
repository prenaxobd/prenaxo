export function selectHomepageBrands(brands = []) {
  const activeBrands = (Array.isArray(brands) ? brands : [])
    .filter((brand) => brand?.active)
    .slice()
    .sort((first, second) =>
      String(first.name || '').localeCompare(String(second.name || ''))
    );

  const featuredBrands = activeBrands.filter((brand) => brand.featured);

  return featuredBrands.length > 0 ? featuredBrands : activeBrands;
}
