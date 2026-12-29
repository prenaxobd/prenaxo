# Prenaxo

A full-stack Next.js App Router storefront for a modern Bangladeshi marketplace. The UI is ready for local development and the data layer uses Prisma with MySQL.

## Setup

1. Copy `.env.local.example` to `.env.local` and set `DATABASE_URL`, `NEXTAUTH_SECRET`, and `NEXTAUTH_URL`.
2. Create the MySQL database: `CREATE DATABASE prenaxo_db;`
3. Generate the client and apply the schema: `npx prisma generate` then `npx prisma migrate dev --name init`.
4. Seed sample data: `npx prisma db seed`.
5. Start development: `npm run dev`.

The production `build` script generates Prisma Client and builds Next.js; it does not apply database migrations. Apply production migrations only as a separate, explicitly approved deployment operation with `npm run prisma:migrate:deploy`.

## Product weight variants

Apply the additive weight-variant migration with `npx prisma migrate deploy` before deploying the updated app (or use `npx prisma migrate dev` in a disposable development database). In Admin → Categories, enable **Enable Weight Variants** for categories that sell by pack size. Products in those categories can then have any number of weight/unit options, each with its own regular price, optional sale price, and stock. The storefront updates the displayed price when a weight is selected, and the selected variant's price and inventory are used through cart and checkout.

## Payments

Payment methods are typed as cash on delivery, bank transfer, manual mobile wallet, or hosted gateway. bKash, Nagad, and Rocket manual transfers stay pending review until staff records a decision and note. Gateway payments remain pending until an SSLCommerz server-side validation succeeds; browser redirects alone never mark orders paid.

Before applying the payment schema migration, take a database backup. Then apply the additive migration with `npx prisma migrate deploy` (or `npx prisma migrate dev` in a disposable development database). Existing payment methods and orders are retained; Rocket and SSLCommerz defaults are inserted disabled.

For SSLCommerz sandbox, set `SSLCOMMERZ_STORE_ID`, `SSLCOMMERZ_STORE_PASSWORD`, and `SSLCOMMERZ_MODE="sandbox"` in the server environment. Use `SSLCOMMERZ_MODE="live"` only with production merchant credentials and a public HTTPS `NEXTAUTH_URL`. Configure the merchant portal IPN URL as `/api/payments/sslcommerz/ipn`. Schedule a POST to `/api/payments/sslcommerz/reconcile` every 10 minutes with `Authorization: Bearer <PAYMENT_RECONCILE_SECRET>` so abandoned sessions are checked and inventory is released only after provider confirmation. Never expose credentials through `NEXT_PUBLIC_*` variables or store them in payment-method records. The gateway method cannot be enabled until the server configuration is complete.

## AI integration

Before connecting Gemini, configure `AI_ENCRYPTION_KEY` as a server-only secret containing a base64-encoded random 32-byte key (or a 64-character hexadecimal key). Keep it in the deployment secret manager, never in source control or a `NEXT_PUBLIC_*` variable. The Admin → Settings → AI Integration page will not save a provider key unless this encryption key is valid. Gemini API keys are encrypted with AES-256-GCM in the database and are never returned by the settings API. Keep the encryption key stable; changing it without first re-encrypting the stored Gemini key makes that key unreadable.

The AI settings and product SEO draft schema changes are additive. Back up the database, then deploy the generated migrations with `npx prisma migrate deploy`; do not reset the database. In AI Integration, enter the Gemini key, load the API-supported model list, save the configuration, and run **Test connection**. The usage panel reports requests and token usage observed by this application; it is not Google's billing dashboard.

AI generation requests use the server-only central service and `/api/admin/ai/generate`. Each request requires an authenticated admin with the relevant feature permission, a successfully tested provider connection, and that feature enabled in settings. Prompts are not stored by the service; returned content remains a draft for an admin workflow to review.

The Product Add/Edit SEO Editor uses `/api/admin/ai/product-seo` and the `productSeo` feature toggle. When a Search Console connection is available and the admin has SEO view permission, generation may use up to 10 real query rows for that exact product URL over the previous 28 complete days. Generated and manually edited metadata is stored separately as an unpublished `ProductSEO.aiDraft`; **Apply Reviewed Draft** is the explicit action that copies it to live product metadata. The on-page score is a completeness heuristic, not a Google ranking score. Search volume and difficulty are never fabricated, and missing Search Console data is not presented as measured data.

## Google Search Console

Configure `GOOGLE_CLIENT_ID` and `GOOGLE_CLIENT_SECRET` on the server, add `${NEXTAUTH_URL}/api/admin/seo/search-console/callback` as an authorized redirect URI in the Google OAuth client, and set `GOOGLE_SEARCH_CONSOLE_ENCRYPTION_KEY` to a separate, stable, server-only base64-encoded random 32-byte key (or a 64-character hexadecimal key). The Admin → SEO → Search Console page requests only `https://www.googleapis.com/auth/webmasters.readonly`; it does not add Search Console scopes to sign-in. Refresh tokens are encrypted with AES-256-GCM and never returned to the browser. Changing the encryption key without re-encrypting the stored token makes it unreadable.

The connection provides Google Search Analytics query data, product URL Inspection, and sitemap listing for the configured property. These panels show only responses returned by Google. Sitemap submission and deletion are intentionally unavailable. The migration is additive; back up the database and apply it through the normal deployment migration process. Do not reset the database.

Development admin credentials from the seed are `admin@example.com` / `ChangeMe123!`. Change them before any shared or production deployment.

## Routes

Storefront: `/`, `/shop`, `/product/[slug]`, `/cart`, `/checkout`, `/wishlist`, `/account`.
Admin workspace: `/admin`, `/admin/products`, `/admin/categories`, `/admin/orders`, `/admin/customers`.

SSLCommerz is integrated as a hosted gateway. Its supported mobile-wallet availability is controlled by the merchant account; manual bKash, Nagad, and Rocket transfers remain separate methods.
# prenaxo
