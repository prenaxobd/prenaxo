-- READ-ONLY verification after tidb_safe_reconciliation.sql.
-- No DDL or row writes are performed.
-- This file checks the reconciliation scope; use tidb_full_schema_audit.sql
-- for all Prisma models, scalar fields, enums, indexes, and relations.

USE `prenaxo_restore2`;

SELECT
  DATABASE() AS selected_database,
  IF(DATABASE() = 'prenaxo_restore2', 'PASS', 'WRONG DATABASE') AS target_check;

SELECT expected.table_name,
       IF(t.table_name IS NULL, 'FAIL: missing', 'PASS: present') AS status
FROM (
  SELECT 'homepagesectionproduct' AS table_name
  UNION ALL SELECT 'paymentattempt'
  UNION ALL SELECT 'paymentevent'
) AS expected
LEFT JOIN information_schema.tables AS t
  ON t.table_schema = DATABASE()
 AND LOWER(t.table_name) = expected.table_name
ORDER BY expected.table_name;

SELECT expected.table_name,
       expected.column_name,
       expected.expected_type,
       COALESCE(c.column_type, 'FAIL: missing') AS actual_type,
       expected.expected_nullable,
       c.is_nullable,
       expected.expected_default,
       c.column_default AS actual_default,
       expected.expected_charset,
       c.character_set_name AS actual_charset,
       expected.expected_collation,
       c.collation_name AS actual_collation,
       CASE
         WHEN c.column_name IS NULL THEN 'FAIL: missing'
         WHEN LOWER(c.column_type) <> expected.expected_type
           OR c.is_nullable <> expected.expected_nullable THEN 'FAIL: type/nullability mismatch'
         WHEN expected.expected_default IS NULL AND c.column_default IS NOT NULL THEN 'FAIL: unexpected default'
         WHEN expected.expected_default IS NOT NULL AND c.column_default IS NULL THEN 'FAIL: missing default'
         WHEN expected.expected_default IS NOT NULL
          AND LOWER(REPLACE(CAST(c.column_default AS CHAR), ' ', '')) <> LOWER(expected.expected_default)
          AND NOT (expected.expected_default = '0' AND CAST(c.column_default AS CHAR) IN ('0', 'FALSE')) THEN 'FAIL: default mismatch'
         WHEN expected.expected_charset IS NOT NULL
          AND (LOWER(c.character_set_name) <> expected.expected_charset
            OR LOWER(c.collation_name) <> expected.expected_collation) THEN 'FAIL: charset/collation mismatch'
         ELSE 'PASS'
       END AS verification_status
FROM (
  SELECT 'homepagesectionproduct' AS table_name, 'id' AS column_name, 'varchar(191)' AS expected_type, 'NO' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default, 'utf8mb4' AS expected_charset, 'utf8mb4_unicode_ci' AS expected_collation
  UNION ALL SELECT 'homepagesectionproduct', 'sectionId', 'varchar(191)', 'NO', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'homepagesectionproduct', 'productId', 'varchar(191)', 'NO', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'homepagesectionproduct', 'sortOrder', 'int', 'NO', '0', NULL, NULL
  UNION ALL SELECT 'paymentattempt', 'id', 'varchar(191)', 'NO', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentattempt', 'orderId', 'varchar(191)', 'NO', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentattempt', 'paymentMethodId', 'varchar(191)', 'YES', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentattempt', 'methodCode', 'varchar(32)', 'NO', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentattempt', 'provider', 'varchar(32)', 'NO', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentattempt', 'checkoutLockUserId', 'varchar(191)', 'YES', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentattempt', 'merchantTransactionId', 'varchar(64)', 'NO', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentattempt', 'providerSessionKey', 'varchar(64)', 'YES', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentattempt', 'providerTransactionId', 'varchar(128)', 'YES', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentattempt', 'amount', 'decimal(10,2)', 'NO', NULL, NULL, NULL
  UNION ALL SELECT 'paymentattempt', 'currency', 'varchar(3)', 'NO', 'BDT', 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentattempt', 'status', 'enum(''created'',''pending'',''paid'',''failed'',''cancelled'')', 'NO', 'CREATED', 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentattempt', 'inventoryReserved', 'tinyint(1)', 'NO', '0', NULL, NULL
  UNION ALL SELECT 'paymentattempt', 'createdAt', 'datetime(3)', 'NO', 'CURRENT_TIMESTAMP(3)', NULL, NULL
  UNION ALL SELECT 'paymentattempt', 'updatedAt', 'datetime(3)', 'NO', NULL, NULL, NULL
  UNION ALL SELECT 'paymentevent', 'id', 'varchar(191)', 'NO', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentevent', 'orderId', 'varchar(191)', 'NO', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentevent', 'actorId', 'varchar(191)', 'YES', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentevent', 'status', 'enum(''pending'',''pending_verification'',''paid'',''failed'',''refunded'')', 'NO', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentevent', 'source', 'enum(''system'',''admin'',''gateway'')', 'NO', 'SYSTEM', 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentevent', 'note', 'text', 'YES', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentevent', 'externalReference', 'varchar(128)', 'YES', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'paymentevent', 'createdAt', 'datetime(3)', 'NO', 'CURRENT_TIMESTAMP(3)', NULL, NULL
) AS expected
LEFT JOIN information_schema.columns AS c
  ON c.table_schema = DATABASE()
 AND LOWER(c.table_name) = expected.table_name
 AND LOWER(c.column_name) = LOWER(expected.column_name)
