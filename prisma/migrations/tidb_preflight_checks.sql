-- READ-ONLY preflight for the standalone TiDB reconciliation script.
-- Run against prenaxo_restore2 before tidb_safe_reconciliation.sql.
-- This file performs no DDL or row writes.
-- Unknown PaymentMethod codes are also enforced as a script-wide gate by the
-- reconciliation file, even when type/requiresTransactionId already have values.

USE `prenaxo_restore2`;

SELECT
  DATABASE() AS selected_database,
  IF(DATABASE() = 'prenaxo_restore2', 'PASS', 'STOP: wrong database') AS target_check;

SELECT expected.table_name,
       IF(t.table_name IS NULL, 'MISSING', 'PRESENT') AS table_status
FROM (
  SELECT 'HomepageSectionProduct' AS table_name
  UNION ALL SELECT 'paymentattempt'
  UNION ALL SELECT 'paymentevent'
  UNION ALL SELECT 'mobileauthsession'
  UNION ALL SELECT 'category'
  UNION ALL SELECT 'productvariant'
  UNION ALL SELECT 'homepagesection'
  UNION ALL SELECT 'paymentmethod'
  UNION ALL SELECT 'product'
  UNION ALL SELECT 'brand'
  UNION ALL SELECT 'order'
  UNION ALL SELECT 'review'
  UNION ALL SELECT 'adminactivity'
  UNION ALL SELECT '_prisma_migrations'
) AS expected
LEFT JOIN information_schema.tables AS t
  ON t.table_schema = DATABASE()
 AND LOWER(t.table_name) = LOWER(expected.table_name)
ORDER BY expected.table_name;

-- Complete partial-table inventory for the three new models.
SELECT expected.table_name,
       expected.column_name,
       IF(c.column_name IS NULL, 'MISSING', 'PRESENT') AS column_status,
       c.column_type,
       c.is_nullable,
       c.column_default
FROM (
  SELECT 'homepagesectionproduct' AS table_name, 'id' AS column_name
  UNION ALL SELECT 'homepagesectionproduct', 'sectionId'
  UNION ALL SELECT 'homepagesectionproduct', 'productId'
  UNION ALL SELECT 'homepagesectionproduct', 'sortOrder'
  UNION ALL SELECT 'paymentattempt', 'id'
  UNION ALL SELECT 'paymentattempt', 'orderId'
  UNION ALL SELECT 'paymentattempt', 'paymentMethodId'
  UNION ALL SELECT 'paymentattempt', 'methodCode'
  UNION ALL SELECT 'paymentattempt', 'provider'
  UNION ALL SELECT 'paymentattempt', 'checkoutLockUserId'
  UNION ALL SELECT 'paymentattempt', 'merchantTransactionId'
  UNION ALL SELECT 'paymentattempt', 'providerSessionKey'
  UNION ALL SELECT 'paymentattempt', 'providerTransactionId'
  UNION ALL SELECT 'paymentattempt', 'amount'
  UNION ALL SELECT 'paymentattempt', 'currency'
  UNION ALL SELECT 'paymentattempt', 'status'
  UNION ALL SELECT 'paymentattempt', 'inventoryReserved'
  UNION ALL SELECT 'paymentattempt', 'createdAt'
  UNION ALL SELECT 'paymentattempt', 'updatedAt'
  UNION ALL SELECT 'paymentevent', 'id'
  UNION ALL SELECT 'paymentevent', 'orderId'
  UNION ALL SELECT 'paymentevent', 'actorId'
  UNION ALL SELECT 'paymentevent', 'status'
  UNION ALL SELECT 'paymentevent', 'source'
  UNION ALL SELECT 'paymentevent', 'note'
  UNION ALL SELECT 'paymentevent', 'externalReference'
  UNION ALL SELECT 'paymentevent', 'createdAt'
) AS expected
LEFT JOIN information_schema.columns AS c
  ON c.table_schema = DATABASE()
 AND LOWER(c.table_name) = expected.table_name
 AND LOWER(c.column_name) = LOWER(expected.column_name)
ORDER BY expected.table_name, expected.column_name;

