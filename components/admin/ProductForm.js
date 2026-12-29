'use client';
import OptimizedImage from '@/components/OptimizedImage';

import { startTransition, useEffect, useMemo, useState } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';

import {
  Save,
  UploadCloud,
  X,
  Image as ImageIcon,
  Sparkles,
  Bold,
  Italic,
  Underline as UnderlineIcon,
  List,
  ListOrdered,
  Quote,
  Code2,
  Link as LinkIcon,
  ImagePlus,
  Undo2,
  Redo2,
  AlignLeft,
  AlignCenter,
  AlignRight,
  Search,
  Plus,
} from 'lucide-react';

import {
  EditorContent,
  useEditor,
} from '@tiptap/react';

import StarterKit from '@tiptap/starter-kit';
import LinkExtension from '@tiptap/extension-link';
import ImageExtension from '@tiptap/extension-image';
import Underline from '@tiptap/extension-underline';

import {
  TextStyle,
  Color,
} from '@tiptap/extension-text-style';
import { getGalleryColorOptions } from '@/components/product/product-option-images';

import TextAlign from '@tiptap/extension-text-align';

import styles from './ProductForm.module.css';

/* =========================================================
   EMPTY FORM
========================================================= */

const emptyForm = (categories = []) => ({
  name: '',
  slug: '',
  sku: '',

  categoryId:
    categories[0]?.id || '',

  regularPrice: '',
  salePrice: '',
  costPrice: '',

  stock: 0,
  lowStock: 5,

  brand: '',
  brandId: '',
  productType: 'SINGLE',
  comboItems: [],
  variants: [],
  weightVariants: [],
  attributeValueIds: [],

  /*
   * SHORT DESCRIPTION
   * Small product summary.
   */
  shortDescription: '',

  /*
   * DESCRIPTION
   * Full product details.
   */
  description: '',

  active: true,
  featured: false,

  images: [],
});

/* =========================================================
   NORMALIZE PRODUCT FOR EDIT MODE
========================================================= */

function normalizeProduct(
  product,
  categories
) {
  if (!product) {
    return emptyForm(categories);
  }

  return {
    name: product.name || '',

    slug: product.slug || '',

    sku: product.sku || '',

    categoryId:
      product.categoryId ||
      product.category?.id ||
      categories[0]?.id ||
      '',

    regularPrice:
      product.regularPrice == null
        ? ''
        : String(
            product.regularPrice
          ),

    salePrice:
      product.salePrice == null
        ? ''
        : String(
            product.salePrice
          ),

    costPrice:
      product.costPrice == null
        ? ''
        : String(
            product.costPrice
          ),

    stock: Number(
      product.stock || 0
    ),

    lowStock: Number(
      product.lowStock || 5
    ),

    brand:
      product.brand || '',

    brandId:
      product.brandId ||
      product.brandRelation?.id ||
      '',

    productType: product.productType || 'SINGLE',
    comboItems: Array.isArray(product.comboItems) ? product.comboItems.map(item => ({ productId: item.includedProductId || item.productId, quantity: Number(item.quantity || 1), product: item.includedProduct || item.product || null })) : [],
    variants: Array.isArray(product.variants) ? product.variants.filter((variant) => !variant.name).map((variant) => ({ id: variant.id, size: variant.size || '', color: variant.color || '', price: variant.price == null ? '' : String(variant.price), stock: Number(variant.stock || 0), sku: variant.sku || '', attributeValueIds: variant.attributeValues?.map((item) => item.attributeValueId) || [] })) : [],
    weightVariants: Array.isArray(product.variants) ? product.variants.filter((variant) => variant.name).map((variant) => ({
      id: variant.id,
      name: variant.name,
      regularPrice: variant.regularPrice == null ? '' : String(variant.regularPrice),
      salePrice: variant.salePrice == null ? '' : String(variant.salePrice),
      stock: Number(variant.stock || 0),
      sku: variant.sku || '',
    })) : [],
    attributeValueIds: Array.isArray(product.attributeValues) ? product.attributeValues.map((item) => item.attributeValueId) : [],

    shortDescription:
      product.shortDescription ||
      '',

    description:
      product.description || '',

    active:
      product.active !== false,

    featured:
      product.featured === true,

    images:
      Array.isArray(
        product.images
      )
        ? product.images.map(
            (image, index) => ({
                id: image.id,
              url: image.url,
              alt:
                image.alt || '',
              sortOrder:
                image.sortOrder ??
                index,
            })
          )
        : [],
  };
}

/* =========================================================
   PRODUCT FORM
========================================================= */

