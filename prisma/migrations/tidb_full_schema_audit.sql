-- READ-ONLY full schema audit generated from prisma/schema.prisma.
-- Covers 49 models, 464 scalar fields, 17 enums, 125 index declarations,
-- and all 104 relation fields. This file performs no DDL or data writes.
-- Prisma cuid()/uuid() defaults are client-side and have no DB default.
-- relationMode is prisma; physical FK rows are reported for review.

USE `prenaxo_restore2`;

SELECT DATABASE() AS selected_database,
       IF(DATABASE() = 'prenaxo_restore2', 'PASS', 'WRONG DATABASE') AS target_status,
       'prisma' AS prisma_relation_mode;

-- Expected table inventory and scalar-column counts; unexpected tables are listed too.
WITH expected_models AS (
  SELECT 'user' AS table_name, 'User' AS prisma_model, 12 AS expected_scalar_columns
  UNION ALL SELECT 'adminauthsession' AS table_name, 'AdminAuthSession' AS prisma_model, 10 AS expected_scalar_columns
  UNION ALL SELECT 'adminpasswordresettoken' AS table_name, 'AdminPasswordResetToken' AS prisma_model, 6 AS expected_scalar_columns
  UNION ALL SELECT 'admininvitetoken' AS table_name, 'AdminInviteToken' AS prisma_model, 7 AS expected_scalar_columns
  UNION ALL SELECT 'adminloginthrottle' AS table_name, 'AdminLoginThrottle' AS prisma_model, 6 AS expected_scalar_columns
  UNION ALL SELECT 'securityevent' AS table_name, 'SecurityEvent' AS prisma_model, 7 AS expected_scalar_columns
  UNION ALL SELECT 'adminpermission' AS table_name, 'AdminPermission' AS prisma_model, 6 AS expected_scalar_columns
  UNION ALL SELECT 'adminrole' AS table_name, 'AdminRole' AS prisma_model, 8 AS expected_scalar_columns
  UNION ALL SELECT 'adminrolepermission' AS table_name, 'AdminRolePermission' AS prisma_model, 3 AS expected_scalar_columns
  UNION ALL SELECT 'adminuserrole' AS table_name, 'AdminUserRole' AS prisma_model, 5 AS expected_scalar_columns
  UNION ALL SELECT 'category' AS table_name, 'Category' AS prisma_model, 9 AS expected_scalar_columns
  UNION ALL SELECT 'brand' AS table_name, 'Brand' AS prisma_model, 11 AS expected_scalar_columns
  UNION ALL SELECT 'product' AS table_name, 'Product' AS prisma_model, 19 AS expected_scalar_columns
  UNION ALL SELECT 'productcomboitem' AS table_name, 'ProductComboItem' AS prisma_model, 4 AS expected_scalar_columns
  UNION ALL SELECT 'productimage' AS table_name, 'ProductImage' AS prisma_model, 5 AS expected_scalar_columns
  UNION ALL SELECT 'productvariant' AS table_name, 'ProductVariant' AS prisma_model, 10 AS expected_scalar_columns
  UNION ALL SELECT 'attribute' AS table_name, 'Attribute' AS prisma_model, 8 AS expected_scalar_columns
  UNION ALL SELECT 'attributevalue' AS table_name, 'AttributeValue' AS prisma_model, 7 AS expected_scalar_columns
  UNION ALL SELECT 'categoryattribute' AS table_name, 'CategoryAttribute' AS prisma_model, 2 AS expected_scalar_columns
  UNION ALL SELECT 'productattributevalue' AS table_name, 'ProductAttributeValue' AS prisma_model, 2 AS expected_scalar_columns
  UNION ALL SELECT 'productvariantattributevalue' AS table_name, 'ProductVariantAttributeValue' AS prisma_model, 2 AS expected_scalar_columns
  UNION ALL SELECT 'cart' AS table_name, 'Cart' AS prisma_model, 3 AS expected_scalar_columns
  UNION ALL SELECT 'cartitem' AS table_name, 'CartItem' AS prisma_model, 7 AS expected_scalar_columns
  UNION ALL SELECT 'wishlist' AS table_name, 'Wishlist' AS prisma_model, 2 AS expected_scalar_columns
  UNION ALL SELECT 'wishlistitem' AS table_name, 'WishlistItem' AS prisma_model, 3 AS expected_scalar_columns
  UNION ALL SELECT 'order' AS table_name, 'Order' AS prisma_model, 21 AS expected_scalar_columns
  UNION ALL SELECT 'orderitem' AS table_name, 'OrderItem' AS prisma_model, 9 AS expected_scalar_columns
  UNION ALL SELECT 'coupon' AS table_name, 'Coupon' AS prisma_model, 9 AS expected_scalar_columns
  UNION ALL SELECT 'review' AS table_name, 'Review' AS prisma_model, 8 AS expected_scalar_columns
  UNION ALL SELECT 'banner' AS table_name, 'Banner' AS prisma_model, 12 AS expected_scalar_columns
  UNION ALL SELECT 'homerightbanner' AS table_name, 'HomeRightBanner' AS prisma_model, 6 AS expected_scalar_columns
  UNION ALL SELECT 'homepagesection' AS table_name, 'HomepageSection' AS prisma_model, 11 AS expected_scalar_columns
  UNION ALL SELECT 'homepagesectionproduct' AS table_name, 'HomepageSectionProduct' AS prisma_model, 4 AS expected_scalar_columns
  UNION ALL SELECT 'sitesettings' AS table_name, 'SiteSettings' AS prisma_model, 21 AS expected_scalar_columns
  UNION ALL SELECT 'aiintegrationsettings' AS table_name, 'AIIntegrationSettings' AS prisma_model, 15 AS expected_scalar_columns
  UNION ALL SELECT 'searchconsoleintegration' AS table_name, 'SearchConsoleIntegration' AS prisma_model, 9 AS expected_scalar_columns
  UNION ALL SELECT 'deliveryzone' AS table_name, 'DeliveryZone' AS prisma_model, 10 AS expected_scalar_columns
  UNION ALL SELECT 'adminactivity' AS table_name, 'AdminActivity' AS prisma_model, 7 AS expected_scalar_columns
  UNION ALL SELECT 'productseo' AS table_name, 'ProductSEO' AS prisma_model, 22 AS expected_scalar_columns
  UNION ALL SELECT 'categoryseo' AS table_name, 'CategorySEO' AS prisma_model, 17 AS expected_scalar_columns
  UNION ALL SELECT 'brandseo' AS table_name, 'BrandSEO' AS prisma_model, 17 AS expected_scalar_columns
  UNION ALL SELECT 'page' AS table_name, 'Page' AS prisma_model, 10 AS expected_scalar_columns
  UNION ALL SELECT 'pageseo' AS table_name, 'PageSEO' AS prisma_model, 20 AS expected_scalar_columns
  UNION ALL SELECT 'redirect' AS table_name, 'Redirect' AS prisma_model, 8 AS expected_scalar_columns
  UNION ALL SELECT 'analyticsevent' AS table_name, 'AnalyticsEvent' AS prisma_model, 13 AS expected_scalar_columns
  UNION ALL SELECT 'inventorymovement' AS table_name, 'InventoryMovement' AS prisma_model, 9 AS expected_scalar_columns
  UNION ALL SELECT 'paymentmethod' AS table_name, 'PaymentMethod' AS prisma_model, 19 AS expected_scalar_columns
  UNION ALL SELECT 'paymentattempt' AS table_name, 'PaymentAttempt' AS prisma_model, 15 AS expected_scalar_columns
  UNION ALL SELECT 'paymentevent' AS table_name, 'PaymentEvent' AS prisma_model, 8 AS expected_scalar_columns
), actual_models AS (
  SELECT LOWER(table_name) AS table_name, table_name AS actual_table_name
  FROM information_schema.tables
  WHERE table_schema = DATABASE() AND table_type = 'BASE TABLE'
)
SELECT CASE WHEN a.actual_table_name IS NULL THEN 'FAIL: missing model table'
            WHEN COALESCE(c.column_count, 0) <> e.expected_scalar_columns THEN 'FAIL: scalar column count mismatch'
            ELSE 'PASS' END AS audit_status,
       e.prisma_model, e.table_name, e.expected_scalar_columns,
       COALESCE(c.column_count, 0) AS actual_scalar_columns
FROM expected_models e
LEFT JOIN actual_models a ON a.table_name = e.table_name
LEFT JOIN (SELECT LOWER(table_name) AS table_name, COUNT(*) AS column_count
           FROM information_schema.columns WHERE table_schema = DATABASE()
           GROUP BY LOWER(table_name)) c ON c.table_name = e.table_name
UNION ALL
SELECT 'EXTRA TABLE', NULL, a.table_name, NULL, NULL
FROM actual_models a LEFT JOIN expected_models e ON e.table_name = a.table_name
WHERE e.table_name IS NULL
ORDER BY table_name;