ORDER BY expected.table_name, expected.column_name;

SELECT `code`,
       `type`,
       `requiresTransactionId`,
       COUNT(*) AS payment_method_rows,
       CASE
         WHEN `code` = 'COD' AND `type` = 'COD' AND `requiresTransactionId` = FALSE THEN 'PASS'
         WHEN `code` IN ('BKASH', 'NAGAD') AND `type` = 'MANUAL_WALLET' AND `requiresTransactionId` = TRUE THEN 'PASS'
         WHEN `code` = 'BANK' AND `type` = 'BANK_TRANSFER' AND `requiresTransactionId` = FALSE THEN 'PASS'
         WHEN `code` NOT IN ('COD', 'BKASH', 'NAGAD', 'BANK') THEN 'MANUAL REVIEW: unmapped code'
         ELSE 'FAIL: verified-code mapping mismatch'
       END AS mapping_status
FROM `paymentmethod`
GROUP BY `code`, `type`, `requiresTransactionId`
ORDER BY `code`;

SELECT expected.table_name,
       expected.column_name,
       expected.expected_type,
       COALESCE(c.column_type, 'FAIL: missing') AS actual_type,
       expected.expected_nullable,
       COALESCE(c.is_nullable, 'MISSING') AS actual_nullable,
       expected.expected_default,
       c.column_default AS actual_default,
       CASE
         WHEN c.column_name IS NULL THEN 'FAIL: missing'
         WHEN LOWER(c.column_type) <> expected.expected_type
           OR c.is_nullable <> expected.expected_nullable THEN 'FAIL: type/nullability mismatch'
         WHEN expected.expected_default IS NULL AND c.column_default IS NOT NULL THEN 'FAIL: unexpected default'
         WHEN expected.expected_default IS NOT NULL AND c.column_default IS NULL THEN 'FAIL: missing default'
         WHEN expected.expected_default IS NOT NULL
          AND LOWER(CAST(c.column_default AS CHAR)) <> LOWER(expected.expected_default)
          AND NOT (expected.expected_default = '0' AND CAST(c.column_default AS CHAR) IN ('0', 'FALSE')) THEN 'FAIL: default mismatch'
         ELSE 'PASS'
       END AS status
FROM (
  SELECT 'category' AS table_name, 'enableWeightVariants' AS column_name, 'tinyint(1)' AS expected_type, 'NO' AS expected_nullable, '0' AS expected_default
  UNION ALL SELECT 'productvariant', 'name', 'varchar(191)', 'YES', NULL
  UNION ALL SELECT 'productvariant', 'regularPrice', 'decimal(10,2)', 'YES', NULL
  UNION ALL SELECT 'productvariant', 'salePrice', 'decimal(10,2)', 'YES', NULL
  UNION ALL SELECT 'homepagesection', 'useManualProducts', 'tinyint(1)', 'NO', '0'
  UNION ALL SELECT 'paymentmethod', 'type', 'enum(''cod'',''bank_transfer'',''manual_wallet'',''gateway'')', 'NO', 'MANUAL_WALLET'
  UNION ALL SELECT 'paymentmethod', 'logoUrl', 'varchar(512)', 'YES', NULL
  UNION ALL SELECT 'paymentmethod', 'requiresTransactionId', 'tinyint(1)', 'NO', '0'
  UNION ALL SELECT 'paymentmethod', 'gatewayProvider', 'varchar(32)', 'YES', NULL
  UNION ALL SELECT 'paymentmethod', 'gatewayChannel', 'varchar(64)', 'YES', NULL
) AS expected
LEFT JOIN information_schema.columns AS c
  ON c.table_schema = DATABASE()
 AND LOWER(c.table_name) = LOWER(expected.table_name)
 AND LOWER(c.column_name) = LOWER(expected.column_name)