export default function ProductForm({
  mode = 'create',
  product = null,
  categories = [],
  brands = [],
  canEditSeo = false,
}) {
  const router = useRouter();
  const isEdit = mode === 'edit';

  const [form, setForm] =
    useState(() =>
      normalizeProduct(
        product,
        categories
      )
    );

  const [saving, setSaving] =
    useState(false);

  const [message, setMessage] =
    useState('');

  const [error, setError] =
    useState('');

  const [seoDraft, setSeoDraft] = useState(() => (
    canEditSeo ? product?.seo?.aiDraft || null : null
  ));
  const [schemaJsonText, setSchemaJsonText] = useState(() => (
    canEditSeo && product?.seo?.aiDraft?.schemaJson
      ? JSON.stringify(product.seo.aiDraft.schemaJson, null, 2)
      : ''
  ));
  const [seoBusy, setSeoBusy] = useState(false);
  const [seoMessage, setSeoMessage] = useState('');
  const [seoSearchConsoleInfo, setSeoSearchConsoleInfo] = useState(null);
  const [createdProductId, setCreatedProductId] = useState('');

  const [imageUrl, setImageUrl] = useState('');
  const [comboSearch, setComboSearch] = useState('');
  const [comboResults, setComboResults] = useState([]);
  const discountPercentage = form.regularPrice !== '' && form.salePrice !== '' && Number(form.regularPrice) > Number(form.salePrice)
    ? Math.round(((Number(form.regularPrice) - Number(form.salePrice)) / Number(form.regularPrice)) * 100)
    : 0;

  useEffect(() => {
    if (form.productType !== 'COMBO' || comboSearch.trim().length < 2) {
      startTransition(() => setComboResults([]));
      return undefined;
    }
    const controller = new AbortController();
    const timer = setTimeout(async () => {
      try {
        const response = await fetch(`/api/admin/products?q=${encodeURIComponent(comboSearch.trim())}`, { signal: controller.signal });
        if (response.ok) setComboResults((await response.json()).filter(item => item.id !== product?.id && item.productType !== 'COMBO'));
      } catch (fetchError) {
        if (fetchError.name !== 'AbortError') setComboResults([]);
      }
    }, 250);
    return () => { clearTimeout(timer); controller.abort(); };
  }, [comboSearch, form.productType, product?.id]);

  function addComboItem(item) {
    if (form.comboItems.some(comboItem => comboItem.productId === item.id)) return;
    update('comboItems', [...form.comboItems, { productId: item.id, quantity: 1, product: item }]);
    setComboSearch('');
    setComboResults([]);
  }

  function removeComboItem(productId) {
    update('comboItems', form.comboItems.filter(item => item.productId !== productId));
  }

  const pageTitle = isEdit
    ? 'Edit Product'
    : 'Add New Product';

  const stockStatus = useMemo(() => {
    if (form.stock <= 0) {
      return 'Out of Stock';
    }

    if (
      form.stock <=
      Number(form.lowStock || 0)
    ) {
      return 'Low Stock';
    }

    return 'In Stock';
  }, [
    form.stock,
    form.lowStock,
  ]);

  /* =======================================================
     UPDATE FORM
  ======================================================= */

  function update(
    name,
    value
  ) {
    setForm((current) => ({
      ...current,
      [name]: value,
    }));
  }

  function updateSeoDraft(name, value) {
    setSeoDraft((current) => ({ ...current, [name]: value }));
  }

  function currentProductContext() {
    const selectedBrand = brands.find((brand) => brand.id === form.brandId)?.name;
    return {
      name: form.name.trim(),
      slug: form.slug.trim() || slugify(form.name),
      category: selectedCategory?.name || '',
      brand: selectedBrand || form.brand.trim(),
      shortDescription: form.shortDescription,
      description: form.description,
      sku: form.sku.trim(),
      regularPrice: form.regularPrice === '' ? null : Number(form.regularPrice),
      salePrice: form.salePrice === '' ? null : Number(form.salePrice),
      attributes: configuredAttributes.flatMap((attribute) => (
        attribute.values
          .filter((value) => form.attributeValueIds.includes(value.id))
          .map((value) => `${attribute.name}: ${value.name}`)
      )),
      images: form.images.map((image) => image.url).filter(Boolean),
    };
  }

  function startManualSeoDraft() {
    const savedSeo = product?.seo || {};
    const metaTitle = savedSeo.metaTitle || form.name.trim();
    const metaDescription = savedSeo.metaDescription || form.shortDescription.trim();
    const ogTitle = savedSeo.ogTitle || metaTitle;
    const ogDescription = savedSeo.ogDescription || metaDescription;
    const imageUrl = savedSeo.ogImage || form.images[0]?.url || null;
    const savedSchema = savedSeo.schemaJson;
    const schemaJson = savedSchema
      && typeof savedSchema === 'object'
      && !Array.isArray(savedSchema)
      && savedSchema['@type'] === 'Product'
      && typeof savedSchema.name === 'string'
      ? savedSchema
      : {
      '@context': 'https://schema.org',
      '@type': 'Product',
      name: form.name.trim(),
      ...(form.shortDescription.trim() ? { description: form.shortDescription.trim() } : {}),
      ...(form.sku.trim() ? { sku: form.sku.trim() } : {}),
      };
    const draft = {
      metaTitle,
      metaDescription,
      focusKeyword: savedSeo.focusKeyword || '',
      secondaryKeywords: Array.isArray(savedSeo.secondaryKeywords) ? savedSeo.secondaryKeywords : [],
      ogTitle,
      ogDescription,
      ogImage: imageUrl,
      canonicalUrl: savedSeo.canonicalUrl || '',
      robotsIndex: savedSeo.robotsIndex || 'INDEX',
      robotsFollow: savedSeo.robotsFollow || 'FOLLOW',
      twitterTitle: savedSeo.twitterTitle || ogTitle,
      twitterDescription: savedSeo.twitterDescription || ogDescription,
      twitterImage: savedSeo.twitterImage || imageUrl,
      schemaType: 'Product',
      schemaJson,
      searchIntent: savedSeo.searchIntent || 'Not specified',
      seoScore: savedSeo.seoScore || 0,
      improvementSuggestions: [],
    };
    setSeoDraft(draft);
    setSchemaJsonText(JSON.stringify(schemaJson, null, 2));
    setSeoSearchConsoleInfo(null);
    setSeoMessage('Manual draft ready. Saving or editing it does not publish it.');
  }

  async function generateSeoDraft() {
    if (form.name.trim().length < 2) {
      setSeoMessage('Enter a product name before generating SEO.');
      return;
    }

    setSeoBusy(true);
    setSeoMessage('');
    try {
      const response = await fetch('/api/admin/ai/product-seo', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ product: currentProductContext() }),
      });
      const data = await response.json();
      if (!response.ok) throw new Error(data.error || 'Unable to generate product SEO.');
      setSeoDraft(data.draft);
      setSchemaJsonText(JSON.stringify(data.draft.schemaJson, null, 2));
      setSeoSearchConsoleInfo(data.searchConsole || null);
      setSeoMessage('AI draft generated. Review and edit every field before applying it.');
    } catch (seoError) {
      setSeoMessage(seoError.message || 'Unable to generate product SEO.');
    } finally {
      setSeoBusy(false);
    }
  }

  function getSeoDraftPayload() {
    if (!seoDraft) return null;
    let schemaJson;
    try {
      schemaJson = JSON.parse(schemaJsonText);
    } catch {
      throw new Error('Structured data must be valid JSON.');
    }
    if (
      !schemaJson ||
      typeof schemaJson !== 'object' ||
      Array.isArray(schemaJson) ||
      schemaJson['@type'] !== 'Product' ||
      typeof schemaJson.name !== 'string' ||
      !schemaJson.name.trim() ||
      JSON.stringify(schemaJson).length > 12000
    ) {
      throw new Error('Structured data must contain a named Product and be no larger than 12,000 characters.');
    }

    const draft = { ...seoDraft, schemaJson };
    const textFields = [
      'metaTitle',
      'metaDescription',
      'focusKeyword',
      'ogTitle',
      'ogDescription',
      'twitterTitle',
      'twitterDescription',
      'searchIntent',
    ];
    if (textFields.some((field) => typeof draft[field] !== 'string' || draft[field].length > 191)) {
      throw new Error('SEO text fields must be 191 characters or fewer.');
    }
    if (
      !Array.isArray(draft.secondaryKeywords) ||
      draft.secondaryKeywords.length > 8 ||
      draft.secondaryKeywords.some((keyword) => typeof keyword !== 'string' || !keyword.trim() || keyword.length > 191)
    ) {
      throw new Error('Use up to eight related keywords, each no longer than 191 characters.');
    }
    if (!['INDEX', 'NOINDEX'].includes(draft.robotsIndex) || !['FOLLOW', 'NOFOLLOW'].includes(draft.robotsFollow)) {
      throw new Error('Select valid indexing and link-following options.');
    }
    return draft;
  }

  async function persistSeoDraft(productId, draft) {
    if (!productId) throw new Error('Save the product before saving its SEO draft.');
    const response = await fetch('/api/admin/seo/products/draft', {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ productId, draft }),
    });
    const data = await response.json();
    if (!response.ok) throw new Error(data.error || 'Unable to save SEO draft.');
    if (data.draft) {
      setSeoDraft(data.draft);
      setSchemaJsonText(JSON.stringify(data.draft.schemaJson, null, 2));
    }
    return data;
  }

  async function saveSeoDraft() {
    setSeoBusy(true);
    setSeoMessage('');
    try {
      const saved = await persistSeoDraft(product?.id || createdProductId, getSeoDraftPayload());
      setSeoMessage(`SEO draft saved${saved.updatedAt ? ` at ${new Date(saved.updatedAt).toLocaleString()}` : ''}. It is not published.`);
    } catch (seoError) {
      setSeoMessage(seoError.message || 'Unable to save SEO draft.');
    } finally {
      setSeoBusy(false);
    }
  }

  async function applySeoDraft() {
    setSeoBusy(true);
    setSeoMessage('');
    try {
      const productId = product?.id || createdProductId;
      await persistSeoDraft(productId, getSeoDraftPayload());
      const response = await fetch('/api/admin/seo/products/apply-draft', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ productId }),
      });
      const data = await response.json();
      if (!response.ok) throw new Error(data.error || 'Unable to apply the reviewed SEO draft.');
      setSeoDraft(null);
      setSchemaJsonText('');
      setSeoMessage('Reviewed SEO draft applied to the live product metadata.');
      router.refresh();
    } catch (seoError) {
      setSeoMessage(seoError.message || 'Unable to apply the reviewed SEO draft.');
    } finally {
      setSeoBusy(false);
    }
  }

  function updateImageAlt(index, alt) {
    setForm((current) => ({
      ...current,
      images: current.images.map((image, imageIndex) => (
        imageIndex === index ? { ...image, alt } : image
      )),
    }));
  }

  function updateVariant(index, name, value) {
    setForm((current) => ({ ...current, variants: current.variants.map((variant, variantIndex) => variantIndex === index ? { ...variant, [name]: value } : variant) }));
  }

  function addVariant() {
    setForm((current) => ({
      ...current,
      variants: [...current.variants, {
        size: '',
        color: '',
        price: '',
        stock: 0,
        sku: '',
        attributeValueIds: [],
      }],
    }));
  }

  function removeVariant(index) {
    setForm((current) => ({
      ...current,
      variants: current.variants.filter((_, variantIndex) => variantIndex !== index),
    }));
  }

  function updateWeightVariant(index, name, value) {
    setForm((current) => ({
      ...current,
      weightVariants: current.weightVariants.map((variant, variantIndex) => (
        variantIndex === index ? { ...variant, [name]: value } : variant
      )),
    }));
  }

  function addWeightVariant() {
    setForm((current) => ({
      ...current,
      weightVariants: [...current.weightVariants, {
        name: '',
        regularPrice: '',
        salePrice: '',
        stock: 0,
        sku: '',
      }],
    }));
  }

  function removeWeightVariant(index) {
    setForm((current) => ({
      ...current,
      weightVariants: current.weightVariants.filter((_, variantIndex) => variantIndex !== index),
    }));
  }

  function updateVariantAttribute(index, attribute, valueId) {
    const attributeValueIds = new Set(attribute.values.map((value) => value.id));
    setForm((current) => ({
      ...current,
      attributeValueIds: valueId
        ? [...new Set([...current.attributeValueIds, valueId])]
        : current.attributeValueIds,
      variants: current.variants.map((variant, variantIndex) => {
        if (variantIndex !== index) return variant;
        const selectedIds = (variant.attributeValueIds || []).filter((id) => !attributeValueIds.has(id));
        return {
          ...variant,
          attributeValueIds: valueId ? [...selectedIds, valueId] : selectedIds,
        };
      }),
    }));
  }

  const selectedCategory = categories.find((category) => category.id === form.categoryId);
  const showWeightVariants = Boolean(selectedCategory?.enableWeightVariants || form.weightVariants.length);
  const configuredAttributes = (selectedCategory?.attributes || [])
    .map((categoryAttribute) => categoryAttribute?.attribute)
    .filter((attribute) => attribute && attribute.active !== false)
    .map((attribute) => ({
      ...attribute,
      values: Array.isArray(attribute.values)
        ? attribute.values.filter((value) => value.active)
        : [],
    }));
  const configuredColorAttribute = configuredAttributes.find((attribute) =>
    String(attribute.kind || '').toUpperCase() === 'COLOR' ||
    /colou?r/i.test(`${attribute.slug || ''} ${attribute.name || ''}`)
  );
  const galleryColorLabels = getGalleryColorOptions({
    name: form.name,
    images: form.images,
  }).map((option) => option.name);
  const productOptionAttributes = galleryColorLabels.length
    ? configuredAttributes.filter((attribute) =>
        attribute.id !== configuredColorAttribute?.id
      )
    : configuredAttributes;

  function handleCategoryChange(categoryId) {
    const category = categories.find((item) => item.id === categoryId);
    const categoryValueIds = new Set(
      (category?.attributes || []).flatMap((categoryAttribute) => (
        Array.isArray(categoryAttribute?.attribute?.values)
          ? categoryAttribute.attribute.values.map((value) => value.id)
          : []
      ))
    );
    setForm((current) => ({
      ...current,
      categoryId,
      attributeValueIds: current.attributeValueIds.filter((valueId) => categoryValueIds.has(valueId)),
    }));
  }

  function toggleAttributeValue(valueId, checked) {
    setForm((current) => ({
      ...current,
      attributeValueIds: checked
        ? [...new Set([...current.attributeValueIds, valueId])]
        : current.attributeValueIds.filter((id) => id !== valueId),
      variants: checked
        ? current.variants
        : current.variants.map((variant) => ({
            ...variant,
            attributeValueIds: (variant.attributeValueIds || []).filter((id) => id !== valueId),
          })),
    }));
  }

  /* =======================================================
     SLUGIFY
  ======================================================= */

  function slugify(value) {
    return value
      .toLowerCase()
      .trim()
      .replace(
        /[^a-z0-9\s-]/g,
        ''
      )
      .replace(
        /\s+/g,
        '-'
      )
      .replace(
        /-+/g,
        '-'
      );
  }

  /* =======================================================
     NAME CHANGE
  ======================================================= */

  function handleNameChange(
    value
  ) {
    setForm((current) => ({
      ...current,

      name: value,

      slug:
        current.slug &&
        isEdit
          ? current.slug
          : slugify(value),
    }));
  }

  /* =======================================================
     SUBMIT
  ======================================================= */

  async function submitForm(
    event
  ) {
    event.preventDefault();

    setSaving(true);
    setMessage('');
    setError('');

    try {
      if (!form.name.trim()) {
        throw new Error(
          'Product name is required.'
        );
      }

      if (!form.categoryId) {
        throw new Error(
          'Please select a category.'
        );
      }

      if (form.productType === 'COMBO' && form.comboItems.length === 0) {
        throw new Error('Add at least one product to this combo.');
      }

      const weightVariants = form.weightVariants.filter((variant) => (
        variant.name.trim() ||
        variant.regularPrice !== '' ||
        variant.salePrice !== '' ||
        variant.sku.trim() ||
        Number(variant.stock) > 0
      ));
      if (weightVariants.some((variant) => !variant.name.trim() || variant.regularPrice === '')) {
        throw new Error('Each weight variant needs a name and regular price.');
      }
      const weightNames = weightVariants.map((variant) => variant.name.trim().toLocaleLowerCase());
      if (new Set(weightNames).size !== weightNames.length) {
        throw new Error('Weight variant names must be unique.');
      }
      if (weightVariants.some((variant) => variant.salePrice !== '' && Number(variant.salePrice) > Number(variant.regularPrice))) {
        throw new Error('A weight variant sale price cannot be greater than its regular price.');
      }
      if (weightVariants.length && !selectedCategory?.enableWeightVariants) {
        throw new Error('Remove the weight variants or enable them for the selected category.');
      }

      /*
       * SHORT DESCRIPTION
       * Saved separately from full description.
       */
      const shortDescription =
        form.shortDescription
          ?.trim() || null;

      /*
       * FULL DESCRIPTION
       * Rich HTML content from Tiptap.
       */
      const description =
        form.description || null;

      const payload = {
        name:
          form.name.trim(),

        slug:
          form.slug.trim() ||
          slugify(form.name),

        sku:
          form.sku.trim(),

        categoryId:
          form.categoryId,

        regularPrice:
          form.regularPrice === ''
            ? null
            : Number(
                form.regularPrice
              ),

        salePrice:
          form.salePrice === ''
            ? null
            : Number(
                form.salePrice
              ),

        costPrice:
          form.costPrice === ''
            ? null
            : Number(
                form.costPrice
              ),

        stock: Number(
          form.stock || 0
        ),

        lowStock: Number(
          form.lowStock || 5
        ),

        brand:
          form.brand?.trim() ||
          null,

        brandId:
          form.brandId || null,

        /*
         * SMALL PRODUCT SUMMARY
         */
        shortDescription,

        /*
         * FULL PRODUCT DETAILS
         */
        description,

        active:
          Boolean(
            form.active
          ),

        featured:
          Boolean(
            form.featured
          ),

        productType:
          form.productType ||
          'SINGLE',

        ...(form.productType === 'COMBO'
          ? {
              comboItems:
                form.comboItems.map(
                  (item) => ({
                    productId:
                      item.productId,
                    quantity:
                      Number(
                        item.quantity
                      ),
                  })
                ),
            }
          : {}),

        variants: form.variants.map((variant) => ({
          ...(variant.id ? { id: variant.id } : {}),
          size: variant.size?.trim() || null,
          color: variant.color?.trim() || null,
          price: variant.price === '' ? null : Number(variant.price),
          stock: Number(variant.stock || 0),
          sku: variant.sku.trim(),
          attributeValueIds: variant.attributeValueIds,
        })),

        weightVariants: weightVariants.map((variant) => ({
          ...(variant.id ? { id: variant.id } : {}),
          name: variant.name.trim(),
          regularPrice: Number(variant.regularPrice),
          salePrice: variant.salePrice === '' ? null : Number(variant.salePrice),
          stock: Number(variant.stock || 0),
          sku: variant.sku.trim(),
        })),

        attributeValueIds: form.attributeValueIds,

        images:
          form.images.map(
            (
              image,
              index
            ) => ({
              ...(image.id
                ? { id: image.id }
                : {}),
              url: image.url,

              alt:
                image.alt ||
                null,

              sortOrder:
                index,
            })
          ),
      };

      const seoDraftPayload = canEditSeo && seoDraft ? getSeoDraftPayload() : null;
      const currentProductId = product?.id || createdProductId;
      const isExistingProduct = Boolean(currentProductId);
      const response =
        await fetch(
          '/api/admin/products',
          {
              method: isExistingProduct
              ? 'PATCH'
              : 'POST',

            headers: {
              'Content-Type':
                'application/json',
            },

            body: JSON.stringify(
              isExistingProduct
                ? {
                    id:
                      currentProductId,
                    ...payload,
                  }
                : payload
            ),
          }
        );

      const data =
        await response.json();

      if (!response.ok) {
        throw new Error(
          data?.error ||
            'Unable to save product.'
        );
      }

      const savedProductId = data.id || currentProductId;
      if (seoDraftPayload) {
        try {
          await persistSeoDraft(savedProductId, seoDraftPayload);
        } catch (seoError) {
          if (!isExistingProduct && savedProductId) setCreatedProductId(savedProductId);
          throw new Error(`Product was saved, but its SEO draft was not saved: ${seoError.message} Retry Save Product to continue.`);
        }
      }

      /* =================================================
         EDIT SUCCESS
      ================================================= */

      if (isExistingProduct) {
        setMessage(
          'Product updated successfully.'
        );

        if (isEdit) {
          setTimeout(() => {
            router.push('/admin/products');
          }, 500);
        }
      }

      /* =================================================
         CREATE SUCCESS
      ================================================= */

      else {
        setMessage(
          seoDraftPayload
            ? 'Product created and SEO draft saved. Review it before applying.'
            : 'Product created successfully.'
        );

        if (seoDraftPayload && savedProductId) {
          router.push(`/admin/products/new?edit=${encodeURIComponent(savedProductId)}`);
        } else {
          setCreatedProductId('');
          setSeoDraft(null);
          setSchemaJsonText('');
          setForm(emptyForm(categories));
        }
      }
    } catch (err) {
      setError(
        err?.message ||
          'Something went wrong.'
      );
    } finally {
      setSaving(false);
    }
  }

  /* =======================================================
     IMAGE UPLOAD
  ======================================================= */

  async function handleFiles(
    event
  ) {
    const files =
      Array.from(
        event.target.files ||
          []
      );

    const allowed =
      files.filter(
        (file) =>
          [
            'image/jpeg',
            'image/png',
            'image/webp',
          ].includes(
            file.type
          )
      );

    const maxSize =
      5 * 1024 * 1024;

    const valid =
      allowed.filter(
        (file) =>
          file.size <=
          maxSize
      );

    try {
      const newImages = [];

      for (const file of valid.slice(0, Math.max(0, 8 - form.images.length))) {
        const body = new FormData();
        body.append('file', file);
        const response = await fetch('/api/admin/upload', {
          method: 'POST',
          body,
        });
        const data = await response.json();

        if (!response.ok) {
          throw new Error(data?.error || 'Image upload failed.');
        }

        newImages.push({
          url: data.url,
          alt: form.name || '',
          sortOrder: 0,
        });
      }

      setForm((current) => ({
        ...current,
        images: [...current.images, ...newImages].slice(0, 8),
      }));
    } catch (uploadError) {
      setError(uploadError.message || 'Image upload failed.');
    }

    event.target.value = '';
  }

  function addImageUrl() {
    const url = imageUrl.trim();
    let parsedUrl;

    try {
      parsedUrl = new URL(url);
    } catch {
      setError('Enter a valid image URL.');
      return;
    }

    if (!['http:', 'https:'].includes(parsedUrl.protocol)) {
      setError('Image URLs must use HTTP or HTTPS.');
      return;
    }

    if (form.images.length >= 8) {
      setError('A product can have at most 8 images.');
      return;
    }

    setError('');
    setForm((current) => ({
      ...current,
      images: [
        ...current.images,
        {
          url: parsedUrl.href,
          alt: form.name || '',
          sortOrder: current.images.length,
        },
      ],
    }));
    setImageUrl('');
  }

  /* =======================================================
     REMOVE IMAGE
  ======================================================= */

  function removeImage(
    index
  ) {
    setForm(
      (current) => ({
        ...current,

        images:
          current.images.filter(
            (
              _,
              imageIndex
            ) =>
              imageIndex !==
              index
          ),
      })
    );
  }

  /* =======================================================
     MOVE IMAGE
  ======================================================= */

  function moveImage(
    index,
    direction
  ) {
    setForm(
      (current) => {
        const images = [
          ...current.images,
        ];

        const target =
          direction ===
          'left'
            ? index - 1
            : index + 1;

        if (
          target < 0 ||
          target >=
            images.length
        ) {
          return current;
        }

        [
          images[index],
          images[target],
        ] = [
          images[target],
          images[index],
        ];

        return {
          ...current,
          images,
        };
      }
    );
  }

  /* =======================================================
     RENDER
  ======================================================= */

  return (
    <div
      className={
        styles.page
      }
    >
      <form
        onSubmit={
          submitForm
        }
      >
        {/* =================================================
            HEADER
        ================================================= */}

        <div
          className={
            styles.header
          }
        >
          <div>
            <div
              className={
                styles.eyebrow
              }
            >
              CATALOGUE
            </div>

            <h1>
              {pageTitle}
            </h1>

            <div
              className={
                styles.breadcrumb
              }
            >
              <Link href="/admin">
                Dashboard
              </Link>

              <span>›</span>

              <Link href="/admin/products">
                Products
              </Link>

              <span>›</span>

              <span>
                {isEdit
                  ? 'Edit'
                  : 'Add New'}
              </span>
            </div>
          </div>

          <div
            className={
              styles.headerActions
            }
          >
            <Link
              href={
                isEdit &&
                product?.id
                  ? `/admin/products/${product.id}`
                  : '/admin/products'
              }
              className={
                styles.cancelButton
              }
            >
              Cancel
            </Link>

            <button
              type="submit"
              className={
                styles.saveButton
              }
              disabled={saving}
            >
              <Save
                size={16}
              />

              {saving
                ? 'Saving...'
                : 'Save Product'}
            </button>
          </div>
        </div>

        {/* =================================================
            MESSAGE
        ================================================= */}

        {(message ||
          error) && (
          <div
            className={
              error
                ? styles.errorMessage
                : styles.successMessage
            }
          >
            {error ||
              message}
          </div>
        )}

        <div
          className={
            styles.layout
          }
        >
          {/* =================================================
              LEFT COLUMN
          ================================================= */}

          <div
            className={
              styles.leftColumn
            }
          >
            {/* =================================================
                PRODUCT INFORMATION
            ================================================= */}

            <section
              className={
                styles.card
              }
            >
              <SectionTitle>
                Product Information
              </SectionTitle>

              <div
                className={
                  styles.formGrid
                }
              >
                <Field
                  label="Product Name"
                  required
                  className={
                    styles.twoThird
                  }
                >
                  <input
                    value={
                      form.name
                    }
                    onChange={(
                      event
                    ) =>
                      handleNameChange(
                        event
                          .target
                          .value
                      )
                    }
                    placeholder="Enter product name"
                  />
                </Field>

                <Field
                  label="SKU"
                  help={discountPercentage ? `Optional - ${discountPercentage}% discount` : 'Optional'}
                >
                  <input
                    value={
                      form.sku
                    }
                    onChange={(
                      event
                    ) =>
                      update(
                        'sku',
                        event
                          .target
                          .value
                      )
                    }
                    placeholder="Leave empty for auto SKU"
                  />
                </Field>

                <Field
                  label="Slug"
                  className={
                    styles.twoThird
                  }
                >
                  <input
                    value={
                      form.slug
                    }
                    onChange={(
                      event
                    ) =>
                      update(
                        'slug',
                        event
                          .target
                          .value
                      )
                    }
                    placeholder="product-slug"
                  />
                </Field>

                {/* =================================================
                    SHORT DESCRIPTION
                    আলাদা field
                ================================================= */}

                <Field
                  label="Short Description"
                  help="Short product summary"
                  className={
                    styles.fullWidth
                  }
                >
                  <textarea
                    value={
                      form.shortDescription
                    }
                    onChange={(
                      event
                    ) =>
                      update(
                        'shortDescription',
                        event
                          .target
                          .value
                      )
                    }
                    placeholder="Write a short description of this product..."
                    rows={4}
                  />
                </Field>
              </div>

              {/* =================================================
                  FULL DESCRIPTION
                  Rich text editor
              ================================================= */}

              <div
                className={
                  styles.descriptionField
                }
              >
                <div
                  className={
                    styles.fieldLabel
                  }
                >
                  Description
                </div>

                <div
                  className={
                    styles.descriptionHelp
                  }
                >
                  Full product details,
                  features,
                  specifications and
                  other information.
                </div>

                <RichTextEditor
                  value={
                    form.description
                  }
                  onChange={(
                    value
                  ) =>
                    update(
                      'description',
                      value
                    )
                  }
                />
              </div>
            </section>

            {/* =================================================
                PRICING & STOCK
            ================================================= */}

            <section
              className={
                styles.card
              }
            >
              <SectionTitle>
                Pricing & Stock
              </SectionTitle>

              <div
                className={
                  styles.formGridThree
                }
              >
                <Field
                  label="Regular Price"
                  help="Optional when Sale Price is set"
                >
                  <PriceInput
                    value={
                      form.regularPrice
                    }
                    onChange={(
                      value
                    ) =>
                      update(
                        'regularPrice',
                        value
                      )
                    }
                  />
                </Field>

                <Field
                  label="Sale Price"
                  help="Optional"
                >
                  <PriceInput
                    value={
                      form.salePrice
                    }
                    onChange={(
                      value
                    ) =>
                      update(
                        'salePrice',
                        value
                      )
                    }
                  />
                </Field>

                <Field
                  label="Cost Price"
                  help="Optional"
                >
                  <PriceInput
                    value={
                      form.costPrice
                    }
                    onChange={(
                      value
                    ) =>
                      update(
                        'costPrice',
                        value
                      )
                    }
                  />
                </Field>
              </div>

              <div
                className={
                  styles.formGridThree
                }
              >
                <Field
                  label="Stock"
                  required
                >
                  <input
                    type="number"
                    min="0"
                    value={
                      form.stock
                    }
                    onChange={(
                      event
                    ) =>
                      update(
                        'stock',
                        Number(
                          event
                            .target
                            .value
                        )
                      )
                    }
                    placeholder="Enter stock quantity"
                  />
                </Field>

                <Field label="Low Stock Threshold">
                  <input
                    type="number"
                    min="0"
                    value={
                      form.lowStock
                    }
                    onChange={(
                      event
                    ) =>
                      update(
                        'lowStock',
                        Number(
                          event
                            .target
                            .value
                        )
                      )
                    }
                    placeholder="5"
                  />
                </Field>

                <Field label="Stock Status">
                  <div
                    className={`${styles.stockPreview} ${
                      stockStatus ===
                      'Out of Stock'
                        ? styles.stockOut
                        : stockStatus ===
                          'Low Stock'
                        ? styles.stockLow
                        : styles.stockGood
                    }`}
                  >
                    {
                      stockStatus
                    }
                  </div>
                </Field>
              </div>
            </section>

            {/* =================================================
                PRODUCT ATTRIBUTES
            ================================================= */}

            <section className={styles.card}>
              <SectionTitle>Product Options</SectionTitle>
              <p className={styles.cardDescription}>Select available values for this product from the attributes configured for its category.</p>

              {galleryColorLabels.length > 0 && (
                <p className={styles.cardDescription} role="status">
                  Gallery colors ({galleryColorLabels.join(', ')}) are automatically available as product-page choices. You do not need to select them again here.
                </p>
              )}

              {productOptionAttributes.length > 0 && productOptionAttributes.map((attribute) => <Field key={attribute.id} label={`${attribute.name} (optional)`} className={styles.fullWidth}>
                <div className={styles.attributeOptions}>
                  {attribute.values.map((value) => <label className={styles.attributeOption} key={value.id}>
                    <input className={styles.attributeOptionInput} type="checkbox" checked={form.attributeValueIds.includes(value.id)} onChange={(event) => toggleAttributeValue(value.id, event.target.checked)} />
                    <span className={styles.attributeOptionMark} aria-hidden="true" />
                    <span>{value.name}</span>
                  </label>)}
                </div>
              </Field>)}

              {productOptionAttributes.length === 0 && <p className={styles.cardDescription}>{galleryColorLabels.length ? 'No additional product options are configured for this category.' : 'This category has no configured product attributes.'}</p>}

            </section>

            <section className={styles.card}>
              <SectionTitle>Product Variants</SectionTitle>
              <p className={styles.cardDescription}>Set option-specific SKU, price, stock and values. For options already used in an order or cart, keep SKU, price and option values unchanged; set stock to 0 to stop sales.</p>

              <div className={styles.variantList}>
                {form.variants.map((variant, index) => (
                  <div className={styles.variantCard} key={variant.id || `new-variant-${index}`}>
                    <div className={styles.variantCardHeader}>
                      <strong>Variant {index + 1}</strong>
                      <button type="button" onClick={() => removeVariant(index)} aria-label={`Remove variant ${index + 1}`}>
                        <X size={14} />
                        Remove
                      </button>
                    </div>

                    <div className={styles.formGridThree}>
                      <Field label="Size">
                        <input value={variant.size} onChange={event => updateVariant(index, 'size', event.target.value)} placeholder="e.g. Large" />
                      </Field>
                      <Field label="Color">
                        <input value={variant.color} onChange={event => updateVariant(index, 'color', event.target.value)} placeholder="e.g. Black" />
                      </Field>
                      <Field label="Variant SKU" help="Leave blank to generate automatically">
                        <input value={variant.sku} onChange={event => updateVariant(index, 'sku', event.target.value)} placeholder="Auto-generated" />
                      </Field>
                      <Field label="Variant Price" help="Optional; uses product price when blank">
                        <PriceInput value={variant.price} onChange={value => updateVariant(index, 'price', value)} />
                      </Field>
                      <Field label="Variant Stock" required>
                        <input type="number" min="0" step="1" value={variant.stock} onChange={event => updateVariant(index, 'stock', Math.max(0, Number(event.target.value) || 0))} />
                      </Field>
                    </div>

                    {configuredAttributes.length > 0 && (
                      <div className={styles.variantAttributeGrid}>
                        {configuredAttributes.map(attribute => (
                          <Field key={attribute.id} label={attribute.name}>
                            <select
                              value={attribute.values.find(value => variant.attributeValueIds.includes(value.id))?.id || ''}
                              onChange={event => updateVariantAttribute(index, attribute, event.target.value)}
                            >
                              <option value="">Use product default</option>
                              {attribute.values.map(value => <option key={value.id} value={value.id}>{value.name}</option>)}
                            </select>
                          </Field>
                        ))}
                      </div>
                    )}
                  </div>
                ))}
              </div>

              <button type="button" className={styles.addVariantButton} onClick={addVariant}>
                <Plus size={15} /> Add variant
              </button>
            </section>

            {showWeightVariants && (
              <section className={styles.card}>
                <SectionTitle>Weight Variants</SectionTitle>
                <p className={styles.cardDescription}>
                  Set a label, regular price, optional sale price and stock for every pack size.
                  {selectedCategory?.enableWeightVariants
                    ? ''
                    : ' Enable Weight Variants for the selected category, or remove these weights before saving.'}
                </p>

                <div className={styles.variantList}>
                  {form.weightVariants.map((variant, index) => (
                    <div className={styles.variantCard} key={variant.id || `new-weight-${index}`}>
                      <div className={styles.variantCardHeader}>
                        <strong>Weight {index + 1}</strong>
                        <button type="button" onClick={() => removeWeightVariant(index)} aria-label={`Remove weight variant ${index + 1}`}>
                          <X size={14} />
                          Remove
                        </button>
                      </div>
                      <div className={styles.formGridThree}>
                        <Field label="Weight / Unit" required>
                          <input value={variant.name} onChange={event => updateWeightVariant(index, 'name', event.target.value)} placeholder="e.g. 250 GM, 1 KG" />
                        </Field>
                        <Field label="Regular Price" required>
                          <PriceInput value={variant.regularPrice} onChange={value => updateWeightVariant(index, 'regularPrice', value)} />
                        </Field>
                        <Field label="Sale Price" help="Optional">
                          <PriceInput value={variant.salePrice} onChange={value => updateWeightVariant(index, 'salePrice', value)} />
                        </Field>
                        <Field label="Stock Count" required>
                          <input type="number" min="0" step="1" value={variant.stock} onChange={event => updateWeightVariant(index, 'stock', Math.max(0, Number(event.target.value) || 0))} />
                        </Field>
                      </div>
                    </div>
                  ))}
                </div>

                {selectedCategory?.enableWeightVariants && (
                  <button type="button" className={styles.addVariantButton} onClick={addWeightVariant}>
                    <Plus size={15} /> Add New Variant/Weight
                  </button>
                )}
              </section>
            )}

            <section
              className={
                styles.card
              }
            >
              <SectionTitle>
                Product Attributes
              </SectionTitle>

              <div
                className={
                  styles.formGridThree
                }
              >
                <Field label="Weight (kg)">
                  <input
                    type="number"
                    min="0"
                    step="0.01"
                    placeholder="0.00"
                  />
                </Field>

                <Field label="Dimensions (L × W × H) (cm)">
                  <div
                    className={
                      styles.dimensions
                    }
                  >
                    <input placeholder="Length" />
                    <input placeholder="Width" />
                    <input placeholder="Height" />
                  </div>
                </Field>

                <Field label="Unit">
                  <select
                    defaultValue=""
                  >
                    <option value="">
                      Select Unit
                    </option>

                    <option value="kg">
                      Kg
                    </option>

                    <option value="g">
                      Gram
                    </option>

                    <option value="pcs">
                      Pieces
                    </option>

                    <option value="box">
                      Box
                    </option>
                  </select>
                </Field>
              </div>
            </section>

            {/* =================================================
                SEO
            ================================================= */}

            {canEditSeo && (
              <section className={styles.card}>
                <SectionTitle icon={<Sparkles size={15} />}>
                  Product SEO Editor
                </SectionTitle>

                <p className={styles.cardDescription}>
                  Generate an editable draft or start one manually. Nothing becomes live until you review and apply the draft.
                </p>

                {product?.seo?.metaTitle && (
                  <p className={styles.seoPublishedNotice}>
                    Current live title: <strong>{product.seo.metaTitle}</strong>
                  </p>
                )}

                <div className={styles.seoNotice}>
                  <Sparkles size={17} />
                  <div>
                    <strong>
                      {seoSearchConsoleInfo?.available
                        ? 'Google Search Console data was included'
                        : 'Search Console data is optional'}
                    </strong>
                    <span>
                      {seoSearchConsoleInfo?.available
                        ? `${seoSearchConsoleInfo.queries.length} Google query rows from ${seoSearchConsoleInfo.startDate} through ${seoSearchConsoleInfo.endDate} informed this draft.`
                        : seoSearchConsoleInfo?.status === 'permission_required'
                          ? 'Your account needs SEO view permission to use connected query data.'
                          : seoSearchConsoleInfo?.status === 'not_connected'
                            ? 'Connect Search Console to include real product query performance. AI never invents search volume or difficulty.'
                            : 'Connected query data is used when available; AI never invents search volume or difficulty.'}
                      {' '}No SEO draft is published automatically.
                    </span>
                    {seoSearchConsoleInfo?.available && seoSearchConsoleInfo.queries.length > 0 && (
                      <span>
                        Google queries: {seoSearchConsoleInfo.queries.map(item => item.query).join(' · ')}
                      </span>
                    )}
                  </div>
                </div>

                <div className={styles.seoActions}>
                  <button
                    type="button"
                    className={styles.seoPrimaryButton}
                    onClick={generateSeoDraft}
                    disabled={seoBusy || saving || form.name.trim().length < 2}
                  >
                    <Sparkles size={14} />
                    {seoBusy ? 'Working...' : 'Generate SEO with AI'}
                  </button>
                  <button
                    type="button"
                    className={styles.seoButton}
                    onClick={startManualSeoDraft}
                    disabled={seoBusy || saving || form.name.trim().length < 2}
                  >
                    Create Manual Draft
                  </button>
                </div>

                {seoDraft && (
                  <>
                    <div className={styles.seoDraftHeading}>
                      <div>
                        <h3>Editable SEO draft</h3>
                        <p>Changes remain private until you choose “Apply Reviewed Draft”.</p>
                      </div>
                      <div className={styles.seoScore} aria-label={`On-page SEO checklist score: ${seoDraft.seoScore} out of 100`}>
                        <strong>{seoDraft.seoScore ?? 0}</strong>
                        <span>On-page score / 100</span>
                      </div>
                    </div>
                    <p className={styles.seoScoreHint}>Heuristic completeness score, not a Google ranking metric.</p>

                    <div className={styles.seoGrid}>
                      <section className={styles.seoGroup}>
                        <h4>Basic SEO</h4>
                        <Field label="Meta title">
                          <input maxLength={191} value={seoDraft.metaTitle || ''} onChange={(event) => updateSeoDraft('metaTitle', event.target.value)} />
                        </Field>
                        <Field label="Meta description">
                          <textarea maxLength={191} value={seoDraft.metaDescription || ''} onChange={(event) => updateSeoDraft('metaDescription', event.target.value)} />
                        </Field>
                        <Field label="Focus keyword">
                          <input maxLength={191} value={seoDraft.focusKeyword || ''} onChange={(event) => updateSeoDraft('focusKeyword', event.target.value)} />
                        </Field>
                        <Field label="Related keywords" help="Comma-separated; no volume or difficulty is implied.">
                          <input
                            value={(seoDraft.secondaryKeywords || []).join(', ')}
                            onChange={(event) => updateSeoDraft('secondaryKeywords', event.target.value.split(',').map((keyword) => keyword.trim()).filter(Boolean).slice(0, 8))}
                          />
                        </Field>
                        <Field label="Search intent">
                          <input maxLength={191} value={seoDraft.searchIntent || ''} onChange={(event) => updateSeoDraft('searchIntent', event.target.value)} />
                        </Field>
                      </section>

                      <section className={styles.seoGroup}>
                        <h4>Social media</h4>
                        <Field label="Open Graph title">
                          <input maxLength={191} value={seoDraft.ogTitle || ''} onChange={(event) => updateSeoDraft('ogTitle', event.target.value)} />
                        </Field>
                        <Field label="Open Graph description">
                          <textarea maxLength={191} value={seoDraft.ogDescription || ''} onChange={(event) => updateSeoDraft('ogDescription', event.target.value)} />
                        </Field>
                        <Field label="Open Graph image URL">
                          <input maxLength={191} value={seoDraft.ogImage || ''} onChange={(event) => updateSeoDraft('ogImage', event.target.value || null)} />
                        </Field>
                        <Field label="X/Twitter title">
                          <input maxLength={191} value={seoDraft.twitterTitle || ''} onChange={(event) => updateSeoDraft('twitterTitle', event.target.value)} />
                        </Field>
                        <Field label="X/Twitter description">
                          <textarea maxLength={191} value={seoDraft.twitterDescription || ''} onChange={(event) => updateSeoDraft('twitterDescription', event.target.value)} />
                        </Field>
                        <Field label="X/Twitter image URL">
                          <input maxLength={191} value={seoDraft.twitterImage || ''} onChange={(event) => updateSeoDraft('twitterImage', event.target.value || null)} />
                        </Field>
                      </section>

                      <section className={styles.seoGroup}>
                        <h4>Advanced SEO</h4>
                        <Field label="Canonical URL">
                          <input maxLength={191} value={seoDraft.canonicalUrl || ''} onChange={(event) => updateSeoDraft('canonicalUrl', event.target.value || null)} />
                        </Field>
                        <Field label="Indexing">
                          <select value={seoDraft.robotsIndex || 'INDEX'} onChange={(event) => updateSeoDraft('robotsIndex', event.target.value)}>
                            <option value="INDEX">Index</option>
                            <option value="NOINDEX">No index</option>
                          </select>
                        </Field>
                        <Field label="Link following">
                          <select value={seoDraft.robotsFollow || 'FOLLOW'} onChange={(event) => updateSeoDraft('robotsFollow', event.target.value)}>
                            <option value="FOLLOW">Follow</option>
                            <option value="NOFOLLOW">No follow</option>
                          </select>
                        </Field>
                      </section>

                      <section className={styles.seoGroup}>
                        <h4>Structured data</h4>
                        <Field label="Schema type">
                          <input value="Product" readOnly />
                        </Field>
                        <Field label="Product JSON-LD" help="Core catalog facts are kept in sync with the product page.">
                          <textarea className={styles.schemaEditor} value={schemaJsonText} onChange={(event) => setSchemaJsonText(event.target.value)} spellCheck={false} />
                        </Field>
                      </section>
                    </div>

                    {Array.isArray(seoDraft.improvementSuggestions) && seoDraft.improvementSuggestions.length > 0 && (
                      <div className={styles.seoSuggestions}>
                        <strong>Suggested improvements</strong>
                        <ul>{seoDraft.improvementSuggestions.map((suggestion, index) => <li key={`${index}-${suggestion}`}>{suggestion}</li>)}</ul>
                      </div>
                    )}

                    {!product?.id && !createdProductId && (
                      <p className={styles.seoScoreHint}>Save the product first. The next Save Product action will save this draft without publishing it.</p>
                    )}
                    <div className={styles.seoActions}>
                      <button
                        type="button"
                        className={styles.seoButton}
                        onClick={saveSeoDraft}
                        disabled={seoBusy || saving || !seoDraft || !(product?.id || createdProductId)}
                      >
                        Save SEO Draft
                      </button>
                      <button
                        type="button"
                        className={styles.seoPrimaryButton}
                        onClick={applySeoDraft}
                        disabled={seoBusy || saving || !seoDraft || !(product?.id || createdProductId)}
                      >
                        Apply Reviewed Draft
                      </button>
                    </div>
                  </>
                )}

                {seoMessage && <p className={styles.seoMessage} role="status">{seoMessage}</p>}
              </section>
            )}
          </div>

          {/* =================================================
              RIGHT COLUMN
          ================================================= */}

          <div
            className={
              styles.rightColumn
            }
          >
            {/* =================================================
                PRODUCT IMAGES
            ================================================= */}

            <section
              className={
                styles.card
              }
            >
              <SectionTitle>
                Product Images
              </SectionTitle>

              <p
                className={
                  styles.cardDescription
                }
              >
                Upload high quality
                images for your
                product.
              </p>

              <label
                className={
                  styles.uploadArea
                }
              >
                <UploadCloud
                  size={35}
                />

                <strong>
                  Drag & drop your
                  file here, or
                </strong>

                <span>
                  Browse Files
                </span>

                <small>
                  JPG, PNG, WEBP /
                  Max 5MB
                </small>

                <input
                  type="file"
                  accept="image/jpeg,image/png,image/webp"
                  multiple
                  hidden
                  onChange={
                    handleFiles
                  }
                />
              </label>

              <div className={styles.urlInputRow}>
                <input
                  type="url"
                  className={styles.urlInput}
                  value={imageUrl}
                  onChange={(event) => setImageUrl(event.target.value)}
                  placeholder="Paste Cloudinary image URL..."
                  aria-label="Product image URL"
                />
                <button
                  type="button"
                  className={styles.addUrlButton}
                  onClick={addImageUrl}
                  disabled={form.images.length >= 8}
                >
                  Add URL
                </button>
              </div>

              <div
                className={
                  styles.galleryHeader
                }
              >
                <span>
                  Image Gallery
                </span>

                <small>
                  Max 8 images
                </small>
              </div>

              <p className={styles.galleryHint}>Enter the color name in each image&apos;s alt text (for example, White or White front view). These names become the color choices on the product page automatically; no separate Color option is needed.</p>

              <div
                className={
                  styles.gallery
                }
              >
                {form.images.map(
                  (
                    image,
                    index
                  ) => (
                    <div
                      className={styles.imageCard}
                      key={`${image.url}-${index}`}
                    >
                      <div className={styles.imageItem}>
                        <OptimizedImage
                          src={image.url}
                          alt={image.alt || form.name}
                        />

                        {index === 0 && (
                          <span className={styles.primaryLabel}>Primary</span>
                        )}

                        <button
                          type="button"
                          className={styles.removeImage}
                          onClick={() => removeImage(index)}
                          aria-label={`Remove image ${index + 1}`}
                        >
                          <X size={13}/>
                        </button>

                        <div className={styles.imageControls}>
                          <button
                            type="button"
                            disabled={index === 0}
                            onClick={() => moveImage(index, 'left')}
                            aria-label={`Move image ${index + 1} left`}
                          >←</button>

                          <button
                            type="button"
                            disabled={index === form.images.length - 1}
                            onClick={() => moveImage(index, 'right')}
                            aria-label={`Move image ${index + 1} right`}
                          >→</button>
                        </div>
                      </div>

                      <label className={styles.imageAlt}>
                        Image alt / color
                        <input
                          value={image.alt || ''}
                          onChange={(event) => updateImageAlt(index, event.target.value)}
                          placeholder="e.g. White"
                        />
                      </label>
                    </div>
                  )
                )}

                {Array.from({
                  length:
                    Math.max(
                      0,
                      8 -
                        form
                          .images
                          .length
                    ),
                }).map(
                  (
                    _,
                    index
                  ) => (
                    <label
                      key={`empty-${index}`}
                      className={
                        styles.emptyImage
                      }
                    >
                      <ImageIcon
                        size={18}
                      />

                      <input
                        type="file"
                        accept="image/jpeg,image/png,image/webp"
                        hidden
                        onChange={
                          handleFiles
                        }
                      />
                    </label>
                  )
                )}
              </div>
            </section>

            {/* =================================================
                ORGANIZATION
            ================================================= */}

            <section
              className={
                styles.card
              }
            >
              <SectionTitle>
                Organization
              </SectionTitle>

              <Field
                label="Category"
                required
              >
                <select
                  value={
                    form.categoryId
                  }
                  onChange={(
                    event
                  ) =>
                    handleCategoryChange(
                      event.target.value
                    )
                  }
                >
                  <option value="">
                    Select Category
                  </option>

                  {categories.map(
                    (
                      category
                    ) => (
                      <option
                        key={
                          category.id
                        }
                        value={
                          category.id
                        }
                      >
                        {
                          category.name
                        }
                      </option>
                    )
                  )}
                </select>
              </Field>

              <Field label="Brand">
                <select
                  value={
                    form.brandId
                  }
                  onChange={(
                    event
                  ) => {
                    const brandId = event.target.value;
                    const selectedBrand = brands.find(
                      (brand) => brand.id === brandId
                    );

                    setForm((current) => ({
                      ...current,
                      brandId,
                      brand: selectedBrand?.name || '',
                    }));
                  }
                  }
                >
                  <option value="">
                    Select Brand
                  </option>

                  {brands.map(
                    (brand) => (
                      <option
                        key={
                          brand.id
                        }
                        value={
                          brand.id
                        }
                      >
                        {
                          brand.name
                        }
                      </option>
                    )
                  )}
                </select>
              </Field>

              <Field label="Product Type">
                <div className={styles.typeOptions}>
                  <label><input type="radio" name="productType" checked={form.productType === 'SINGLE'} onChange={() => update('productType', 'SINGLE')} /> Single Product</label>
                  <label><input type="radio" name="productType" checked={form.productType === 'COMBO'} onChange={() => update('productType', 'COMBO')} /> Combo / Bundle Product</label>
                </div>
              </Field>

              {form.productType === 'COMBO' && (
                <div className={styles.comboSection}>
                  <div className={styles.fieldLabel}>Combo / Bundle Products</div>
                  <div className={styles.comboSearch}>
                    <Search size={16} />
                    <input value={comboSearch} onChange={event => setComboSearch(event.target.value)} placeholder="Search products..." />
                  </div>
                  {comboResults.length > 0 && <div className={styles.comboResults}>{comboResults.map(item => <button type="button" key={item.id} onClick={() => addComboItem(item)}><span>{item.images?.[0]?.url && <OptimizedImage src={item.images[0].url} alt="" />}</span><span>{item.name}<small>{item.sku}</small></span><Plus size={15} /></button>)}</div>}
                  <div className={styles.comboItems}>{form.comboItems.map(item => <div className={styles.comboItem} key={item.productId}><span>{item.product?.images?.[0]?.url && <OptimizedImage src={item.product.images[0].url} alt="" />}</span><strong>{item.product?.name || item.productId}</strong><input type="number" min="1" value={item.quantity} onChange={event => update('comboItems', form.comboItems.map(current => current.productId === item.productId ? { ...current, quantity: Math.max(1, Number(event.target.value) || 1) } : current))} /><button type="button" onClick={() => removeComboItem(item.productId)} aria-label="Remove combo product"><X size={15} /></button></div>)}</div>
                </div>
              )}
            </section>

            {/* =================================================
                PRODUCT STATUS
            ================================================= */}

            <section
              className={
                styles.card
              }
            >
              <SectionTitle>
                Product Status
              </SectionTitle>

              <div
                className={
                  styles.statusGroup
                }
              >
                <span>
                  Status
                </span>

                <div
                  className={
                    styles.statusButtons
                  }
                >
                  <button
                    type="button"
                    className={
                      form.active
                        ? styles.statusActive
                        : ''
                    }
                    onClick={() =>
                      update(
                        'active',
                        true
                      )
                    }
                  >
                    Active
                  </button>

                  <button
                    type="button"
                    className={
                      !form.active
                        ? styles.statusInactive
                        : ''
                    }
                    onClick={() =>
                      update(
                        'active',
                        false
                      )
                    }
                  >
                    Inactive
                  </button>
                </div>
              </div>

              <div
                className={
                  styles.featuredRow
                }
              >
                <div>
                  <strong>
                    Featured Product
                  </strong>

                  <span>
                    Show this product in
                    featured sections.
                  </span>
                </div>

                <button
                  type="button"
                  className={
                    form.featured
                      ? styles.switchOn
                      : styles.switch
                  }
                  onClick={() =>
                    update(
                      'featured',
                      !form.featured
                    )
                  }
                >
                  <span />
                </button>
              </div>
            </section>
          </div>
        </div>
      </form>
    </div>
  );
}

