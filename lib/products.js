import { prisma } from './prisma';
import { cache } from 'react';
import { unstable_cache } from 'next/cache';
import { getCategorySubtreeIds } from './category-tree';
import { interleaveProductsByCategory } from './interleave-products-by-category';

const publicProductSeoSelect = {
  id: true,
  productId: true,
  metaTitle: true,
  metaDescription: true,
  focusKeyword: true,
  secondaryKeywords: true,
  canonicalUrl: true,
  robotsIndex: true,
  robotsFollow: true,
  ogTitle: true,
  ogDescription: true,
  ogImage: true,
  twitterTitle: true,
  twitterDescription: true,
  twitterImage: true,
  schemaType: true,
  schemaJson: true,
  seoScore: true,
  createdAt: true,
  updatedAt: true,
};


/* =====================================================
   GET ALL PRODUCTS
===================================================== */

async function loadProducts() {
  try {
    const products = await prisma.product.findMany({
      where: {
        active: true,
      },

      include: {
        /* =================================================
           CATEGORY
        ================================================= */

        category: true,

        /* =================================================
           BRAND
        ================================================= */

        brandRelation: true,

        /* =================================================
           PRODUCT IMAGES
        ================================================= */

        images: {
          orderBy: {
            sortOrder: 'asc',
          },
        },

        /* =================================================
           APPROVED REVIEWS
        ================================================= */

        reviews: {
          where: {
            approved: true,
          },

          select: {
            rating: true,
            approved: true,
          },
        },

        /* =================================================
           VARIANTS
        ================================================= */

        variants: true,

        /* =================================================
           COMBO ITEMS
        ================================================= */

        comboItems: {
          include: {
            includedProduct: {
              include: {
                images: {
                  orderBy: {
                    sortOrder: 'asc',
                  },
                },
              },
            },
          },
        },
      },

      orderBy: {
        createdAt: 'desc',
      },
    });


    /* =====================================================
       PRODUCT SEO
    ===================================================== */

    const productIds = products.map(
      (product) => product.id
    );

    const seoRows =
      productIds.length > 0
        ? await prisma.productSEO.findMany({
            where: {
              productId: {
                in: productIds,
              },
            },
            select: publicProductSeoSelect,
          })
        : [];

    const seoByProduct = new Map(
      seoRows.map((row) => [
        row.productId,
        row,
      ])
    );


    return products.map((product) =>
      normalizeProduct({
        ...product,
        seo:
          seoByProduct.get(product.id) ||
          null,
      })
    );

  } catch (error) {
    console.error(
      'getProducts error:',
      error
    );

    return [];
  }
}


export const getProducts = unstable_cache(
  loadProducts,
  ['products-list'],
  { tags: ['products', 'categories', 'brands', 'seo'], revalidate: 60 }
);

/* =====================================================
  GET SINGLE PRODUCT
===================================================== */

