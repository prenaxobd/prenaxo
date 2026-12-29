export const AI_FEATURES = [
  { id: 'productSeo', label: 'Product SEO generation' },
  { id: 'productDescription', label: 'Product description generation' },
  { id: 'bilingualContent', label: 'Bengali / English content generation' },
  { id: 'facebookAdCopy', label: 'Facebook ad copy generation' },
  { id: 'productTitleOptimization', label: 'Product title optimization' },
  { id: 'marketingContent', label: 'Marketing content generation' },
];

export const AI_FEATURE_PERMISSIONS = {
  productSeo: ['seo.edit'],
  productDescription: ['products.edit'],
  bilingualContent: ['products.edit', 'marketing.create'],
  facebookAdCopy: ['marketing.create'],
  productTitleOptimization: ['products.edit'],
  marketingContent: ['marketing.create'],
};

export function getDefaultAIFeatures() {
  return Object.fromEntries(AI_FEATURES.map(({ id }) => [id, false]));
}

export function normalizeAIFeatures(value) {
  const defaults = getDefaultAIFeatures();
  if (!value || typeof value !== 'object' || Array.isArray(value)) return defaults;

  for (const { id } of AI_FEATURES) {
    defaults[id] = value[id] === true;
  }

  return defaults;
}