SELECT expected.table_name,
       expected.index_name,
       expected.index_kind,
       expected.index_columns,
       IF(actual.index_name IS NULL, 'MISSING OR MISMATCHED', 'PRESENT') AS index_status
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
           WHEN index_name = 'PRIMARY' AND MAX(non_unique) = 0 THEN 'primary'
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
ORDER BY expected.table_name, expected.index_name;

SELECT expected.table_name,
       expected.column_name,
       COALESCE(c.column_type, 'MISSING') AS actual_type,
       COALESCE(c.is_nullable, '-') AS is_nullable,
       COALESCE(CAST(c.column_default AS CHAR), 'NULL') AS column_default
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
 AND LOWER(c.table_name) = LOWER(expected.table_name)
 AND LOWER(c.column_name) = LOWER(expected.column_name)
ORDER BY expected.table_name, expected.column_name;

SELECT table_name,
       column_name,
       column_type,
       is_nullable,
       column_default,
       character_set_name,
       collation_name,
       character_maximum_length
FROM information_schema.columns
WHERE table_schema = DATABASE()
  AND (
    (LOWER(table_name) = 'product' AND LOWER(column_name) = 'categoryid')
    OR (LOWER(table_name) = 'brand' AND LOWER(column_name) = 'description')
    OR (LOWER(table_name) = 'order' AND LOWER(column_name) = 'paymentstatus')
  )
ORDER BY table_name, column_name;

SET @product_category_ready = (
  SELECT COUNT(*) = 1 FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'product'
    AND LOWER(column_name) = 'categoryid'
);
SET @ddl = IF(
  @product_category_ready,
  'SELECT COALESCE(MAX(CHAR_LENGTH(`categoryId`)), 0) AS product_category_id_max_chars,
          SUM(`categoryId` IS NULL) AS product_category_id_null_rows FROM `product`',
  'SELECT NULL AS product_category_id_max_chars, NULL AS product_category_id_null_rows'
);
PREPARE tidb_preflight_stmt FROM @ddl;
EXECUTE tidb_preflight_stmt;
DEALLOCATE PREPARE tidb_preflight_stmt;

SET @brand_description_ready = (
  SELECT COUNT(*) = 1 FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'brand'
    AND LOWER(column_name) = 'description'
);
SET @ddl = IF(
  @brand_description_ready,
  'SELECT COALESCE(MAX(CHAR_LENGTH(`description`)), 0) AS brand_description_max_chars,
          COALESCE(MAX(LENGTH(`description`)), 0) AS brand_description_max_bytes FROM `brand`',
  'SELECT NULL AS brand_description_max_chars, NULL AS brand_description_max_bytes'
);
PREPARE tidb_preflight_stmt FROM @ddl;
EXECUTE tidb_preflight_stmt;
DEALLOCATE PREPARE tidb_preflight_stmt;

SET @order_payment_status_ready = (
  SELECT COUNT(*) = 1 FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'order'
    AND LOWER(column_name) = 'paymentstatus'
);
SET @ddl = IF(
  @order_payment_status_ready,
  'SELECT `paymentStatus`, COUNT(*) AS row_count FROM `order`
   GROUP BY `paymentStatus` ORDER BY `paymentStatus`',
  'SELECT ''BLOCKED: order.paymentStatus table/column is missing'' AS status'
);
PREPARE tidb_preflight_stmt FROM @ddl;
EXECUTE tidb_preflight_stmt;
DEALLOCATE PREPARE tidb_preflight_stmt;

SET @paymentmethod_code_ready = (
  SELECT COUNT(*) = 1 FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentmethod'
    AND LOWER(column_name) = 'code'
);
SET @ddl = IF(
  @paymentmethod_code_ready,
  'SELECT `code`, COUNT(*) AS payment_method_rows FROM `paymentmethod`
   GROUP BY `code` ORDER BY `code`',
  'SELECT NULL AS code, 0 AS payment_method_rows WHERE 1 = 0'
);
PREPARE tidb_preflight_stmt FROM @ddl;
EXECUTE tidb_preflight_stmt;
DEALLOCATE PREPARE tidb_preflight_stmt;