const getCachedProduct = unstable_cache(async function getProduct(slug) {
  try {
    const product =
      await prisma.product.findUnique({
        where: {
          slug,
        },

        include: {
          /* =================================================
             CATEGORY
          ================================================= */

          category: {
            select: {
              id: true,
              name: true,
              slug: true,
              enableWeightVariants: true,
              attributes: {
                select: {
                  attribute: {
                    select: {
                      id: true,
                      name: true,
                      slug: true,
                      kind: true,
                      values: {
                        where: { active: true },
                        orderBy: [{ sortOrder: 'asc' }, { name: 'asc' }],
                        select: {
                          id: true,
                          name: true,
                          slug: true,
                          hexValue: true,
                          sortOrder: true,
                        },
                      },
                    },
                  },
                },
              },
            },
          },

          /* =================================================
             BRAND RELATION
          ================================================= */

          brandRelation: true,

          /* =================================================
             IMAGES
          ================================================= */

          images: {
            orderBy: {
              sortOrder: 'asc',
            },
            select: {
              id: true,
              url: true,
              alt: true,
              sortOrder: true,
            },
          },

          /* =================================================
             VARIANTS
          ================================================= */

          variants: {
            select: {
              id: true,
              name: true,
              size: true,
              color: true,
              price: true,
              regularPrice: true,
              salePrice: true,
              stock: true,
              sku: true,
              attributeValues: {
                select: {
                  attributeValue: {
                    select: {
                      id: true,
                      name: true,
                      slug: true,
                      hexValue: true,
                      attribute: {
                        select: { id: true, name: true, slug: true },
                      },
                    },
                  },
                },
              },
            },
          },

          attributeValues: {
            select: {
              attributeValue: {
                select: {
                  id: true,
                  name: true,
                  slug: true,
                  hexValue: true,
                  attribute: {
                    select: { id: true, name: true, slug: true },
                  },
                },
              },
            },
          },

          /* =================================================
             COMBO ITEMS
          ================================================= */

          comboItems: {
            include: {
              includedProduct: {
                select: {
                  id: true,
                  name: true,
                  images: {
                    orderBy: {
                      sortOrder: 'asc',
                    },
                    take: 1,
                    select: { id: true, url: true, alt: true },
                  },
                },
              },
            },
          },

          /* =================================================
             ALL REVIEWS
          ================================================= */

          reviews: {
            where: {
              approved: true,
            },
            select: {
              id: true,
              rating: true,
              comment: true,
              approved: true,
              verifiedPurchase: true,
              createdAt: true,
              user: {
                select: {
                  id: true,
                  name: true,
                  image: true,
                },
              },
            },

            orderBy: {
              createdAt: 'desc',
            },
            take: 20,
          },
        },
      });


    if (!product) return null;


    /* =====================================================
       PRODUCT SEO
    ===================================================== */

    const [seo, reviewAggregate, reviewRatingCounts] = await Promise.all([
      prisma.productSEO.findUnique({
        where: {
          productId: product.id,
        },
        select: publicProductSeoSelect,
      }),
      prisma.review.aggregate({
        where: { productId: product.id, approved: true },
        _avg: { rating: true },
        _count: { _all: true },
      }),
      prisma.review.groupBy({
        by: ['rating'],
        where: { productId: product.id, approved: true },
        _count: { _all: true },
      }),
    ]);

    const normalizedProduct = normalizeProduct({
      ...product,
      seo,
    });

    const ratingDistribution = { 5: 0, 4: 0, 3: 0, 2: 0, 1: 0 };
    for (const ratingCount of reviewRatingCounts) {
      if (ratingCount.rating >= 1 && ratingCount.rating <= 5) {
        ratingDistribution[ratingCount.rating] = ratingCount._count._all;
      }
    }

    return {
      ...normalizedProduct,
      reviewSummary: {
        count: reviewAggregate._count._all,
        average: Number(reviewAggregate._avg.rating || 0),
        ratingDistribution,
      },
    };

  } catch (error) {
    console.error(
      'getProduct error:',
      error
    );
    throw error;
  }
}, ['product-by-slug'], {
  tags: ['products', 'categories', 'brands', 'seo'],
  revalidate: 60,
});

export const getProduct = cache((slug) => getCachedProduct(slug));


/* =====================================================
   NORMALIZE PRODUCT
===================================================== */