/* =========================================================
   PRICE INPUT
========================================================= */

function PriceInput({
  value,
  onChange,
}) {
  return (
    <div
      className={
        styles.priceInput
      }
    >
      <span>৳</span>

      <input
        type="number"
        min="0"
        step="0.01"
        value={value}
        onChange={(
          event
        ) =>
          onChange(
            event.target.value
          )
        }
        placeholder="0.00"
      />
    </div>
  );
}

/* =========================================================
   RICH TEXT EDITOR
========================================================= */

function RichTextEditor({
  value,
  onChange,
}) {
  const editor =
    useEditor({
      immediatelyRender:
        false,

      extensions: [
        StarterKit.configure({
          heading: {
            levels: [
              1,
              2,
              3,
            ],
          },
        }),

        Underline,

        TextStyle,

        Color,

        TextAlign.configure({
          types: [
            'heading',
            'paragraph',
          ],
        }),

        LinkExtension.configure({
          openOnClick:
            false,

          autolink: true,

          linkOnPaste:
            true,

          HTMLAttributes: {
            target:
              '_blank',

            rel:
              'noopener noreferrer',
          },
        }),

        ImageExtension.configure({
          inline: false,

          allowBase64:
            false,
        }),
      ],

      content:
        value || '',

      editorProps: {
        attributes: {
          class:
            styles.richEditorContent,

          spellcheck:
            'true',
        },
      },

      onUpdate: ({
        editor,
      }) => {
        onChange(
          editor.getHTML()
        );
      },
    });

  if (!editor) {
    return (
      <div
        className={
          styles.richEditorLoading
        }
      >
        Loading editor...
      </div>
    );
  }

  /* =======================================================
     LINK
  ======================================================= */

  function setLink() {
    const currentUrl =
      editor.getAttributes(
        'link'
      ).href || '';

    const url =
      window.prompt(
        'Enter URL',
        currentUrl
      );

    if (url === null) {
      return;
    }

    if (!url.trim()) {
      editor
        .chain()
        .focus()
        .unsetLink()
        .run();

      return;
    }

    editor
      .chain()
      .focus()
      .extendMarkRange(
        'link'
      )
      .setLink({
        href:
          url.trim(),
      })
      .run();
  }

  /* =======================================================
     IMAGE BY URL
  ======================================================= */

  function addImage() {
    const url =
      window.prompt(
        'Enter image URL'
      );

    if (!url?.trim()) {
      return;
    }

    editor
      .chain()
      .focus()
      .setImage({
        src:
          url.trim(),
      })
      .run();
  }

  /* =======================================================
     COLOR
  ======================================================= */

  function handleColor(
    event
  ) {
    editor
      .chain()
      .focus()
      .setColor(
        event.target.value
      )
      .run();
  }

  function clearColor() {
    editor
      .chain()
      .focus()
      .unsetColor()
      .run();
  }

  return (
    <div
      className={
        styles.richEditor
      }
    >
      {/* =================================================
          TOOLBAR
      ================================================= */}

      <div
        className={
          styles.editorToolbar
        }
      >
        <select
          className={
            styles.toolbarSelect
          }
          value={
            editor.isActive(
              'heading',
              {
                level: 1,
              }
            )
              ? 'h1'
              : editor.isActive(
                  'heading',
                  {
                    level: 2,
                  }
                )
              ? 'h2'
              : editor.isActive(
                  'heading',
                  {
                    level: 3,
                  }
                )
              ? 'h3'
              : 'paragraph'
          }
          onChange={(
            event
          ) => {
            const value =
              event.target
                .value;

            if (
              value ===
              'paragraph'
            ) {
              editor
                .chain()
                .focus()
                .setParagraph()
                .run();
            }

            if (
              value ===
              'h1'
            ) {
              editor
                .chain()
                .focus()
                .setHeading({
                  level: 1,
                })
                .run();
            }

            if (
              value ===
              'h2'
            ) {
              editor
                .chain()
                .focus()
                .setHeading({
                  level: 2,
                })
                .run();
            }

            if (
              value ===
              'h3'
            ) {
              editor
                .chain()
                .focus()
                .setHeading({
                  level: 3,
                })
                .run();
            }
          }}
        >
          <option value="paragraph">
            Paragraph
          </option>

          <option value="h1">
            Heading 1
          </option>

          <option value="h2">
            Heading 2
          </option>

          <option value="h3">
            Heading 3
          </option>
        </select>

        <ToolbarButton
          title="Bold"
          active={editor.isActive(
            'bold'
          )}
          onClick={() =>
            editor
              .chain()
              .focus()
              .toggleBold()
              .run()
          }
        >
          <Bold
            size={15}
          />
        </ToolbarButton>

        <ToolbarButton
          title="Italic"
          active={editor.isActive(
            'italic'
          )}
          onClick={() =>
            editor
              .chain()
              .focus()
              .toggleItalic()
              .run()
          }
        >
          <Italic
            size={15}
          />
        </ToolbarButton>

        <ToolbarButton
          title="Underline"
          active={editor.isActive(
            'underline'
          )}
          onClick={() =>
            editor
              .chain()
              .focus()
              .toggleUnderline()
              .run()
          }
        >
          <UnderlineIcon
            size={15}
          />
        </ToolbarButton>

        <ToolbarDivider />

        <label
          className={
            styles.colorPicker
          }
          title="Text Color"
        >
          <span>A</span>

          <input
            type="color"
            value={
              editor.getAttributes(
                'textStyle'
              ).color ||
              '#222222'
            }
            onChange={
              handleColor
            }
          />
        </label>

        <button
          type="button"
          title="Remove Text Color"
          className={
            styles.colorReset
          }
          onClick={
            clearColor
          }
        >
          A
        </button>

        <ToolbarDivider />

        <ToolbarButton
          title="Bullet List"
          active={editor.isActive(
            'bulletList'
          )}
          onClick={() =>
            editor
              .chain()
              .focus()
              .toggleBulletList()
              .run()
          }
        >
          <List
            size={16}
          />
        </ToolbarButton>

        <ToolbarButton
          title="Numbered List"
          active={editor.isActive(
            'orderedList'
          )}
          onClick={() =>
            editor
              .chain()
              .focus()
              .toggleOrderedList()
              .run()
          }
        >
          <ListOrdered
            size={16}
          />
        </ToolbarButton>

        <ToolbarDivider />

        <ToolbarButton
          title="Align Left"
          active={editor.isActive({
            textAlign:
              'left',
          })}
          onClick={() =>
            editor
              .chain()
              .focus()
              .setTextAlign(
                'left'
              )
              .run()
          }
        >
          <AlignLeft
            size={15}
          />
        </ToolbarButton>

        <ToolbarButton
          title="Align Center"
          active={editor.isActive({
            textAlign:
              'center',
          })}
          onClick={() =>
            editor
              .chain()
              .focus()
              .setTextAlign(
                'center'
              )
              .run()
          }
        >
          <AlignCenter
            size={15}
          />
        </ToolbarButton>

        <ToolbarButton
          title="Align Right"
          active={editor.isActive({
            textAlign:
              'right',
          })}
          onClick={() =>
            editor
              .chain()
              .focus()
              .setTextAlign(
                'right'
              )
              .run()
          }
        >
          <AlignRight
            size={15}
          />
        </ToolbarButton>

        <ToolbarDivider />

        <ToolbarButton
          title="Blockquote"
          active={editor.isActive(
            'blockquote'
          )}
          onClick={() =>
            editor
              .chain()
              .focus()
              .toggleBlockquote()
              .run()
          }
        >
          <Quote
            size={15}
          />
        </ToolbarButton>

        <ToolbarButton
          title="Code Block"
          active={editor.isActive(
            'codeBlock'
          )}
          onClick={() =>
            editor
              .chain()
              .focus()
              .toggleCodeBlock()
              .run()
          }
        >
          <Code2
            size={15}
          />
        </ToolbarButton>

        <ToolbarButton
          title="Add Link"
          active={editor.isActive(
            'link'
          )}
          onClick={
            setLink
          }
        >
          <LinkIcon
            size={15}
          />
        </ToolbarButton>

        <ToolbarButton
          title="Add Image by URL"
          onClick={
            addImage
          }
        >
          <ImagePlus
            size={15}
          />
        </ToolbarButton>

        <ToolbarDivider />

        <ToolbarButton
          title="Undo"
          onClick={() =>
            editor
              .chain()
              .focus()
              .undo()
              .run()
          }
        >
          <Undo2
            size={15}
          />
        </ToolbarButton>

        <ToolbarButton
          title="Redo"
          onClick={() =>
            editor
              .chain()
              .focus()
              .redo()
              .run()
          }
        >
          <Redo2
            size={15}
          />
        </ToolbarButton>
      </div>

      <EditorContent
        editor={editor}
      />
    </div>
  );
}