-- Codes outside the verified application mappings require manual resolution;
-- they must not be assigned a guessed type or transaction-ID policy.
SET @ddl = IF(
  @paymentmethod_code_ready,
  'SELECT `code`, COUNT(*) AS unmapped_payment_method_rows
   FROM `paymentmethod`
   WHERE `code` IS NULL OR BINARY `code` NOT IN (''COD'', ''BKASH'', ''NAGAD'', ''BANK'')
   GROUP BY `code` ORDER BY `code`',
  'SELECT ''BLOCKED: paymentmethod.code table/column is missing'' AS status'
);
PREPARE tidb_preflight_stmt FROM @ddl;
EXECUTE tidb_preflight_stmt;
DEALLOCATE PREPARE tidb_preflight_stmt;

SET @ddl = IF(
  @paymentmethod_code_ready,
  'SELECT IF(
     EXISTS (SELECT 1 FROM `paymentmethod`
             WHERE `code` IS NULL OR BINARY `code` NOT IN (''COD'', ''BKASH'', ''NAGAD'', ''BANK'')),
     ''BLOCKED: reconciliation will not run any DDL or DML'',
     ''PASS: all PaymentMethod codes are in the verified allowlist''
   ) AS payment_method_gate',
  'SELECT ''BLOCKED: paymentmethod.code table/column is missing'' AS payment_method_gate'
);
PREPARE tidb_preflight_stmt FROM @ddl;
EXECUTE tidb_preflight_stmt;
DEALLOCATE PREPARE tidb_preflight_stmt;

SET @ddl = IF(
  @paymentmethod_code_ready,
  'SELECT `code`, COUNT(*) AS verified_payment_method_code_rows
   FROM `paymentmethod`
   WHERE BINARY `code` IN (''COD'', ''BKASH'', ''NAGAD'', ''BANK'')
   GROUP BY `code` ORDER BY `code`',
  'SELECT NULL AS code, 0 AS verified_payment_method_code_rows WHERE 1 = 0'
);
PREPARE tidb_preflight_stmt FROM @ddl;
EXECUTE tidb_preflight_stmt;
DEALLOCATE PREPARE tidb_preflight_stmt;

-- Duplicate checks needed before adding missing unique indexes to partial
-- versions of these tables. Run only when the relevant table/columns exist.
SET @hsp_ready = (
  SELECT COUNT(*) = 2 FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'homepagesectionproduct'
    AND LOWER(column_name) IN ('sectionid', 'productid')
);
SET @ddl = IF(@hsp_ready, 'SELECT COUNT(*) AS duplicate_section_product_groups FROM (SELECT 1 FROM `homepagesectionproduct` GROUP BY `sectionId`, `productId` HAVING COUNT(*) > 1) AS duplicates_found', 'SELECT ''SKIP: HomepageSectionProduct unique-key columns are not both present'' AS duplicate_check');
PREPARE tidb_preflight_stmt FROM @ddl;
EXECUTE tidb_preflight_stmt;
DEALLOCATE PREPARE tidb_preflight_stmt;

SET @pa_ready = (
  SELECT COUNT(*) = 1 FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt'
    AND LOWER(column_name) = 'merchanttransactionid'
);
SET @ddl = IF(@pa_ready, 'SELECT COUNT(*) AS duplicate_merchant_transaction_groups FROM (SELECT 1 FROM `paymentattempt` WHERE `merchantTransactionId` IS NOT NULL GROUP BY `merchantTransactionId` HAVING COUNT(*) > 1) AS duplicates_found', 'SELECT ''SKIP: PaymentAttempt merchantTransactionId is missing'' AS duplicate_check');
PREPARE tidb_preflight_stmt FROM @ddl;
EXECUTE tidb_preflight_stmt;
DEALLOCATE PREPARE tidb_preflight_stmt;

SET @pa_ready = (
  SELECT COUNT(*) = 1 FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt'
    AND LOWER(column_name) = 'providersessionkey'
);
SET @ddl = IF(@pa_ready, 'SELECT COUNT(*) AS duplicate_provider_session_groups FROM (SELECT 1 FROM `paymentattempt` WHERE `providerSessionKey` IS NOT NULL GROUP BY `providerSessionKey` HAVING COUNT(*) > 1) AS duplicates_found', 'SELECT ''SKIP: PaymentAttempt providerSessionKey is missing'' AS duplicate_check');
PREPARE tidb_preflight_stmt FROM @ddl;
EXECUTE tidb_preflight_stmt;
DEALLOCATE PREPARE tidb_preflight_stmt;

