import { getProductVariantPrice } from './product-pricing';

export const META_PIXEL_ID =
  process.env.NEXT_PUBLIC_META_PIXEL_ID || '1485362603491782';

function roundMoney(value) {
  return Math.round((value + Number.EPSILON) * 100) / 100;
}

export function createMetaCommerceParameters(items = [], totalValue) {
  const contents = items
    .map((item) => {
      const product = item.product || item;
      const id = item.productId || product.id;
      const quantity = Number(item.quantity);
      const unitPrice = item.unitPrice === undefined
        ? Number(getProductVariantPrice(item.variant || product.variant, product))
        : Number(item.unitPrice);

      if (!id || !Number.isFinite(quantity) || quantity <= 0 || !Number.isFinite(unitPrice) || unitPrice < 0) {
        return null;
      }

      return {
        id: String(id),
        quantity,
        item_price: roundMoney(unitPrice),
      };
    })
    .filter(Boolean);

  const value = Number.isFinite(Number(totalValue))
    ? Number(totalValue)
    : contents.reduce((sum, item) => sum + item.item_price * item.quantity, 0);

  return {
    ...(contents.length
      ? {
          content_ids: [...new Set(contents.map((item) => item.id))],
          contents,
        }
      : {}),
    currency: 'BDT',
    value: roundMoney(value),
  };
}

export function initializeMetaPixel() {
  if (typeof window === 'undefined') return false;
  if (typeof window.fbq !== 'function') return false;

  if (!window.__prenaxoMetaPixelInitialized) {
    window.fbq('init', META_PIXEL_ID);
    window.__prenaxoMetaPixelInitialized = true;
  }

  return true;
}

export function trackMetaEvent(eventName, parameters = {}) {
  if (typeof window === 'undefined' || typeof window.fbq !== 'function') return false;
  if (!initializeMetaPixel()) return false;
  window.fbq('track', eventName, parameters);
  return true;
}

export function pageview() {
  return trackMetaEvent('PageView');
}

export function event(eventName, options = {}) {
  if (!eventName) return false;
  return trackMetaEvent(eventName, options);
}

export function trackMetaPurchaseOnce(orderNumber, parameters) {
  if (typeof window === 'undefined' || !orderNumber) return false;

  const key = `prenaxo:meta:purchase:${orderNumber}`;
  if (!window.__prenaxoMetaPurchases) {
    window.__prenaxoMetaPurchases = new Set();
  }

  let alreadyTracked = window.__prenaxoMetaPurchases.has(key);
  try {
    alreadyTracked = alreadyTracked || window.localStorage.getItem(key) === '1';
  } catch {
    // Keep an in-memory guard when browser storage is unavailable.
  }

  if (alreadyTracked) return false;

  window.__prenaxoMetaPurchases.add(key);
  try {
    window.localStorage.setItem(key, '1');
  } catch {
    // The in-memory guard still prevents duplicate events during this page session.
  }

  return trackMetaEvent('Purchase', parameters);
}