-- Per-column type, native type/enum, nullability and database-default comparison.
WITH expected_columns AS (
  SELECT 'user' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'user' AS table_name, 'name' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'user' AS table_name, 'email' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'user' AS table_name, 'phone' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'user' AS table_name, 'passwordHash' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'user' AS table_name, 'role' AS column_name, 'enum(''user'',''admin'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, 'USER' AS expected_default
  UNION ALL SELECT 'user' AS table_name, 'adminAuthRole' AS column_name, 'varchar(32)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'user' AS table_name, 'image' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'user' AS table_name, 'address' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'user' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'user' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'user' AS table_name, 'adminActive' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'adminauthsession' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminauthsession' AS table_name, 'userId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminauthsession' AS table_name, 'tokenHash' AS column_name, 'varchar(64)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminauthsession' AS table_name, 'expiresAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminauthsession' AS table_name, 'rememberMe' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'adminauthsession' AS table_name, 'ipAddress' AS column_name, 'varchar(64)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminauthsession' AS table_name, 'userAgent' AS column_name, 'varchar(512)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminauthsession' AS table_name, 'lastUsedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'adminauthsession' AS table_name, 'revokedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminauthsession' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'adminpasswordresettoken' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminpasswordresettoken' AS table_name, 'userId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminpasswordresettoken' AS table_name, 'tokenHash' AS column_name, 'varchar(64)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminpasswordresettoken' AS table_name, 'expiresAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminpasswordresettoken' AS table_name, 'usedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminpasswordresettoken' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'admininvitetoken' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'admininvitetoken' AS table_name, 'userId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'admininvitetoken' AS table_name, 'tokenHash' AS column_name, 'varchar(64)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'admininvitetoken' AS table_name, 'expiresAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'admininvitetoken' AS table_name, 'usedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'admininvitetoken' AS table_name, 'revokedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'admininvitetoken' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'adminloginthrottle' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminloginthrottle' AS table_name, 'key' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminloginthrottle' AS table_name, 'failures' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'adminloginthrottle' AS table_name, 'lockedUntil' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminloginthrottle' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminloginthrottle' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'securityevent' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'securityevent' AS table_name, 'userId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'securityevent' AS table_name, 'eventType' AS column_name, 'varchar(64)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'securityevent' AS table_name, 'ipAddress' AS column_name, 'varchar(64)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'securityevent' AS table_name, 'userAgent' AS column_name, 'varchar(512)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'securityevent' AS table_name, 'metadata' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'securityevent' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'adminpermission' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminpermission' AS table_name, 'key' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminpermission' AS table_name, 'label' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminpermission' AS table_name, 'module' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminpermission' AS table_name, 'description' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminpermission' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'adminrole' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminrole' AS table_name, 'name' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminrole' AS table_name, 'key' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminrole' AS table_name, 'description' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminrole' AS table_name, 'isSystem' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'adminrole' AS table_name, 'isActive' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '1' AS expected_default
  UNION ALL SELECT 'adminrole' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'adminrole' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminrolepermission' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminrolepermission' AS table_name, 'adminRoleId' AS column_name, 'varchar(64)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminrolepermission' AS table_name, 'permissionId' AS column_name, 'varchar(64)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminuserrole' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminuserrole' AS table_name, 'userId' AS column_name, 'varchar(64)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminuserrole' AS table_name, 'adminRoleId' AS column_name, 'varchar(64)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminuserrole' AS table_name, 'isActive' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '1' AS expected_default
  UNION ALL SELECT 'adminuserrole' AS table_name, 'assignedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'category' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'category' AS table_name, 'name' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'category' AS table_name, 'slug' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'category' AS table_name, 'description' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'category' AS table_name, 'image' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'category' AS table_name, 'active' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '1' AS expected_default
  UNION ALL SELECT 'category' AS table_name, 'enableWeightVariants' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'category' AS table_name, 'parentId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'category' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'brand' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brand' AS table_name, 'name' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brand' AS table_name, 'slug' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brand' AS table_name, 'description' AS column_name, 'longtext' AS expected_column_type, 'longtext' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brand' AS table_name, 'logo' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brand' AS table_name, 'image' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brand' AS table_name, 'website' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brand' AS table_name, 'active' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '1' AS expected_default
  UNION ALL SELECT 'brand' AS table_name, 'featured' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'brand' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'brand' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'name' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'slug' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'sku' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'shortDescription' AS column_name, 'longtext' AS expected_column_type, 'longtext' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'description' AS column_name, 'text' AS expected_column_type, 'text' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'regularPrice' AS column_name, 'decimal(10,2)' AS expected_column_type, 'decimal' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'salePrice' AS column_name, 'decimal(10,2)' AS expected_column_type, 'decimal' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'costPrice' AS column_name, 'decimal(10,2)' AS expected_column_type, 'decimal' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'stock' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'lowStock' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '5' AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'brand' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'brandId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'productType' AS column_name, 'enum(''single'',''combo'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, 'SINGLE' AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'featured' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'active' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '1' AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'categoryId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'product' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productcomboitem' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productcomboitem' AS table_name, 'comboProductId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productcomboitem' AS table_name, 'includedProductId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productcomboitem' AS table_name, 'quantity' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '1' AS expected_default
  UNION ALL SELECT 'productimage' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productimage' AS table_name, 'url' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productimage' AS table_name, 'alt' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productimage' AS table_name, 'sortOrder' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'productimage' AS table_name, 'productId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productvariant' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productvariant' AS table_name, 'name' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productvariant' AS table_name, 'size' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productvariant' AS table_name, 'color' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productvariant' AS table_name, 'price' AS column_name, 'decimal(10,2)' AS expected_column_type, 'decimal' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productvariant' AS table_name, 'regularPrice' AS column_name, 'decimal(10,2)' AS expected_column_type, 'decimal' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productvariant' AS table_name, 'salePrice' AS column_name, 'decimal(10,2)' AS expected_column_type, 'decimal' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productvariant' AS table_name, 'stock' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'productvariant' AS table_name, 'sku' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productvariant' AS table_name, 'productId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'attribute' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'attribute' AS table_name, 'name' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'attribute' AS table_name, 'slug' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'attribute' AS table_name, 'kind' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, 'TEXT' AS expected_default
  UNION ALL SELECT 'attribute' AS table_name, 'active' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '1' AS expected_default
  UNION ALL SELECT 'attribute' AS table_name, 'sortOrder' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'attribute' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'attribute' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'attributevalue' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'attributevalue' AS table_name, 'attributeId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'attributevalue' AS table_name, 'name' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'attributevalue' AS table_name, 'slug' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'attributevalue' AS table_name, 'hexValue' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'attributevalue' AS table_name, 'active' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '1' AS expected_default
  UNION ALL SELECT 'attributevalue' AS table_name, 'sortOrder' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'categoryattribute' AS table_name, 'categoryId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'categoryattribute' AS table_name, 'attributeId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productattributevalue' AS table_name, 'productId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productattributevalue' AS table_name, 'attributeValueId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productvariantattributevalue' AS table_name, 'variantId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productvariantattributevalue' AS table_name, 'attributeValueId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'cart' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'cart' AS table_name, 'userId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'cart' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'cartitem' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'cartitem' AS table_name, 'quantity' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '1' AS expected_default
  UNION ALL SELECT 'cartitem' AS table_name, 'attributeValueIds' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'cartitem' AS table_name, 'attributeSelectionKey' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, '' AS expected_default
  UNION ALL SELECT 'cartitem' AS table_name, 'cartId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'cartitem' AS table_name, 'productId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'cartitem' AS table_name, 'variantId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'wishlist' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'wishlist' AS table_name, 'userId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'wishlistitem' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'wishlistitem' AS table_name, 'wishlistId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'wishlistitem' AS table_name, 'productId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'orderNumber' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'userId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'freeDelivery' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'deliveryDivision' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'deliveryDistrict' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'customerName' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'customerEmail' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'customerPhone' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'shippingAddress' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'billingAddress' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'subtotal' AS column_name, 'decimal(10,2)' AS expected_column_type, 'decimal' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'discount' AS column_name, 'decimal(10,2)' AS expected_column_type, 'decimal' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'shippingCharge' AS column_name, 'decimal(10,2)' AS expected_column_type, 'decimal' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'total' AS column_name, 'decimal(10,2)' AS expected_column_type, 'decimal' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'paymentMethod' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'paymentTransactionId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'orderNote' AS column_name, 'text' AS expected_column_type, 'text' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'paymentStatus' AS column_name, 'enum(''pending'',''pending_verification'',''paid'',''failed'',''refunded'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, 'PENDING' AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'status' AS column_name, 'enum(''pending'',''processing'',''shipped'',''delivered'',''cancelled'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, 'PENDING' AS expected_default
  UNION ALL SELECT 'order' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'orderitem' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'orderitem' AS table_name, 'quantity' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'orderitem' AS table_name, 'unitPrice' AS column_name, 'decimal(10,2)' AS expected_column_type, 'decimal' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'orderitem' AS table_name, 'productName' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'orderitem' AS table_name, 'orderId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'orderitem' AS table_name, 'productId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'orderitem' AS table_name, 'variantId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'orderitem' AS table_name, 'variantLabel' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'orderitem' AS table_name, 'attributeValueIds' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'coupon' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'coupon' AS table_name, 'code' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'coupon' AS table_name, 'type' AS column_name, 'enum(''percentage'',''fixed'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'coupon' AS table_name, 'value' AS column_name, 'decimal(10,2)' AS expected_column_type, 'decimal' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'coupon' AS table_name, 'minimumOrder' AS column_name, 'decimal(10,2)' AS expected_column_type, 'decimal' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'coupon' AS table_name, 'expiresAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'coupon' AS table_name, 'active' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '1' AS expected_default
  UNION ALL SELECT 'coupon' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'coupon' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'review' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'review' AS table_name, 'rating' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'review' AS table_name, 'comment' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'review' AS table_name, 'approved' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'review' AS table_name, 'verifiedPurchase' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'review' AS table_name, 'userId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'review' AS table_name, 'productId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'review' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'banner' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'banner' AS table_name, 'title' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'banner' AS table_name, 'subtitle' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'banner' AS table_name, 'image' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'banner' AS table_name, 'desktopImage' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'banner' AS table_name, 'mobileImage' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'banner' AS table_name, 'link' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'banner' AS table_name, 'buttonText' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'banner' AS table_name, 'startAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'banner' AS table_name, 'endAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'banner' AS table_name, 'active' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '1' AS expected_default
  UNION ALL SELECT 'banner' AS table_name, 'sortOrder' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'homerightbanner' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'homerightbanner' AS table_name, 'image' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'homerightbanner' AS table_name, 'link' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'homerightbanner' AS table_name, 'isActive' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '1' AS expected_default
  UNION ALL SELECT 'homerightbanner' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'homerightbanner' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'homepagesection' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'homepagesection' AS table_name, 'type' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'homepagesection' AS table_name, 'title' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'homepagesection' AS table_name, 'subtitle' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'homepagesection' AS table_name, 'eyebrow' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'homepagesection' AS table_name, 'href' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'homepagesection' AS table_name, 'categoryId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'homepagesection' AS table_name, 'productLimit' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '8' AS expected_default
  UNION ALL SELECT 'homepagesection' AS table_name, 'useManualProducts' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'homepagesection' AS table_name, 'active' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '1' AS expected_default
  UNION ALL SELECT 'homepagesection' AS table_name, 'sortOrder' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'homepagesectionproduct' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'homepagesectionproduct' AS table_name, 'sectionId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'homepagesectionproduct' AS table_name, 'productId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'homepagesectionproduct' AS table_name, 'sortOrder' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'siteName' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, 'Prenaxo' AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'logo' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'contactEmail' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'contactPhone' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'currency' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, 'BDT' AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'shippingCharge' AS column_name, 'decimal(10,2)' AS expected_column_type, 'decimal' AS expected_data_type, 'NO' AS expected_nullable, '60' AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'freeDeliveryThreshold' AS column_name, 'decimal(10,2)' AS expected_column_type, 'decimal' AS expected_data_type, 'NO' AS expected_nullable, '2000' AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'metaTitle' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'metaDescription' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'keywords' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'canonicalUrl' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'ogTitle' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'ogDescription' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'ogImage' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'googleAnalyticsId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'googleSearchConsoleVerification' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'facebookPixelId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'tikTokPixelId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'sitesettings' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'aiintegrationsettings' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, 'default-ai-integration' AS expected_default
  UNION ALL SELECT 'aiintegrationsettings' AS table_name, 'provider' AS column_name, 'varchar(32)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, 'GEMINI' AS expected_default
  UNION ALL SELECT 'aiintegrationsettings' AS table_name, 'modelId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, '' AS expected_default
  UNION ALL SELECT 'aiintegrationsettings' AS table_name, 'encryptedApiKey' AS column_name, 'text' AS expected_column_type, 'text' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'aiintegrationsettings' AS table_name, 'keyLastFour' AS column_name, 'varchar(4)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'aiintegrationsettings' AS table_name, 'featureSettings' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'aiintegrationsettings' AS table_name, 'connectionStatus' AS column_name, 'varchar(32)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, 'NOT_CONFIGURED' AS expected_default
  UNION ALL SELECT 'aiintegrationsettings' AS table_name, 'lastConnectionTestAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'aiintegrationsettings' AS table_name, 'lastConnectionError' AS column_name, 'text' AS expected_column_type, 'text' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'aiintegrationsettings' AS table_name, 'requestCount' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'aiintegrationsettings' AS table_name, 'inputTokens' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'aiintegrationsettings' AS table_name, 'outputTokens' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'aiintegrationsettings' AS table_name, 'lastRequestAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'aiintegrationsettings' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'aiintegrationsettings' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'searchconsoleintegration' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, 'google-search-console' AS expected_default
  UNION ALL SELECT 'searchconsoleintegration' AS table_name, 'propertyUrl' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, 'https://www.prenaxo.com/' AS expected_default
  UNION ALL SELECT 'searchconsoleintegration' AS table_name, 'encryptedRefreshToken' AS column_name, 'text' AS expected_column_type, 'text' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'searchconsoleintegration' AS table_name, 'grantedScope' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'searchconsoleintegration' AS table_name, 'connectionStatus' AS column_name, 'varchar(32)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, 'NOT_CONFIGURED' AS expected_default
  UNION ALL SELECT 'searchconsoleintegration' AS table_name, 'lastConnectionTestAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'searchconsoleintegration' AS table_name, 'lastConnectionError' AS column_name, 'text' AS expected_column_type, 'text' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'searchconsoleintegration' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'searchconsoleintegration' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'deliveryzone' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'deliveryzone' AS table_name, 'division' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'deliveryzone' AS table_name, 'district' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'deliveryzone' AS table_name, 'charge' AS column_name, 'decimal(10,2)' AS expected_column_type, 'decimal' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'deliveryzone' AS table_name, 'estimatedDelivery' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'deliveryzone' AS table_name, 'insideDhaka' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'deliveryzone' AS table_name, 'active' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '1' AS expected_default
  UNION ALL SELECT 'deliveryzone' AS table_name, 'settingsId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'deliveryzone' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'deliveryzone' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminactivity' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminactivity' AS table_name, 'action' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminactivity' AS table_name, 'entity' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminactivity' AS table_name, 'entityId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminactivity' AS table_name, 'adminId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminactivity' AS table_name, 'metadata' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'adminactivity' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'productId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'metaTitle' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'metaDescription' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'focusKeyword' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'secondaryKeywords' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'searchIntent' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'canonicalUrl' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'robotsIndex' AS column_name, 'enum(''index'',''noindex'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, 'INDEX' AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'robotsFollow' AS column_name, 'enum(''follow'',''nofollow'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, 'FOLLOW' AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'ogTitle' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'ogDescription' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'ogImage' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'twitterTitle' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'twitterDescription' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'twitterImage' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'schemaType' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, 'Product' AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'schemaJson' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'seoScore' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'aiDraft' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'productseo' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'categoryseo' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'categoryseo' AS table_name, 'categoryId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'categoryseo' AS table_name, 'metaTitle' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'categoryseo' AS table_name, 'metaDescription' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'categoryseo' AS table_name, 'focusKeyword' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'categoryseo' AS table_name, 'secondaryKeywords' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'categoryseo' AS table_name, 'canonicalUrl' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'categoryseo' AS table_name, 'robotsIndex' AS column_name, 'enum(''index'',''noindex'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, 'INDEX' AS expected_default
  UNION ALL SELECT 'categoryseo' AS table_name, 'robotsFollow' AS column_name, 'enum(''follow'',''nofollow'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, 'FOLLOW' AS expected_default
  UNION ALL SELECT 'categoryseo' AS table_name, 'ogTitle' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'categoryseo' AS table_name, 'ogDescription' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'categoryseo' AS table_name, 'ogImage' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'categoryseo' AS table_name, 'schemaType' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'categoryseo' AS table_name, 'schemaJson' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'categoryseo' AS table_name, 'seoScore' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'categoryseo' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'categoryseo' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brandseo' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brandseo' AS table_name, 'brandId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brandseo' AS table_name, 'metaTitle' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brandseo' AS table_name, 'metaDescription' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brandseo' AS table_name, 'focusKeyword' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brandseo' AS table_name, 'secondaryKeywords' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brandseo' AS table_name, 'canonicalUrl' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brandseo' AS table_name, 'robotsIndex' AS column_name, 'enum(''index'',''noindex'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, 'INDEX' AS expected_default
  UNION ALL SELECT 'brandseo' AS table_name, 'robotsFollow' AS column_name, 'enum(''follow'',''nofollow'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, 'FOLLOW' AS expected_default
  UNION ALL SELECT 'brandseo' AS table_name, 'ogTitle' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brandseo' AS table_name, 'ogDescription' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brandseo' AS table_name, 'ogImage' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brandseo' AS table_name, 'schemaType' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brandseo' AS table_name, 'schemaJson' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'brandseo' AS table_name, 'seoScore' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'brandseo' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'brandseo' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'page' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'page' AS table_name, 'title' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'page' AS table_name, 'slug' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'page' AS table_name, 'excerpt' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'page' AS table_name, 'content' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'page' AS table_name, 'featuredImage' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'page' AS table_name, 'active' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '1' AS expected_default
  UNION ALL SELECT 'page' AS table_name, 'published' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'page' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'page' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'pageId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'metaTitle' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'metaDescription' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'focusKeyword' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'secondaryKeywords' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'canonicalUrl' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'robotsIndex' AS column_name, 'enum(''index'',''noindex'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, 'INDEX' AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'robotsFollow' AS column_name, 'enum(''follow'',''nofollow'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, 'FOLLOW' AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'ogTitle' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'ogDescription' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'ogImage' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'twitterTitle' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'twitterDescription' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'twitterImage' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'schemaType' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'schemaJson' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'seoScore' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'pageseo' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'redirect' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'redirect' AS table_name, 'fromPath' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'redirect' AS table_name, 'toPath' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'redirect' AS table_name, 'type' AS column_name, 'enum(''permanent'',''temporary'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, 'PERMANENT' AS expected_default
  UNION ALL SELECT 'redirect' AS table_name, 'active' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '1' AS expected_default
  UNION ALL SELECT 'redirect' AS table_name, 'hitCount' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'redirect' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'redirect' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'analyticsevent' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'analyticsevent' AS table_name, 'type' AS column_name, 'enum(''page_view'',''product_view'',''category_view'',''search'',''add_to_cart'',''remove_from_cart'',''wishlist_add'',''wishlist_remove'',''checkout_start'',''purchase'',''login'',''signup'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'analyticsevent' AS table_name, 'userId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'analyticsevent' AS table_name, 'productId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'analyticsevent' AS table_name, 'categoryId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'analyticsevent' AS table_name, 'sessionId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'analyticsevent' AS table_name, 'path' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'analyticsevent' AS table_name, 'referrer' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'analyticsevent' AS table_name, 'source' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'analyticsevent' AS table_name, 'medium' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'analyticsevent' AS table_name, 'campaign' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'analyticsevent' AS table_name, 'metadata' AS column_name, 'json' AS expected_column_type, 'json' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'analyticsevent' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'inventorymovement' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'inventorymovement' AS table_name, 'productId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'inventorymovement' AS table_name, 'quantityChange' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'inventorymovement' AS table_name, 'previousStock' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'inventorymovement' AS table_name, 'newStock' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'inventorymovement' AS table_name, 'reason' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'inventorymovement' AS table_name, 'type' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'inventorymovement' AS table_name, 'adminId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'inventorymovement' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'code' AS column_name, 'varchar(32)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'name' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'type' AS column_name, 'enum(''cod'',''bank_transfer'',''manual_wallet'',''gateway'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, 'MANUAL_WALLET' AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'description' AS column_name, 'text' AS expected_column_type, 'text' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'logoUrl' AS column_name, 'varchar(512)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'requiresTransactionId' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'gatewayProvider' AS column_name, 'varchar(32)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'gatewayChannel' AS column_name, 'varchar(64)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'accountNumber' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'accountName' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'bankName' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'branchName' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'routingNumber' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'instructions' AS column_name, 'text' AS expected_column_type, 'text' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'active' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '1' AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'sortOrder' AS column_name, 'int' AS expected_column_type, 'int' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'paymentmethod' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentattempt' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentattempt' AS table_name, 'orderId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentattempt' AS table_name, 'paymentMethodId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentattempt' AS table_name, 'methodCode' AS column_name, 'varchar(32)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentattempt' AS table_name, 'provider' AS column_name, 'varchar(32)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentattempt' AS table_name, 'checkoutLockUserId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentattempt' AS table_name, 'merchantTransactionId' AS column_name, 'varchar(64)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentattempt' AS table_name, 'providerSessionKey' AS column_name, 'varchar(64)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentattempt' AS table_name, 'providerTransactionId' AS column_name, 'varchar(128)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentattempt' AS table_name, 'amount' AS column_name, 'decimal(10,2)' AS expected_column_type, 'decimal' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentattempt' AS table_name, 'currency' AS column_name, 'varchar(3)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, 'BDT' AS expected_default
  UNION ALL SELECT 'paymentattempt' AS table_name, 'status' AS column_name, 'enum(''created'',''pending'',''paid'',''failed'',''cancelled'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, 'CREATED' AS expected_default
  UNION ALL SELECT 'paymentattempt' AS table_name, 'inventoryReserved' AS column_name, 'tinyint(1)' AS expected_column_type, 'tinyint' AS expected_data_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'paymentattempt' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
  UNION ALL SELECT 'paymentattempt' AS table_name, 'updatedAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentevent' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentevent' AS table_name, 'orderId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentevent' AS table_name, 'actorId' AS column_name, 'varchar(191)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentevent' AS table_name, 'status' AS column_name, 'enum(''pending'',''pending_verification'',''paid'',''failed'',''refunded'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentevent' AS table_name, 'source' AS column_name, 'enum(''system'',''admin'',''gateway'')' AS expected_column_type, 'enum' AS expected_data_type, 'NO' AS expected_nullable, 'SYSTEM' AS expected_default
  UNION ALL SELECT 'paymentevent' AS table_name, 'note' AS column_name, 'text' AS expected_column_type, 'text' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentevent' AS table_name, 'externalReference' AS column_name, 'varchar(128)' AS expected_column_type, 'varchar' AS expected_data_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default
  UNION ALL SELECT 'paymentevent' AS table_name, 'createdAt' AS column_name, 'datetime(3)' AS expected_column_type, 'datetime' AS expected_data_type, 'NO' AS expected_nullable, 'CURRENT_TIMESTAMP(3)' AS expected_default
)
SELECT CASE WHEN c.column_name IS NULL THEN 'FAIL: missing column'
            WHEN LOWER(c.data_type) <> e.expected_data_type THEN 'FAIL: data type mismatch'
            WHEN e.expected_data_type IN ('int','bigint','smallint','mediumint') AND LOWER(c.column_type) LIKE '%unsigned%' THEN 'FAIL: unsigned mismatch'
            WHEN e.expected_data_type NOT IN ('int','bigint','smallint','mediumint') AND LOWER(c.column_type) <> e.expected_column_type THEN 'FAIL: native type/enum mismatch'
            WHEN c.is_nullable <> e.expected_nullable THEN 'FAIL: nullability mismatch'
            WHEN e.expected_default IS NULL AND c.column_default IS NOT NULL THEN 'FAIL: unexpected DB default'
            WHEN e.expected_default IS NOT NULL AND c.column_default IS NULL THEN 'FAIL: missing DB default'
            WHEN e.expected_default IS NOT NULL AND UPPER(REPLACE(CAST(c.column_default AS CHAR),' ','')) <> UPPER(REPLACE(e.expected_default,' ','')) THEN 'FAIL: DB default mismatch'
            ELSE 'PASS' END AS audit_status,
       e.table_name, e.column_name, e.expected_column_type,
       c.column_type AS actual_column_type, e.expected_nullable,
       c.is_nullable AS actual_nullable, e.expected_default,
       CAST(c.column_default AS CHAR) AS actual_default, c.extra,
       c.character_set_name, c.collation_name
FROM expected_columns e LEFT JOIN information_schema.columns c
  ON c.table_schema = DATABASE() AND LOWER(c.table_name) = e.table_name
 AND LOWER(c.column_name) = LOWER(e.column_name)
UNION ALL
SELECT 'EXTRA COLUMN', LOWER(c.table_name), c.column_name, NULL, c.column_type,
       NULL, c.is_nullable, NULL, CAST(c.column_default AS CHAR), c.extra,
       c.character_set_name, c.collation_name
FROM information_schema.columns c LEFT JOIN expected_columns e
  ON e.table_name = LOWER(c.table_name) AND LOWER(e.column_name) = LOWER(c.column_name)
WHERE c.table_schema = DATABASE() AND e.column_name IS NULL
ORDER BY table_name, column_name;

-- All declared Prisma enums. Enum columns are checked in the column comparison.
WITH expected_enums AS (
  SELECT 'Role' AS enum_name, 'USER,ADMIN' AS expected_members, 'user.role' AS used_by
  UNION ALL SELECT 'OrderStatus' AS enum_name, 'PENDING,PROCESSING,SHIPPED,DELIVERED,CANCELLED' AS expected_members, 'order.status' AS used_by
  UNION ALL SELECT 'PaymentStatus' AS enum_name, 'PENDING,PENDING_VERIFICATION,PAID,FAILED,REFUNDED' AS expected_members, 'order.paymentStatus, paymentevent.status' AS used_by
  UNION ALL SELECT 'PaymentMethodType' AS enum_name, 'COD,BANK_TRANSFER,MANUAL_WALLET,GATEWAY' AS expected_members, 'paymentmethod.type' AS used_by
  UNION ALL SELECT 'PaymentAttemptStatus' AS enum_name, 'CREATED,PENDING,PAID,FAILED,CANCELLED' AS expected_members, 'paymentattempt.status' AS used_by
  UNION ALL SELECT 'PaymentEventSource' AS enum_name, 'SYSTEM,ADMIN,GATEWAY' AS expected_members, 'paymentevent.source' AS used_by
  UNION ALL SELECT 'DiscountType' AS enum_name, 'PERCENTAGE,FIXED' AS expected_members, 'coupon.type' AS used_by
  UNION ALL SELECT 'ProductType' AS enum_name, 'SINGLE,COMBO' AS expected_members, 'product.productType' AS used_by
  UNION ALL SELECT 'SEOIndexStatus' AS enum_name, 'INDEX,NOINDEX' AS expected_members, 'productseo.robotsIndex, categoryseo.robotsIndex, brandseo.robotsIndex, pageseo.robotsIndex' AS used_by
  UNION ALL SELECT 'SEORobotsFollow' AS enum_name, 'FOLLOW,NOFOLLOW' AS expected_members, 'productseo.robotsFollow, categoryseo.robotsFollow, brandseo.robotsFollow, pageseo.robotsFollow' AS used_by
  UNION ALL SELECT 'CampaignStatus' AS enum_name, 'DRAFT,SCHEDULED,ACTIVE,PAUSED,COMPLETED,CANCELLED' AS expected_members, '' AS used_by
  UNION ALL SELECT 'CampaignType' AS enum_name, 'DISCOUNT,FLASH_SALE,EMAIL,WHATSAPP,POPUP,BANNER,GENERAL' AS expected_members, '' AS used_by
  UNION ALL SELECT 'AnalyticsEventType' AS enum_name, 'PAGE_VIEW,PRODUCT_VIEW,CATEGORY_VIEW,SEARCH,ADD_TO_CART,REMOVE_FROM_CART,WISHLIST_ADD,WISHLIST_REMOVE,CHECKOUT_START,PURCHASE,LOGIN,SIGNUP' AS expected_members, 'analyticsevent.type' AS used_by
  UNION ALL SELECT 'AIContentType' AS enum_name, 'PRODUCT_DESCRIPTION,META_TITLE,META_DESCRIPTION,ALT_TEXT,CATEGORY_DESCRIPTION,BRAND_DESCRIPTION,BLOG,FAQ,SOCIAL_POST,AD_COPY,EMAIL,WHATSAPP,OTHER' AS expected_members, '' AS used_by
  UNION ALL SELECT 'AIInsightType' AS enum_name, 'SALES,PRODUCT,CUSTOMER,INVENTORY,SEO,MARKETING,GENERAL' AS expected_members, '' AS used_by
  UNION ALL SELECT 'AIActionStatus' AS enum_name, 'PENDING,APPROVED,REJECTED,APPLIED' AS expected_members, '' AS used_by
  UNION ALL SELECT 'RedirectType' AS enum_name, 'PERMANENT,TEMPORARY' AS expected_members, 'redirect.type' AS used_by
)
SELECT enum_name, expected_members, used_by FROM expected_enums ORDER BY enum_name;

SELECT LOWER(table_name) AS table_name, column_name,
       column_type AS actual_enum_definition, is_nullable, column_default
FROM information_schema.columns
WHERE table_schema = DATABASE() AND data_type = 'enum'
ORDER BY table_name, ordinal_position;

-- Index structure: uniqueness, ordered columns and prefix lengths. Actual names are reported.
WITH expected_indexes AS (
  SELECT 'user' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'User.id @id' AS schema_definition
  UNION ALL SELECT 'user' AS table_name, 'unique' AS index_kind, 'email:0' AS expected_signature, 'User.email @unique' AS schema_definition
  UNION ALL SELECT 'adminauthsession' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'AdminAuthSession.id @id' AS schema_definition
  UNION ALL SELECT 'adminauthsession' AS table_name, 'unique' AS index_kind, 'tokenhash:0' AS expected_signature, 'AdminAuthSession.tokenHash @unique' AS schema_definition
  UNION ALL SELECT 'adminauthsession' AS table_name, 'index' AS index_kind, 'userid:0,revokedat:0' AS expected_signature, 'AdminAuthSession.@@index([userId, revokedAt])' AS schema_definition
  UNION ALL SELECT 'adminauthsession' AS table_name, 'index' AS index_kind, 'expiresat:0' AS expected_signature, 'AdminAuthSession.@@index([expiresAt])' AS schema_definition
  UNION ALL SELECT 'adminpasswordresettoken' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'AdminPasswordResetToken.id @id' AS schema_definition
  UNION ALL SELECT 'adminpasswordresettoken' AS table_name, 'unique' AS index_kind, 'tokenhash:0' AS expected_signature, 'AdminPasswordResetToken.tokenHash @unique' AS schema_definition
  UNION ALL SELECT 'adminpasswordresettoken' AS table_name, 'index' AS index_kind, 'userid:0,usedat:0' AS expected_signature, 'AdminPasswordResetToken.@@index([userId, usedAt])' AS schema_definition
  UNION ALL SELECT 'adminpasswordresettoken' AS table_name, 'index' AS index_kind, 'expiresat:0' AS expected_signature, 'AdminPasswordResetToken.@@index([expiresAt])' AS schema_definition
  UNION ALL SELECT 'admininvitetoken' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'AdminInviteToken.id @id' AS schema_definition
  UNION ALL SELECT 'admininvitetoken' AS table_name, 'unique' AS index_kind, 'tokenhash:0' AS expected_signature, 'AdminInviteToken.tokenHash @unique' AS schema_definition
  UNION ALL SELECT 'admininvitetoken' AS table_name, 'index' AS index_kind, 'expiresat:0' AS expected_signature, 'AdminInviteToken.@@index([expiresAt])' AS schema_definition
  UNION ALL SELECT 'admininvitetoken' AS table_name, 'index' AS index_kind, 'userid:0,usedat:0,revokedat:0' AS expected_signature, 'AdminInviteToken.@@index([userId, usedAt, revokedAt])' AS schema_definition
  UNION ALL SELECT 'adminloginthrottle' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'AdminLoginThrottle.id @id' AS schema_definition
  UNION ALL SELECT 'adminloginthrottle' AS table_name, 'unique' AS index_kind, 'key:0' AS expected_signature, 'AdminLoginThrottle.key @unique' AS schema_definition
  UNION ALL SELECT 'securityevent' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'SecurityEvent.id @id' AS schema_definition
  UNION ALL SELECT 'securityevent' AS table_name, 'index' AS index_kind, 'eventtype:0,createdat:0' AS expected_signature, 'SecurityEvent.@@index([eventType, createdAt])' AS schema_definition
  UNION ALL SELECT 'securityevent' AS table_name, 'index' AS index_kind, 'userid:0,createdat:0' AS expected_signature, 'SecurityEvent.@@index([userId, createdAt])' AS schema_definition
  UNION ALL SELECT 'adminpermission' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'AdminPermission.id @id' AS schema_definition
  UNION ALL SELECT 'adminpermission' AS table_name, 'unique' AS index_kind, 'key:0' AS expected_signature, 'AdminPermission.key @unique' AS schema_definition
  UNION ALL SELECT 'adminrole' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'AdminRole.id @id' AS schema_definition
  UNION ALL SELECT 'adminrole' AS table_name, 'unique' AS index_kind, 'name:0' AS expected_signature, 'AdminRole.name @unique' AS schema_definition
  UNION ALL SELECT 'adminrole' AS table_name, 'unique' AS index_kind, 'key:0' AS expected_signature, 'AdminRole.key @unique' AS schema_definition
  UNION ALL SELECT 'adminrolepermission' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'AdminRolePermission.id @id' AS schema_definition
  UNION ALL SELECT 'adminrolepermission' AS table_name, 'unique' AS index_kind, 'adminroleid:0,permissionid:0' AS expected_signature, 'AdminRolePermission.@@unique([adminRoleId, permissionId])' AS schema_definition
  UNION ALL SELECT 'adminuserrole' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'AdminUserRole.id @id' AS schema_definition
  UNION ALL SELECT 'adminuserrole' AS table_name, 'unique' AS index_kind, 'userid:0,adminroleid:0' AS expected_signature, 'AdminUserRole.@@unique([userId, adminRoleId])' AS schema_definition
  UNION ALL SELECT 'category' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'Category.id @id' AS schema_definition
  UNION ALL SELECT 'category' AS table_name, 'unique' AS index_kind, 'slug:0' AS expected_signature, 'Category.slug @unique' AS schema_definition
  UNION ALL SELECT 'brand' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'Brand.id @id' AS schema_definition
  UNION ALL SELECT 'brand' AS table_name, 'unique' AS index_kind, 'slug:0' AS expected_signature, 'Brand.slug @unique' AS schema_definition
  UNION ALL SELECT 'product' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'Product.id @id' AS schema_definition
  UNION ALL SELECT 'product' AS table_name, 'unique' AS index_kind, 'slug:0' AS expected_signature, 'Product.slug @unique' AS schema_definition
  UNION ALL SELECT 'product' AS table_name, 'unique' AS index_kind, 'sku:0' AS expected_signature, 'Product.sku @unique' AS schema_definition
  UNION ALL SELECT 'product' AS table_name, 'index' AS index_kind, 'categoryid:0,active:0' AS expected_signature, 'Product.@@index([categoryId, active])' AS schema_definition
  UNION ALL SELECT 'product' AS table_name, 'index' AS index_kind, 'brandid:0,active:0' AS expected_signature, 'Product.@@index([brandId, active])' AS schema_definition
  UNION ALL SELECT 'productcomboitem' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'ProductComboItem.id @id' AS schema_definition
  UNION ALL SELECT 'productcomboitem' AS table_name, 'unique' AS index_kind, 'comboproductid:64,includedproductid:64' AS expected_signature, 'ProductComboItem.@@unique([comboProductId(length: 64), includedProductId(length: 64)])' AS schema_definition
  UNION ALL SELECT 'productcomboitem' AS table_name, 'index' AS index_kind, 'comboproductid:0' AS expected_signature, 'ProductComboItem.@@index([comboProductId])' AS schema_definition
  UNION ALL SELECT 'productcomboitem' AS table_name, 'index' AS index_kind, 'includedproductid:0' AS expected_signature, 'ProductComboItem.@@index([includedProductId])' AS schema_definition
  UNION ALL SELECT 'productimage' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'ProductImage.id @id' AS schema_definition
  UNION ALL SELECT 'productimage' AS table_name, 'index' AS index_kind, 'productid:0,sortorder:0' AS expected_signature, 'ProductImage.@@index([productId, sortOrder])' AS schema_definition
  UNION ALL SELECT 'productvariant' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'ProductVariant.id @id' AS schema_definition
  UNION ALL SELECT 'productvariant' AS table_name, 'unique' AS index_kind, 'sku:0' AS expected_signature, 'ProductVariant.sku @unique' AS schema_definition
  UNION ALL SELECT 'productvariant' AS table_name, 'index' AS index_kind, 'productid:0' AS expected_signature, 'ProductVariant.@@index([productId])' AS schema_definition
  UNION ALL SELECT 'attribute' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'Attribute.id @id' AS schema_definition
  UNION ALL SELECT 'attribute' AS table_name, 'unique' AS index_kind, 'slug:0' AS expected_signature, 'Attribute.slug @unique' AS schema_definition
  UNION ALL SELECT 'attributevalue' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'AttributeValue.id @id' AS schema_definition
  UNION ALL SELECT 'attributevalue' AS table_name, 'unique' AS index_kind, 'attributeid:64,slug:64' AS expected_signature, 'AttributeValue.@@unique([attributeId(length: 64), slug(length: 64)])' AS schema_definition
  UNION ALL SELECT 'attributevalue' AS table_name, 'index' AS index_kind, 'attributeid:0,active:0' AS expected_signature, 'AttributeValue.@@index([attributeId, active])' AS schema_definition
  UNION ALL SELECT 'categoryattribute' AS table_name, 'primary' AS index_kind, 'categoryid:64,attributeid:64' AS expected_signature, 'CategoryAttribute.@@id([categoryId(length: 64), attributeId(length: 64)])' AS schema_definition
  UNION ALL SELECT 'categoryattribute' AS table_name, 'index' AS index_kind, 'attributeid:0' AS expected_signature, 'CategoryAttribute.@@index([attributeId])' AS schema_definition
  UNION ALL SELECT 'productattributevalue' AS table_name, 'primary' AS index_kind, 'productid:64,attributevalueid:64' AS expected_signature, 'ProductAttributeValue.@@id([productId(length: 64), attributeValueId(length: 64)])' AS schema_definition
  UNION ALL SELECT 'productattributevalue' AS table_name, 'index' AS index_kind, 'attributevalueid:0' AS expected_signature, 'ProductAttributeValue.@@index([attributeValueId])' AS schema_definition
  UNION ALL SELECT 'productvariantattributevalue' AS table_name, 'primary' AS index_kind, 'variantid:64,attributevalueid:64' AS expected_signature, 'ProductVariantAttributeValue.@@id([variantId(length: 64), attributeValueId(length: 64)])' AS schema_definition
  UNION ALL SELECT 'productvariantattributevalue' AS table_name, 'index' AS index_kind, 'attributevalueid:0' AS expected_signature, 'ProductVariantAttributeValue.@@index([attributeValueId])' AS schema_definition
  UNION ALL SELECT 'cart' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'Cart.id @id' AS schema_definition
  UNION ALL SELECT 'cart' AS table_name, 'unique' AS index_kind, 'userid:0' AS expected_signature, 'Cart.userId @unique' AS schema_definition
  UNION ALL SELECT 'cartitem' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'CartItem.id @id' AS schema_definition
  UNION ALL SELECT 'cartitem' AS table_name, 'unique' AS index_kind, 'cartid:32,productid:32,variantid:32,attributeselectionkey:128' AS expected_signature, 'CartItem.@@unique([cartId(length: 32), productId(length: 32), variantId(length: 32), attributeSelectionKey(length: 128)])' AS schema_definition
  UNION ALL SELECT 'wishlist' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'Wishlist.id @id' AS schema_definition
  UNION ALL SELECT 'wishlist' AS table_name, 'unique' AS index_kind, 'userid:0' AS expected_signature, 'Wishlist.userId @unique' AS schema_definition
  UNION ALL SELECT 'wishlistitem' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'WishlistItem.id @id' AS schema_definition
  UNION ALL SELECT 'wishlistitem' AS table_name, 'unique' AS index_kind, 'wishlistid:64,productid:64' AS expected_signature, 'WishlistItem.@@unique([wishlistId(length: 64), productId(length: 64)])' AS schema_definition
  UNION ALL SELECT 'order' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'Order.id @id' AS schema_definition
  UNION ALL SELECT 'order' AS table_name, 'unique' AS index_kind, 'ordernumber:0' AS expected_signature, 'Order.orderNumber @unique' AS schema_definition
  UNION ALL SELECT 'orderitem' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'OrderItem.id @id' AS schema_definition
  UNION ALL SELECT 'orderitem' AS table_name, 'index' AS index_kind, 'productid:0' AS expected_signature, 'OrderItem.@@index([productId])' AS schema_definition
  UNION ALL SELECT 'coupon' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'Coupon.id @id' AS schema_definition
  UNION ALL SELECT 'coupon' AS table_name, 'unique' AS index_kind, 'code:0' AS expected_signature, 'Coupon.code @unique' AS schema_definition
  UNION ALL SELECT 'review' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'Review.id @id' AS schema_definition
  UNION ALL SELECT 'review' AS table_name, 'unique' AS index_kind, 'userid:0,productid:0' AS expected_signature, 'Review.@@unique([userId, productId])' AS schema_definition
  UNION ALL SELECT 'review' AS table_name, 'index' AS index_kind, 'productid:0,approved:0,createdat:0' AS expected_signature, 'Review.@@index([productId, approved, createdAt])' AS schema_definition
  UNION ALL SELECT 'banner' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'Banner.id @id' AS schema_definition
  UNION ALL SELECT 'homerightbanner' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'HomeRightBanner.id @id' AS schema_definition
  UNION ALL SELECT 'homepagesection' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'HomepageSection.id @id' AS schema_definition
  UNION ALL SELECT 'homepagesection' AS table_name, 'index' AS index_kind, 'categoryid:0' AS expected_signature, 'HomepageSection.@@index([categoryId])' AS schema_definition
  UNION ALL SELECT 'homepagesectionproduct' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'HomepageSectionProduct.id @id' AS schema_definition
  UNION ALL SELECT 'homepagesectionproduct' AS table_name, 'unique' AS index_kind, 'sectionid:0,productid:0' AS expected_signature, 'HomepageSectionProduct.@@unique([sectionId, productId])' AS schema_definition
  UNION ALL SELECT 'homepagesectionproduct' AS table_name, 'index' AS index_kind, 'sectionid:0,sortorder:0' AS expected_signature, 'HomepageSectionProduct.@@index([sectionId, sortOrder])' AS schema_definition
  UNION ALL SELECT 'homepagesectionproduct' AS table_name, 'index' AS index_kind, 'productid:0' AS expected_signature, 'HomepageSectionProduct.@@index([productId])' AS schema_definition
  UNION ALL SELECT 'sitesettings' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'SiteSettings.id @id' AS schema_definition
  UNION ALL SELECT 'aiintegrationsettings' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'AIIntegrationSettings.id @id' AS schema_definition
  UNION ALL SELECT 'searchconsoleintegration' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'SearchConsoleIntegration.id @id' AS schema_definition
  UNION ALL SELECT 'deliveryzone' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'DeliveryZone.id @id' AS schema_definition
  UNION ALL SELECT 'deliveryzone' AS table_name, 'unique' AS index_kind, 'district:0' AS expected_signature, 'DeliveryZone.district @unique' AS schema_definition
  UNION ALL SELECT 'adminactivity' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'AdminActivity.id @id' AS schema_definition
  UNION ALL SELECT 'adminactivity' AS table_name, 'index' AS index_kind, 'adminid:0' AS expected_signature, 'AdminActivity.@@index([adminId])' AS schema_definition
  UNION ALL SELECT 'adminactivity' AS table_name, 'index' AS index_kind, 'createdat:0' AS expected_signature, 'AdminActivity.@@index([createdAt])' AS schema_definition
  UNION ALL SELECT 'adminactivity' AS table_name, 'index' AS index_kind, 'entity:0' AS expected_signature, 'AdminActivity.@@index([entity])' AS schema_definition
  UNION ALL SELECT 'productseo' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'ProductSEO.id @id' AS schema_definition
  UNION ALL SELECT 'productseo' AS table_name, 'unique' AS index_kind, 'productid:0' AS expected_signature, 'ProductSEO.productId @unique' AS schema_definition
  UNION ALL SELECT 'categoryseo' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'CategorySEO.id @id' AS schema_definition
  UNION ALL SELECT 'categoryseo' AS table_name, 'unique' AS index_kind, 'categoryid:0' AS expected_signature, 'CategorySEO.categoryId @unique' AS schema_definition
  UNION ALL SELECT 'brandseo' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'BrandSEO.id @id' AS schema_definition
  UNION ALL SELECT 'brandseo' AS table_name, 'unique' AS index_kind, 'brandid:0' AS expected_signature, 'BrandSEO.brandId @unique' AS schema_definition
  UNION ALL SELECT 'page' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'Page.id @id' AS schema_definition
  UNION ALL SELECT 'page' AS table_name, 'unique' AS index_kind, 'slug:0' AS expected_signature, 'Page.slug @unique' AS schema_definition
  UNION ALL SELECT 'pageseo' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'PageSEO.id @id' AS schema_definition
  UNION ALL SELECT 'pageseo' AS table_name, 'unique' AS index_kind, 'pageid:0' AS expected_signature, 'PageSEO.pageId @unique' AS schema_definition
  UNION ALL SELECT 'redirect' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'Redirect.id @id' AS schema_definition
  UNION ALL SELECT 'redirect' AS table_name, 'unique' AS index_kind, 'frompath:0' AS expected_signature, 'Redirect.fromPath @unique' AS schema_definition
  UNION ALL SELECT 'analyticsevent' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'AnalyticsEvent.id @id' AS schema_definition
  UNION ALL SELECT 'analyticsevent' AS table_name, 'index' AS index_kind, 'type:0' AS expected_signature, 'AnalyticsEvent.@@index([type])' AS schema_definition
  UNION ALL SELECT 'analyticsevent' AS table_name, 'index' AS index_kind, 'createdat:0' AS expected_signature, 'AnalyticsEvent.@@index([createdAt])' AS schema_definition
  UNION ALL SELECT 'analyticsevent' AS table_name, 'index' AS index_kind, 'userid:0' AS expected_signature, 'AnalyticsEvent.@@index([userId])' AS schema_definition
  UNION ALL SELECT 'analyticsevent' AS table_name, 'index' AS index_kind, 'productid:0' AS expected_signature, 'AnalyticsEvent.@@index([productId])' AS schema_definition
  UNION ALL SELECT 'analyticsevent' AS table_name, 'index' AS index_kind, 'categoryid:0' AS expected_signature, 'AnalyticsEvent.@@index([categoryId])' AS schema_definition
  UNION ALL SELECT 'inventorymovement' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'InventoryMovement.id @id' AS schema_definition
  UNION ALL SELECT 'inventorymovement' AS table_name, 'index' AS index_kind, 'productid:0' AS expected_signature, 'InventoryMovement.@@index([productId])' AS schema_definition
  UNION ALL SELECT 'inventorymovement' AS table_name, 'index' AS index_kind, 'createdat:0' AS expected_signature, 'InventoryMovement.@@index([createdAt])' AS schema_definition
  UNION ALL SELECT 'paymentmethod' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'PaymentMethod.id @id' AS schema_definition
  UNION ALL SELECT 'paymentmethod' AS table_name, 'unique' AS index_kind, 'code:0' AS expected_signature, 'PaymentMethod.code @unique' AS schema_definition
  UNION ALL SELECT 'paymentmethod' AS table_name, 'index' AS index_kind, 'active:0,sortorder:0' AS expected_signature, 'PaymentMethod.@@index([active, sortOrder])' AS schema_definition
  UNION ALL SELECT 'paymentattempt' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'PaymentAttempt.id @id' AS schema_definition
  UNION ALL SELECT 'paymentattempt' AS table_name, 'unique' AS index_kind, 'checkoutlockuserid:0' AS expected_signature, 'PaymentAttempt.checkoutLockUserId @unique' AS schema_definition
  UNION ALL SELECT 'paymentattempt' AS table_name, 'unique' AS index_kind, 'merchanttransactionid:0' AS expected_signature, 'PaymentAttempt.merchantTransactionId @unique' AS schema_definition
  UNION ALL SELECT 'paymentattempt' AS table_name, 'unique' AS index_kind, 'providersessionkey:0' AS expected_signature, 'PaymentAttempt.providerSessionKey @unique' AS schema_definition
  UNION ALL SELECT 'paymentattempt' AS table_name, 'unique' AS index_kind, 'providertransactionid:0' AS expected_signature, 'PaymentAttempt.providerTransactionId @unique' AS schema_definition
  UNION ALL SELECT 'paymentattempt' AS table_name, 'index' AS index_kind, 'orderid:0,status:0' AS expected_signature, 'PaymentAttempt.@@index([orderId, status])' AS schema_definition
  UNION ALL SELECT 'paymentattempt' AS table_name, 'index' AS index_kind, 'paymentmethodid:0' AS expected_signature, 'PaymentAttempt.@@index([paymentMethodId])' AS schema_definition
  UNION ALL SELECT 'paymentevent' AS table_name, 'primary' AS index_kind, 'id:0' AS expected_signature, 'PaymentEvent.id @id' AS schema_definition
  UNION ALL SELECT 'paymentevent' AS table_name, 'index' AS index_kind, 'orderid:0,createdat:0' AS expected_signature, 'PaymentEvent.@@index([orderId, createdAt])' AS schema_definition
  UNION ALL SELECT 'paymentevent' AS table_name, 'index' AS index_kind, 'actorid:0,createdat:0' AS expected_signature, 'PaymentEvent.@@index([actorId, createdAt])' AS schema_definition
), actual_indexes AS (
  SELECT LOWER(table_name) AS table_name, index_name,
         CASE WHEN index_name = 'PRIMARY' THEN 'primary'
              WHEN MAX(non_unique) = 0 THEN 'unique' ELSE 'index' END AS index_kind,
         LOWER(GROUP_CONCAT(CONCAT(COALESCE(column_name, '<expression>'), ':', COALESCE(sub_part, 0))
                            ORDER BY seq_in_index SEPARATOR ',')) AS index_signature
  FROM information_schema.statistics WHERE table_schema = DATABASE()
  GROUP BY LOWER(table_name), index_name
)
SELECT CASE WHEN COUNT(a.index_name) = 0 THEN 'FAIL: missing index'
            WHEN COUNT(a.index_name) > 1 THEN 'REVIEW: duplicate equivalent indexes'
            ELSE 'PASS' END AS audit_status,
       e.table_name, e.index_kind, e.expected_signature, e.schema_definition,
       GROUP_CONCAT(a.index_name ORDER BY a.index_name SEPARATOR ',') AS actual_index_names
FROM expected_indexes e LEFT JOIN actual_indexes a
  ON a.table_name=e.table_name AND a.index_kind=e.index_kind AND a.index_signature=e.expected_signature
GROUP BY e.table_name,e.index_kind,e.expected_signature,e.schema_definition
UNION ALL
SELECT 'EXTRA INDEX', a.table_name, a.index_kind, a.index_signature, NULL, a.index_name
FROM actual_indexes a
WHERE NOT EXISTS (SELECT 1 FROM expected_indexes e WHERE e.table_name=a.table_name
                  AND e.index_kind=a.index_kind AND e.expected_signature=a.index_signature)
ORDER BY table_name, index_kind, expected_signature;

-- All relation fields. relationMode=prisma means these are Prisma-managed relations.
WITH expected_relations AS (
  SELECT 'user' AS source_table, 'orders' AS relation_field, 'order' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'user' AS source_table, 'cart' AS relation_field, 'cart' AS target_table, 'optional' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'user' AS source_table, 'wishlist' AS relation_field, 'wishlist' AS target_table, 'optional' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'user' AS source_table, 'reviews' AS relation_field, 'review' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'user' AS source_table, 'activities' AS relation_field, 'adminactivity' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'user' AS source_table, 'paymentEvents' AS relation_field, 'paymentevent' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'user' AS source_table, 'analyticsEvents' AS relation_field, 'analyticsevent' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'user' AS source_table, 'inventoryMovements' AS relation_field, 'inventorymovement' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'user' AS source_table, 'adminRoles' AS relation_field, 'adminuserrole' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'user' AS source_table, 'authSessions' AS relation_field, 'adminauthsession' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'user' AS source_table, 'passwordResetTokens' AS relation_field, 'adminpasswordresettoken' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'user' AS source_table, 'inviteTokens' AS relation_field, 'admininvitetoken' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'user' AS source_table, 'securityEvents' AS relation_field, 'securityevent' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'adminauthsession' AS source_table, 'user' AS relation_field, 'user' AS target_table, 'required' AS cardinality, 'userId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'adminpasswordresettoken' AS source_table, 'user' AS relation_field, 'user' AS target_table, 'required' AS cardinality, 'userId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'admininvitetoken' AS source_table, 'user' AS relation_field, 'user' AS target_table, 'required' AS cardinality, 'userId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'securityevent' AS source_table, 'user' AS relation_field, 'user' AS target_table, 'optional' AS cardinality, 'userId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'adminpermission' AS source_table, 'rolePermissions' AS relation_field, 'adminrolepermission' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'adminrole' AS source_table, 'permissions' AS relation_field, 'adminrolepermission' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'adminrole' AS source_table, 'userRoles' AS relation_field, 'adminuserrole' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'adminrolepermission' AS source_table, 'adminRole' AS relation_field, 'adminrole' AS target_table, 'required' AS cardinality, 'adminRoleId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'adminrolepermission' AS source_table, 'permission' AS relation_field, 'adminpermission' AS target_table, 'required' AS cardinality, 'permissionId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'adminuserrole' AS source_table, 'user' AS relation_field, 'user' AS target_table, 'required' AS cardinality, 'userId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'adminuserrole' AS source_table, 'role' AS relation_field, 'adminrole' AS target_table, 'required' AS cardinality, 'adminRoleId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'category' AS source_table, 'parent' AS relation_field, 'category' AS target_table, 'optional' AS cardinality, 'parentId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'category' AS source_table, 'children' AS relation_field, 'category' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'category' AS source_table, 'homepageSections' AS relation_field, 'homepagesection' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'category' AS source_table, 'products' AS relation_field, 'product' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'category' AS source_table, 'attributes' AS relation_field, 'categoryattribute' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'category' AS source_table, 'seo' AS relation_field, 'categoryseo' AS target_table, 'optional' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'category' AS source_table, 'analyticsEvents' AS relation_field, 'analyticsevent' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'brand' AS source_table, 'products' AS relation_field, 'product' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'brand' AS source_table, 'seo' AS relation_field, 'brandseo' AS target_table, 'optional' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'product' AS source_table, 'brandRelation' AS relation_field, 'brand' AS target_table, 'optional' AS cardinality, 'brandId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'product' AS source_table, 'category' AS relation_field, 'category' AS target_table, 'optional' AS cardinality, 'categoryId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'product' AS source_table, 'images' AS relation_field, 'productimage' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'product' AS source_table, 'variants' AS relation_field, 'productvariant' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'product' AS source_table, 'attributeValues' AS relation_field, 'productattributevalue' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'product' AS source_table, 'orderItems' AS relation_field, 'orderitem' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'product' AS source_table, 'reviews' AS relation_field, 'review' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'product' AS source_table, 'cartItems' AS relation_field, 'cartitem' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'product' AS source_table, 'wishlistItems' AS relation_field, 'wishlistitem' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'product' AS source_table, 'homepageSections' AS relation_field, 'homepagesectionproduct' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'product' AS source_table, 'seo' AS relation_field, 'productseo' AS target_table, 'optional' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'product' AS source_table, 'analyticsEvents' AS relation_field, 'analyticsevent' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'product' AS source_table, 'inventoryMovements' AS relation_field, 'inventorymovement' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'product' AS source_table, 'comboItems' AS relation_field, 'productcomboitem' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'product' AS source_table, 'includedInCombos' AS relation_field, 'productcomboitem' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'productcomboitem' AS source_table, 'comboProduct' AS relation_field, 'product' AS target_table, 'required' AS cardinality, 'comboProductId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'productcomboitem' AS source_table, 'includedProduct' AS relation_field, 'product' AS target_table, 'required' AS cardinality, 'includedProductId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'productimage' AS source_table, 'product' AS relation_field, 'product' AS target_table, 'required' AS cardinality, 'productId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'productvariant' AS source_table, 'product' AS relation_field, 'product' AS target_table, 'required' AS cardinality, 'productId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'productvariant' AS source_table, 'attributeValues' AS relation_field, 'productvariantattributevalue' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'productvariant' AS source_table, 'cartItems' AS relation_field, 'cartitem' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'productvariant' AS source_table, 'orderItems' AS relation_field, 'orderitem' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'attribute' AS source_table, 'values' AS relation_field, 'attributevalue' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'attribute' AS source_table, 'categories' AS relation_field, 'categoryattribute' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'attributevalue' AS source_table, 'attribute' AS relation_field, 'attribute' AS target_table, 'required' AS cardinality, 'attributeId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'attributevalue' AS source_table, 'products' AS relation_field, 'productattributevalue' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'attributevalue' AS source_table, 'variants' AS relation_field, 'productvariantattributevalue' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'categoryattribute' AS source_table, 'category' AS relation_field, 'category' AS target_table, 'required' AS cardinality, 'categoryId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'categoryattribute' AS source_table, 'attribute' AS relation_field, 'attribute' AS target_table, 'required' AS cardinality, 'attributeId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'productattributevalue' AS source_table, 'product' AS relation_field, 'product' AS target_table, 'required' AS cardinality, 'productId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'productattributevalue' AS source_table, 'attributeValue' AS relation_field, 'attributevalue' AS target_table, 'required' AS cardinality, 'attributeValueId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'productvariantattributevalue' AS source_table, 'variant' AS relation_field, 'productvariant' AS target_table, 'required' AS cardinality, 'variantId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'productvariantattributevalue' AS source_table, 'attributeValue' AS relation_field, 'attributevalue' AS target_table, 'required' AS cardinality, 'attributeValueId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'cart' AS source_table, 'user' AS relation_field, 'user' AS target_table, 'required' AS cardinality, 'userId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'cart' AS source_table, 'items' AS relation_field, 'cartitem' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'cartitem' AS source_table, 'cart' AS relation_field, 'cart' AS target_table, 'required' AS cardinality, 'cartId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'cartitem' AS source_table, 'product' AS relation_field, 'product' AS target_table, 'required' AS cardinality, 'productId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'cartitem' AS source_table, 'variant' AS relation_field, 'productvariant' AS target_table, 'optional' AS cardinality, 'variantId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'wishlist' AS source_table, 'user' AS relation_field, 'user' AS target_table, 'required' AS cardinality, 'userId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'wishlist' AS source_table, 'items' AS relation_field, 'wishlistitem' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'wishlistitem' AS source_table, 'wishlist' AS relation_field, 'wishlist' AS target_table, 'required' AS cardinality, 'wishlistId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'wishlistitem' AS source_table, 'product' AS relation_field, 'product' AS target_table, 'required' AS cardinality, 'productId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'order' AS source_table, 'user' AS relation_field, 'user' AS target_table, 'optional' AS cardinality, 'userId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'order' AS source_table, 'paymentAttempts' AS relation_field, 'paymentattempt' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'order' AS source_table, 'paymentEvents' AS relation_field, 'paymentevent' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'order' AS source_table, 'items' AS relation_field, 'orderitem' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'orderitem' AS source_table, 'order' AS relation_field, 'order' AS target_table, 'required' AS cardinality, 'orderId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'orderitem' AS source_table, 'product' AS relation_field, 'product' AS target_table, 'required' AS cardinality, 'productId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'orderitem' AS source_table, 'variant' AS relation_field, 'productvariant' AS target_table, 'optional' AS cardinality, 'variantId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'review' AS source_table, 'user' AS relation_field, 'user' AS target_table, 'required' AS cardinality, 'userId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'review' AS source_table, 'product' AS relation_field, 'product' AS target_table, 'required' AS cardinality, 'productId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'homepagesection' AS source_table, 'category' AS relation_field, 'category' AS target_table, 'optional' AS cardinality, 'categoryId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'homepagesection' AS source_table, 'products' AS relation_field, 'homepagesectionproduct' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'homepagesectionproduct' AS source_table, 'section' AS relation_field, 'homepagesection' AS target_table, 'required' AS cardinality, 'sectionId' AS local_fields, 'id' AS referenced_fields, 'Cascade' AS on_delete, 'Cascade' AS on_update
  UNION ALL SELECT 'homepagesectionproduct' AS source_table, 'product' AS relation_field, 'product' AS target_table, 'required' AS cardinality, 'productId' AS local_fields, 'id' AS referenced_fields, 'Cascade' AS on_delete, 'Cascade' AS on_update
  UNION ALL SELECT 'adminactivity' AS source_table, 'admin' AS relation_field, 'user' AS target_table, 'required' AS cardinality, 'adminId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'productseo' AS source_table, 'product' AS relation_field, 'product' AS target_table, 'required' AS cardinality, 'productId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'categoryseo' AS source_table, 'category' AS relation_field, 'category' AS target_table, 'required' AS cardinality, 'categoryId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'brandseo' AS source_table, 'brand' AS relation_field, 'brand' AS target_table, 'required' AS cardinality, 'brandId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'page' AS source_table, 'seo' AS relation_field, 'pageseo' AS target_table, 'optional' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'pageseo' AS source_table, 'page' AS relation_field, 'page' AS target_table, 'required' AS cardinality, 'pageId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'analyticsevent' AS source_table, 'user' AS relation_field, 'user' AS target_table, 'optional' AS cardinality, 'userId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'analyticsevent' AS source_table, 'product' AS relation_field, 'product' AS target_table, 'optional' AS cardinality, 'productId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'analyticsevent' AS source_table, 'category' AS relation_field, 'category' AS target_table, 'optional' AS cardinality, 'categoryId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'inventorymovement' AS source_table, 'product' AS relation_field, 'product' AS target_table, 'required' AS cardinality, 'productId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'inventorymovement' AS source_table, 'admin' AS relation_field, 'user' AS target_table, 'optional' AS cardinality, 'adminId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'paymentmethod' AS source_table, 'paymentAttempts' AS relation_field, 'paymentattempt' AS target_table, 'list' AS cardinality, CAST(NULL AS CHAR) AS local_fields, CAST(NULL AS CHAR) AS referenced_fields, CAST(NULL AS CHAR) AS on_delete, CAST(NULL AS CHAR) AS on_update
  UNION ALL SELECT 'paymentattempt' AS source_table, 'order' AS relation_field, 'order' AS target_table, 'required' AS cardinality, 'orderId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'paymentattempt' AS source_table, 'paymentMethod' AS relation_field, 'paymentmethod' AS target_table, 'optional' AS cardinality, 'paymentMethodId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'paymentevent' AS source_table, 'order' AS relation_field, 'order' AS target_table, 'required' AS cardinality, 'orderId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
  UNION ALL SELECT 'paymentevent' AS source_table, 'actor' AS relation_field, 'user' AS target_table, 'optional' AS cardinality, 'actorId' AS local_fields, 'id' AS referenced_fields, 'NoAction' AS on_delete, 'NoAction' AS on_update
)
SELECT source_table, relation_field, target_table, cardinality, local_fields,
       referenced_fields, on_delete, on_update, 'Prisma-managed relation' AS enforcement_mode
FROM expected_relations ORDER BY source_table, relation_field;

SELECT COUNT(*) AS physical_foreign_key_count,
       IF(COUNT(*)=0,'PASS: no physical FK constraints (relationMode=prisma)',
          'REVIEW: existing physical FKs are reported below') AS relation_mode_status
FROM information_schema.key_column_usage
WHERE table_schema=DATABASE() AND referenced_table_name IS NOT NULL;

SELECT kcu.table_name, kcu.constraint_name,
       GROUP_CONCAT(kcu.column_name ORDER BY kcu.ordinal_position SEPARATOR ',') AS local_columns,
       kcu.referenced_table_name,
       GROUP_CONCAT(kcu.referenced_column_name ORDER BY kcu.ordinal_position SEPARATOR ',') AS referenced_columns
FROM information_schema.key_column_usage kcu
WHERE kcu.table_schema=DATABASE() AND kcu.referenced_table_name IS NOT NULL
GROUP BY kcu.table_name,kcu.constraint_name,kcu.referenced_table_name
ORDER BY kcu.table_name,kcu.constraint_name;