ORDER BY expected.table_name, expected.column_name;

SELECT expected.table_name,
       expected.index_name,
       expected.index_columns,
       IF(actual.index_name IS NULL, 'FAIL: missing or mismatched', 'PASS') AS status
FROM (
  SELECT 'homepagesectionproduct' AS table_name, 'PRIMARY' AS index_name, 'primary' AS index_kind, 'id' AS index_columns
  UNION ALL SELECT 'homepagesectionproduct', 'homepagesectionproduct_sectionId_productId_key', 'unique', 'sectionid,productid'
  UNION ALL SELECT 'homepagesectionproduct', 'homepagesectionproduct_sectionId_sortOrder_idx', 'index', 'sectionid,sortorder'
  UNION ALL SELECT 'homepagesectionproduct', 'homepagesectionproduct_productId_idx', 'index', 'productid'
  UNION ALL SELECT 'paymentattempt', 'PRIMARY', 'primary', 'id'
  UNION ALL SELECT 'paymentattempt', 'paymentattempt_merchantTransactionId_key', 'unique', 'merchanttransactionid'
  UNION ALL SELECT 'paymentattempt', 'paymentattempt_providerSessionKey_key', 'unique', 'providersessionkey'
  UNION ALL SELECT 'paymentattempt', 'paymentattempt_providerTransactionId_key', 'unique', 'providertransactionid'
  UNION ALL SELECT 'paymentattempt', 'paymentattempt_checkoutLockUserId_key', 'unique', 'checkoutlockuserid'
  UNION ALL SELECT 'paymentattempt', 'paymentattempt_orderId_status_idx', 'index', 'orderid,status'
  UNION ALL SELECT 'paymentattempt', 'paymentattempt_paymentMethodId_idx', 'index', 'paymentmethodid'
  UNION ALL SELECT 'paymentevent', 'PRIMARY', 'primary', 'id'
  UNION ALL SELECT 'paymentevent', 'paymentevent_orderId_createdAt_idx', 'index', 'orderid,createdat'
  UNION ALL SELECT 'paymentevent', 'paymentevent_actorId_createdAt_idx', 'index', 'actorid,createdat'
) AS expected
LEFT JOIN (
  SELECT table_name,
         index_name,
         CASE
           WHEN MAX(non_unique) = 0 AND index_name = 'PRIMARY' THEN 'primary'
           WHEN MAX(non_unique) = 0 THEN 'unique'
           ELSE 'index'
         END AS index_kind,
         LOWER(GROUP_CONCAT(column_name ORDER BY seq_in_index SEPARATOR ',')) AS index_columns,
         MAX(sub_part IS NOT NULL) AS has_prefix
  FROM information_schema.statistics
  WHERE table_schema = DATABASE()
    AND LOWER(table_name) IN ('homepagesectionproduct', 'paymentattempt', 'paymentevent')
  GROUP BY table_name, index_name
) AS actual
  ON LOWER(actual.table_name) = expected.table_name
 AND actual.index_name = expected.index_name
 AND actual.index_kind = expected.index_kind
 AND actual.index_columns = expected.index_columns
 AND actual.has_prefix = 0
ORDER BY expected.table_name, expected.index_kind, expected.index_columns;

SELECT expected.table_name,
       expected.column_name,
       COALESCE(c.column_type, 'FAIL: missing') AS actual_type,
       c.is_nullable,
       c.column_default,
       c.character_set_name,
       c.collation_name
FROM (
  SELECT 'category' AS table_name, 'enableWeightVariants' AS column_name
  UNION ALL SELECT 'productvariant', 'name'
  UNION ALL SELECT 'productvariant', 'regularPrice'
  UNION ALL SELECT 'productvariant', 'salePrice'
  UNION ALL SELECT 'homepagesection', 'useManualProducts'
  UNION ALL SELECT 'paymentmethod', 'type'
  UNION ALL SELECT 'paymentmethod', 'logoUrl'
  UNION ALL SELECT 'paymentmethod', 'requiresTransactionId'
  UNION ALL SELECT 'paymentmethod', 'gatewayProvider'
  UNION ALL SELECT 'paymentmethod', 'gatewayChannel'
) AS expected
LEFT JOIN information_schema.columns AS c
  ON c.table_schema = DATABASE()
 AND LOWER(c.table_name) = expected.table_name
 AND LOWER(c.column_name) = LOWER(expected.column_name)
ORDER BY expected.table_name, expected.column_name;