function normalizeProduct(product) {

  /* =====================================================
     APPROVED REVIEWS
  ===================================================== */

  const approvedReviews =
    Array.isArray(product.reviews)
      ? product.reviews.filter(
          (review) =>
            review.approved === true
        )
      : [];


  /* =====================================================
     REVIEW COUNT
  ===================================================== */

  const hasReviewStats =
    Number.isFinite(Number(product.reviewCount)) &&
    Number.isFinite(Number(product.rating));

  const reviewCount =
    hasReviewStats
      ? Number(product.reviewCount)
      : approvedReviews.length;


  /* =====================================================
     TOTAL RATING
  ===================================================== */

  const totalRating =
    approvedReviews.reduce(
      (total, review) =>
        total +
        Number(
          review.rating || 0
        ),
      0
    );


  /* =====================================================
     AVERAGE RATING
  ===================================================== */

  const rating =
    hasReviewStats
      ? Number(Number(product.rating).toFixed(1))
      : reviewCount > 0
      ? Number(
          (
            totalRating /
            reviewCount
          ).toFixed(1)
        )
      : 0;


  /* =====================================================
     NORMALIZED PRODUCT
  ===================================================== */

  const weightVariants = product.category?.enableWeightVariants
    ? (product.variants || []).filter((variant) => variant.name && variant.regularPrice != null)
    : [];
  const lowestWeightVariant = weightVariants.reduce((lowest, variant) => {
    const price = Number(variant.salePrice ?? variant.regularPrice);
    return !lowest || price < Number(lowest.salePrice ?? lowest.regularPrice) ? variant : lowest;
  }, null);

  return serializeProductData({

    ...product,


    /* =================================================
       PRICE
    ================================================= */

    regularPrice: lowestWeightVariant
      ? Number(lowestWeightVariant.regularPrice)
      : Number(product.regularPrice || 0),


    salePrice: lowestWeightVariant
      ? (lowestWeightVariant.salePrice == null ? null : Number(lowestWeightVariant.salePrice))
      : product.salePrice === null
        ? null
        : Number(product.salePrice),


    costPrice:
      product.costPrice === null
        ? null
        : Number(
            product.costPrice
          ),


    /* =================================================
       RATING
    ================================================= */

    rating,


    /* =================================================
       REVIEW COUNT
    ================================================= */

    reviewCount,


    /* =================================================
       VARIANTS
    ================================================= */

    variants:
      product.variants?.map(
        (variant) => ({
          ...variant,

          price:
            variant.price === null
              ? null
              : Number(
                  variant.price
                ),
          regularPrice:
            variant.regularPrice === null
              ? null
              : Number(variant.regularPrice),
          salePrice:
            variant.salePrice === null
              ? null
              : Number(variant.salePrice),
        })
      ) || [],


    /* =================================================
       REVIEWS
    ================================================= */

    reviews:
      product.reviews || [],
  });
}


/* =====================================================
   SERIALIZE PRISMA DATA
===================================================== */

function serializeProductData(value) {

  if (
    value === null ||
    value === undefined
  ) {
    return value;
  }


  if (
    typeof value.toNumber === 'function' &&
    typeof value.toString === 'function'
  ) {
    return Number(value);
  }


  if (Array.isArray(value)) {
    return value.map(
      serializeProductData
    );
  }


  if (
    typeof value === 'object' &&
    !(value instanceof Date)
  ) {
    return Object.fromEntries(
      Object.entries(value).map(
        ([key, nestedValue]) => [
          key,
          serializeProductData(
            nestedValue
          ),
        ]
      )
    );
  }


  return value;
}

async function loadRelatedProducts(productId, categoryId) {
  try {
    const products = await prisma.product.findMany({
      where: {
        active: true,
        id: { not: productId },
        ...(categoryId ? { categoryId } : {}),
      },
      include: {
        category: { select: { id: true, name: true, slug: true } },
        brandRelation: { select: { id: true, name: true, slug: true } },
        images: {
          orderBy: { sortOrder: 'asc' },
          take: 1,
          select: { id: true, url: true, alt: true, sortOrder: true },
        },
        reviews: {
          where: { approved: true },
          select: { rating: true, approved: true },
        },
      },
      orderBy: { createdAt: 'desc' },
      take: 8,
    });

    return products.map(normalizeProduct);
  } catch (error) {
    console.error('getRelatedProducts error:', error);
    return [];
  }
}