/* =========================================================
   TOOLBAR BUTTON
========================================================= */

function ToolbarButton({
  children,
  title,
  active = false,
  onClick,
}) {
  return (
    <button
      type="button"
      title={title}
      className={`${
        styles.toolbarButton
      } ${
        active
          ? styles.toolbarActive
          : ''
      }`}
      onClick={
        onClick
      }
    >
      {children}
    </button>
  );
}

/* =========================================================
   TOOLBAR DIVIDER
========================================================= */

function ToolbarDivider() {
  return (
    <span
      className={
        styles.toolbarDivider
      }
    />
  );
}

/* =========================================================
   SECTION TITLE
========================================================= */

function SectionTitle({
  children,
  icon = null,
}) {
  return (
    <div
      className={
        styles.sectionTitle
      }
    >
      <span />

      <h2>
        {children}
      </h2>

      {icon && (
        <div
          className={
            styles.titleIcon
          }
        >
          {icon}
        </div>
      )}
    </div>
  );
}

/* =========================================================
   FIELD
========================================================= */

function Field({
  label,
  required = false,
  help = '',
  children,
  className = '',
}) {
  return (
    <label
      className={`${styles.field} ${className}`}
    >
      <span>
        {label}

        {required && (
          <b>*</b>
        )}

        {help && (
          <small>
            {help}
          </small>
        )}
      </span>

      {children}
    </label>
  );
}