SET @pa_ready = (
  SELECT COUNT(*) = 1 FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt'
    AND LOWER(column_name) = 'providertransactionid'
);
SET @ddl = IF(@pa_ready, 'SELECT COUNT(*) AS duplicate_provider_transaction_groups FROM (SELECT 1 FROM `paymentattempt` WHERE `providerTransactionId` IS NOT NULL GROUP BY `providerTransactionId` HAVING COUNT(*) > 1) AS duplicates_found', 'SELECT ''SKIP: PaymentAttempt providerTransactionId is missing'' AS duplicate_check');
PREPARE tidb_preflight_stmt FROM @ddl;
EXECUTE tidb_preflight_stmt;
DEALLOCATE PREPARE tidb_preflight_stmt;

SET @pa_ready = (
  SELECT COUNT(*) = 1 FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt'
    AND LOWER(column_name) = 'checkoutlockuserid'
);
SET @ddl = IF(@pa_ready, 'SELECT COUNT(*) AS duplicate_checkout_lock_user_groups FROM (SELECT 1 FROM `paymentattempt` WHERE `checkoutLockUserId` IS NOT NULL GROUP BY `checkoutLockUserId` HAVING COUNT(*) > 1) AS duplicates_found', 'SELECT ''SKIP: PaymentAttempt checkoutLockUserId is missing'' AS duplicate_check');
PREPARE tidb_preflight_stmt FROM @ddl;
EXECUTE tidb_preflight_stmt;
DEALLOCATE PREPARE tidb_preflight_stmt;

SET @review_key_ready = (
  SELECT COUNT(*) = 2 FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'review'
    AND LOWER(column_name) IN ('userid', 'productid')
);
SET @ddl = IF(
  @review_key_ready,
  'SELECT COUNT(*) AS review_duplicate_key_groups
   FROM (
     SELECT `userId`, `productId` FROM `review`
     GROUP BY `userId`, `productId` HAVING COUNT(*) > 1
   ) AS duplicate_review_keys',
  'SELECT ''BLOCKED: Review(userId,productId) duplicate check requires missing table/columns'' AS status'
);
PREPARE tidb_preflight_stmt FROM @ddl;
EXECUTE tidb_preflight_stmt;
DEALLOCATE PREPARE tidb_preflight_stmt;

SELECT s.table_name,
       s.index_name,
       s.non_unique,
       GROUP_CONCAT(s.column_name ORDER BY s.seq_in_index SEPARATOR ',') AS indexed_columns
FROM information_schema.statistics AS s
WHERE s.table_schema = DATABASE()
  AND LOWER(s.table_name) IN ('review', 'adminactivity')
GROUP BY s.table_name, s.index_name, s.non_unique
ORDER BY s.table_name, s.index_name;

-- A separate migration marker is not proof of actual DDL state; compare both.
SET @migration_table_ready = (
  SELECT COUNT(*) = 3 FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = '_prisma_migrations'
    AND LOWER(column_name) IN ('migration_name', 'finished_at', 'rolled_back_at')
);
SET @ddl = IF(
  @migration_table_ready,
  'SELECT migration_name, finished_at, rolled_back_at FROM `_prisma_migrations`
   WHERE migration_name IN (
     ''20261002000000_payment_system_additive'',
     ''20261004000000_homepage_section_category_index'',
     ''20261004120000_brand_description_longtext'',
     ''20261006000000_optional_product_category'',
     ''20261012000000_add_weight_variants'',
     ''20261013150000_homepage_manual_products''
   ) ORDER BY migration_name',
  'SELECT ''BLOCKED: _prisma_migrations table/columns are missing'' AS status'
);
PREPARE tidb_preflight_stmt FROM @ddl;
EXECUTE tidb_preflight_stmt;
DEALLOCATE PREPARE tidb_preflight_stmt;