async function loadShopProducts({
  category = 'all',
  subcategory = 'all',
  brand = 'all',
  search = '',
  min = '',
  max = '',
  rating = 0,
  availability = 'all',
  sort = 'newest',
  page = 1,
  perPage = 16,
} = {}) {
  try {
    let categoryIds = null;
    if (category !== 'all' || subcategory !== 'all') {
      const categories = await prisma.category.findMany({
        where: { active: true },
        select: { id: true, name: true, slug: true, parentId: true },
      });
      const selectedCategory = categories.find(item => item.slug === category || item.name === category);
      const selectedSubcategory = subcategory !== 'all'
        ? categories.find(item => item.slug === subcategory && (!selectedCategory || item.parentId === selectedCategory.id))
        : null;

      if ((category !== 'all' && !selectedCategory) || (subcategory !== 'all' && !selectedSubcategory)) {
        categoryIds = ['__no_matching_category__'];
      } else {
        const rootId = selectedSubcategory?.id || selectedCategory?.id;
        categoryIds = getCategorySubtreeIds(categories, rootId);
      }
    }

    const priceFilter = {};
    if (min) priceFilter.gte = Number(min);
    if (max) priceFilter.lt = Number(max);

    const filters = [
      { active: true },
      ...(categoryIds ? [{ categoryId: { in: categoryIds } }] : []),
      ...(brand !== 'all'
        ? [{ OR: [{ brand }, { brandRelation: { is: { name: brand } } }] }]
        : []),
      ...(search.trim()
        ? [{
            OR: [
              { name: { contains: search.trim() } },
              { sku: { contains: search.trim() } },
              { brand: { contains: search.trim() } },
              { shortDescription: { contains: search.trim() } },
              { description: { contains: search.trim() } },
              { category: { is: { name: { contains: search.trim() } } } },
              { brandRelation: { is: { name: { contains: search.trim() } } } },
            ],
          }]
        : []),
      ...(availability === 'in-stock' ? [{ stock: { gt: 0 } }] : []),
      ...(availability === 'out-of-stock' ? [{ stock: { lte: 0 } }] : []),
      ...(Object.keys(priceFilter).length
        ? [{
            OR: [
              { salePrice: null, regularPrice: priceFilter },
              { salePrice: { not: null, ...priceFilter } },
            ],
          }]
        : []),
    ];

    const where = filters.length === 1 ? filters[0] : { AND: filters };

    const reviewStats = (rating || sort === 'best-sellers' || sort === 'top-rated')
      ? await prisma.review.groupBy({
          by: ['productId'],
          where: {
            approved: true,
            product: { active: true },
          },
          _avg: { rating: true },
          _count: { rating: true },
        })
      : [];

    const statsByProduct = new Map(
      reviewStats.map((item) => [
        item.productId,
        {
          rating: Number(item._avg.rating || 0),
          reviewCount: item._count.rating,
        },
      ])
    );

    const ratingProductIds = rating
      ? reviewStats
          .filter((item) => Number(item._avg.rating || 0) >= Number(rating))
          .map((item) => item.productId)
      : null;

    if (ratingProductIds) {
      where.id = { in: ratingProductIds };
    }

    const orderBy = sort === 'price-low'
      ? [{ salePrice: 'asc' }, { regularPrice: 'asc' }, { createdAt: 'desc' }]
      : sort === 'price-high'
        ? [{ salePrice: 'desc' }, { regularPrice: 'desc' }, { createdAt: 'desc' }]
        : sort === 'featured'
          ? [{ featured: 'desc' }, { createdAt: 'desc' }]
          : { createdAt: 'desc' };

    const metadataSort = sort === 'best-sellers' || sort === 'top-rated';
    const interleaveCategorySort = sort === 'newest' && categoryIds === null;
    const pageNumber = Math.max(1, Number(page) || 1);
    const pageSize = Math.max(1, Number(perPage) || 16);
    const productSelect = {
      id: true,
      name: true,
      slug: true,
      regularPrice: true,
      salePrice: true,
      stock: true,
      category: {
        select: {
          id: true,
          name: true,
          slug: true,
          enableWeightVariants: true,
        },
      },
      variants: {
        select: {
          id: true,
          name: true,
          price: true,
          regularPrice: true,
          salePrice: true,
          stock: true,
        },
      },
      images: {
        orderBy: { sortOrder: 'asc' },
        take: 1,
        select: { id: true, url: true, alt: true, sortOrder: true },
      },
    };
    const countPromise = prisma.product.count({ where });
    let total;
    let products;
    let pageIds = null;
    if (metadataSort) {
      const [count, candidates] = await Promise.all([
        countPromise,
        prisma.product.findMany({
          where,
          select: { id: true, featured: true, createdAt: true },
        }),
      ]);
      total = count;

      pageIds = candidates
        .sort((first, second) => {
          const firstStats = statsByProduct.get(first.id) || { rating: 0, reviewCount: 0 };
          const secondStats = statsByProduct.get(second.id) || { rating: 0, reviewCount: 0 };
          if (sort === 'top-rated') {
            return secondStats.rating - firstStats.rating ||
              secondStats.reviewCount - firstStats.reviewCount ||
              second.createdAt - first.createdAt;
          }
          return (
            (secondStats.reviewCount * 12 + secondStats.rating * 10 + (second.featured ? 30 : 0)) -
            (firstStats.reviewCount * 12 + firstStats.rating * 10 + (first.featured ? 30 : 0))
          ) || secondStats.rating - firstStats.rating || second.createdAt - first.createdAt;
        })
        .slice((pageNumber - 1) * pageSize, pageNumber * pageSize)
        .map((product) => product.id);
      products = await prisma.product.findMany({
        where: { id: { in: pageIds } },
        select: productSelect,
      });
    } else if (interleaveCategorySort) {
      const [count, candidates] = await Promise.all([
        countPromise,
        prisma.product.findMany({
          where,
          select: { id: true, categoryId: true },
          orderBy: [{ createdAt: 'desc' }, { id: 'asc' }],
        }),
      ]);
      total = count;

      pageIds = interleaveProductsByCategory(candidates)
        .slice((pageNumber - 1) * pageSize, pageNumber * pageSize)
        .map((product) => product.id);
      products = await prisma.product.findMany({
        where: { id: { in: pageIds } },
        select: productSelect,
      });
    } else {
      [total, products] = await Promise.all([
        countPromise,
        prisma.product.findMany({
          where,
          select: productSelect,
          orderBy,
          skip: (pageNumber - 1) * pageSize,
          take: pageSize,
        }),
      ]);
    }

    if (!rating && !metadataSort && products.length) {
      const pageReviewStats = await prisma.review.groupBy({
        by: ['productId'],
        where: {
          approved: true,
          productId: { in: products.map((product) => product.id) },
        },
        _avg: { rating: true },
        _count: { rating: true },
      });

      for (const item of pageReviewStats) {
        statsByProduct.set(item.productId, {
          rating: Number(item._avg.rating || 0),
          reviewCount: item._count.rating,
        });
      }
    }

    if (pageIds) {
      const productsById = new Map(products.map((product) => [product.id, product]));
      products.sort((first, second) => pageIds.indexOf(first.id) - pageIds.indexOf(second.id));
      products.splice(0, products.length, ...pageIds.map((id) => productsById.get(id)).filter(Boolean));
    }

    return {
      products: products.map((product) => normalizeProduct({
        ...product,
        ...(statsByProduct.get(product.id) || { rating: 0, reviewCount: 0 }),
      })),
      total,
      page: pageNumber,
      totalPages: Math.max(1, Math.ceil(total / pageSize)),
    };
  } catch (error) {
    console.error('getShopProducts error:', error);
    throw error;
  }
}

export const getRelatedProducts = unstable_cache(
  loadRelatedProducts,
  ['related-products'],
  { tags: ['products', 'categories', 'brands'], revalidate: 60 }
);

export function getShopProducts(options = {}) {
  const cacheKey = JSON.stringify({
    category: options.category || 'all',
    subcategory: options.subcategory || 'all',
    brand: options.brand || 'all',
    search: options.search || '',
    min: options.min || '',
    max: options.max || '',
    rating: Number(options.rating || 0),
    availability: options.availability || 'all',
    sort: options.sort || 'newest',
    interleaveCategories:
      (options.category || 'all') === 'all' &&
      (options.subcategory || 'all') === 'all' &&
      (options.sort || 'newest') === 'newest',
    page: Math.max(1, Number(options.page) || 1),
    perPage: Math.max(1, Number(options.perPage) || 16),
  });

  return unstable_cache(
    () => loadShopProducts(options),
    ['shop-products', cacheKey],
    { tags: ['products', 'categories', 'brands'], revalidate: 60 }
  )();
}