SELECT expected.table_name,
       expected.column_name,
       expected.expected_type,
       c.column_type AS actual_type,
       expected.expected_nullable,
       c.is_nullable AS actual_nullable,
       expected.expected_default,
       c.column_default AS actual_default,
       expected.expected_charset,
       c.character_set_name AS actual_charset,
       expected.expected_collation,
       c.collation_name AS actual_collation,
       CASE
         WHEN c.column_name IS NULL THEN 'FAIL: missing'
         WHEN LOWER(c.column_type) <> expected.expected_type
           OR c.is_nullable <> expected.expected_nullable THEN 'FAIL: type/nullability mismatch'
         WHEN expected.expected_default IS NULL AND c.column_default IS NOT NULL THEN 'FAIL: unexpected default'
         WHEN expected.expected_default IS NOT NULL AND c.column_default IS NULL THEN 'FAIL: missing default'
         WHEN expected.expected_default IS NOT NULL
          AND LOWER(CAST(c.column_default AS CHAR)) <> LOWER(expected.expected_default) THEN 'FAIL: default mismatch'
         WHEN expected.expected_charset IS NOT NULL
          AND (LOWER(c.character_set_name) <> expected.expected_charset
            OR LOWER(c.collation_name) <> expected.expected_collation) THEN 'FAIL: charset/collation mismatch'
         ELSE 'PASS'
       END AS status
FROM (
  SELECT 'product' AS table_name, 'categoryId' AS column_name, 'varchar(191)' AS expected_type, 'YES' AS expected_nullable, CAST(NULL AS CHAR) AS expected_default, 'utf8mb4' AS expected_charset, 'utf8mb4_unicode_ci' AS expected_collation
  UNION ALL SELECT 'brand', 'description', 'longtext', 'YES', NULL, 'utf8mb4', 'utf8mb4_unicode_ci'
  UNION ALL SELECT 'order', 'paymentStatus', 'enum(''pending'',''pending_verification'',''paid'',''failed'',''refunded'')', 'NO', 'PENDING', 'utf8mb4', 'utf8mb4_unicode_ci'
) AS expected
LEFT JOIN information_schema.columns AS c
  ON c.table_schema = DATABASE()
 AND LOWER(c.table_name) = expected.table_name
 AND LOWER(c.column_name) = LOWER(expected.column_name)
ORDER BY expected.table_name, expected.column_name;

SELECT `paymentStatus`, COUNT(*) AS row_count
FROM `order`
GROUP BY `paymentStatus`
ORDER BY `paymentStatus`;

SELECT 'Review(userId,productId) UNIQUE' AS expected_index,
       IF(COUNT(*) > 0, 'PASS', 'FAIL: missing') AS status
FROM (
  SELECT index_name
  FROM information_schema.statistics
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'review'
  GROUP BY index_name
  HAVING MAX(non_unique) = 0
     AND SUM(sub_part IS NOT NULL) = 0
     AND LOWER(GROUP_CONCAT(column_name ORDER BY seq_in_index SEPARATOR ',')) = 'userid,productid'
) AS matching_indexes;

SELECT expected.expected_index,
       IF(matching.index_name IS NULL, 'FAIL: missing', 'PASS') AS status
FROM (
  SELECT 'AdminActivity(createdAt)' AS expected_index, 'createdat' AS expected_column
  UNION ALL SELECT 'AdminActivity(entity)', 'entity'
) AS expected
LEFT JOIN (
  SELECT table_name, index_name,
         LOWER(GROUP_CONCAT(column_name ORDER BY seq_in_index SEPARATOR ',')) AS indexed_columns,
         MAX(sub_part IS NOT NULL) AS has_prefix
  FROM information_schema.statistics
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'adminactivity'
  GROUP BY table_name, index_name
) AS matching
  ON LOWER(matching.table_name) = 'adminactivity'
 AND matching.indexed_columns = expected.expected_column
 AND matching.has_prefix = 0;

SELECT 'mobileauthsession' AS preserved_table,
       IF(COUNT(*) > 0, 'PRESENT: left untouched', 'not present') AS status
FROM information_schema.tables
WHERE table_schema = DATABASE() AND LOWER(table_name) = 'mobileauthsession';

SELECT COUNT(*) AS physical_foreign_key_constraints
FROM information_schema.key_column_usage
WHERE table_schema = DATABASE()
  AND referenced_table_name IS NOT NULL;

SELECT COUNT(*) AS review_duplicate_key_groups
FROM (
  SELECT `userId`, `productId`
  FROM `review`
  GROUP BY `userId`, `productId`
  HAVING COUNT(*) > 1
) AS duplicate_review_keys;
