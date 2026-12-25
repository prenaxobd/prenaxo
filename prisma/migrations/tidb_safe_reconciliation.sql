-- MANUAL, DATA-PRESERVING reconciliation for TiDB Cloud.
-- Target: prenaxo_restore2. Review and run tidb_preflight_checks.sql first.
-- This is a standalone SQL script, not a Prisma Migrate migration directory.
-- Every DDL operation is guarded by information_schema checks.
-- No DROP, TRUNCATE, DELETE, REPLACE, or INSERT is performed.
-- PaymentMethod backfills are limited to columns created by this execution.
-- Populated tables are not given newly added defaulted reconciliation columns.
-- relationMode = "prisma" is preserved: no physical foreign keys are added.
-- Existing partial tables receive only missing columns and indexes. Required
-- columns without defaults are added only when the table is empty; otherwise
-- they are reported as blocked for explicit manual resolution.
-- If an existing object has an unexpected definition, use postflight to identify it.

USE `prenaxo_restore2`;

-- A missing paymentmethod table or any unrecognized code blocks every prepared
-- DDL/DML statement below. Unknown-code rows are never classified automatically.
SET @paymentmethod_table_exists = (
  SELECT COUNT(*) FROM information_schema.tables
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentmethod'
);
SET @paymentmethod_code_exists = (
  SELECT COUNT(*) FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentmethod'
    AND LOWER(column_name) = 'code'
);
SET @unmapped_paymentmethod_rows = 1;
SET @ddl = IF(
  @paymentmethod_table_exists = 1 AND @paymentmethod_code_exists = 1,
  'SELECT COUNT(*) INTO @unmapped_paymentmethod_rows FROM `paymentmethod`
   WHERE `code` IS NULL OR BINARY `code` NOT IN (''COD'', ''BKASH'', ''NAGAD'', ''BANK'')',
  'SELECT 1 INTO @unmapped_paymentmethod_rows'
);
PREPARE tidb_reconciliation_gate_stmt FROM @ddl;
EXECUTE tidb_reconciliation_gate_stmt;
DEALLOCATE PREPARE tidb_reconciliation_gate_stmt;
SET @reconciliation_blocked = IF(
  @paymentmethod_table_exists = 0 OR @paymentmethod_code_exists = 0
    OR @unmapped_paymentmethod_rows > 0,
  1,
  0
);
SET @reconciliation_skipped = 0;
SELECT IF(
  @reconciliation_blocked = 1,
  CONCAT('BLOCKED: unmapped PaymentMethod code(s), or missing paymentmethod/code column; rows=', @unmapped_paymentmethod_rows, '. No reconciliation DDL/DML will run.'),
  'PASS: all PaymentMethod codes are in the verified allowlist'
) AS reconciliation_gate;

SELECT DATABASE() AS selected_database,
       IF(DATABASE() = 'prenaxo_restore2', 'PASS', 'STOP: wrong database') AS target_check;

-- Create only missing tables. New tables include their Prisma indexes.
-- HomepageSectionProduct intentionally has no physical FK constraints because
-- the current Prisma datasource uses relationMode = "prisma".

SET @table_exists = (
  SELECT COUNT(*) FROM information_schema.tables
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'homepagesectionproduct'
);
SET @ddl = IF(
  @table_exists = 0,
  'CREATE TABLE `homepagesectionproduct` (
    `id` VARCHAR(191) NOT NULL,
    `sectionId` VARCHAR(191) NOT NULL,
    `productId` VARCHAR(191) NOT NULL,
    `sortOrder` INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE INDEX `homepagesectionproduct_sectionId_productId_key` (`sectionId`, `productId`),
    INDEX `homepagesectionproduct_sectionId_sortOrder_idx` (`sectionId`, `sortOrder`),
    INDEX `homepagesectionproduct_productId_idx` (`productId`)
  ) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci',
  'SELECT ''EXISTS: homepagesectionproduct; missing columns/indexes will be checked'' AS status'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

SET @table_exists = (
  SELECT COUNT(*) FROM information_schema.tables
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt'
);
SET @ddl = IF(
  @table_exists = 0,
  'CREATE TABLE `paymentattempt` (
    `id` VARCHAR(191) NOT NULL,
    `orderId` VARCHAR(191) NOT NULL,
    `paymentMethodId` VARCHAR(191) NULL,
    `methodCode` VARCHAR(32) NOT NULL,
    `provider` VARCHAR(32) NOT NULL,
    `checkoutLockUserId` VARCHAR(191) NULL,
    `merchantTransactionId` VARCHAR(64) NOT NULL,
    `providerSessionKey` VARCHAR(64) NULL,
    `providerTransactionId` VARCHAR(128) NULL,
    `amount` DECIMAL(10, 2) NOT NULL,
    `currency` VARCHAR(3) NOT NULL DEFAULT ''BDT'',
    `status` ENUM(''CREATED'', ''PENDING'', ''PAID'', ''FAILED'', ''CANCELLED'') NOT NULL DEFAULT ''CREATED'',
    `inventoryReserved` BOOLEAN NOT NULL DEFAULT FALSE,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,
    UNIQUE INDEX `paymentattempt_merchantTransactionId_key` (`merchantTransactionId`),
    UNIQUE INDEX `paymentattempt_providerSessionKey_key` (`providerSessionKey`),
    UNIQUE INDEX `paymentattempt_providerTransactionId_key` (`providerTransactionId`),
    UNIQUE INDEX `paymentattempt_checkoutLockUserId_key` (`checkoutLockUserId`),
    INDEX `paymentattempt_orderId_status_idx` (`orderId`, `status`),
    INDEX `paymentattempt_paymentMethodId_idx` (`paymentMethodId`),
    PRIMARY KEY (`id`)
  ) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci',
  'SELECT ''EXISTS: paymentattempt; missing columns/indexes will be checked'' AS status'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

SET @table_exists = (
  SELECT COUNT(*) FROM information_schema.tables
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentevent'
);
SET @ddl = IF(
  @table_exists = 0,
  'CREATE TABLE `paymentevent` (
    `id` VARCHAR(191) NOT NULL,
    `orderId` VARCHAR(191) NOT NULL,
    `actorId` VARCHAR(191) NULL,
    `status` ENUM(''PENDING'', ''PENDING_VERIFICATION'', ''PAID'', ''FAILED'', ''REFUNDED'') NOT NULL,
    `source` ENUM(''SYSTEM'', ''ADMIN'', ''GATEWAY'') NOT NULL DEFAULT ''SYSTEM'',
    `note` TEXT NULL,
    `externalReference` VARCHAR(128) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    INDEX `paymentevent_orderId_createdAt_idx` (`orderId`, `createdAt`),
    INDEX `paymentevent_actorId_createdAt_idx` (`actorId`, `createdAt`),
    PRIMARY KEY (`id`)
  ) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci',
  'SELECT ''EXISTS: paymentevent; missing columns/indexes will be checked'' AS status'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

-- Complete partial versions of the three new tables. Existing rows are not
-- rewritten. A required field without a safe default is added only if empty.
SET @hsp_rows = 0;
SET @ddl = 'SELECT COUNT(*) INTO @hsp_rows FROM `homepagesectionproduct`';
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'homepagesectionproduct' AND LOWER(column_name) = 'id');
SET @ddl = IF(@column_exists = 0 AND @hsp_rows = 0, 'ALTER TABLE `homepagesectionproduct` ADD COLUMN `id` VARCHAR(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL', IF(@column_exists = 0, 'SELECT ''BLOCKED: homepagesectionproduct.id missing on a non-empty table'' AS status', 'SELECT ''SKIP: homepagesectionproduct.id exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'homepagesectionproduct' AND LOWER(column_name) = 'sectionid');
SET @ddl = IF(@column_exists = 0 AND @hsp_rows = 0, 'ALTER TABLE `homepagesectionproduct` ADD COLUMN `sectionId` VARCHAR(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL', IF(@column_exists = 0, 'SELECT ''BLOCKED: homepagesectionproduct.sectionId missing on a non-empty table'' AS status', 'SELECT ''SKIP: homepagesectionproduct.sectionId exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'homepagesectionproduct' AND LOWER(column_name) = 'productid');
SET @ddl = IF(@column_exists = 0 AND @hsp_rows = 0, 'ALTER TABLE `homepagesectionproduct` ADD COLUMN `productId` VARCHAR(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL', IF(@column_exists = 0, 'SELECT ''BLOCKED: homepagesectionproduct.productId missing on a non-empty table'' AS status', 'SELECT ''SKIP: homepagesectionproduct.productId exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'homepagesectionproduct' AND LOWER(column_name) = 'sortorder');
SET @ddl = IF(@column_exists = 0 AND @hsp_rows = 0, 'ALTER TABLE `homepagesectionproduct` ADD COLUMN `sortOrder` INTEGER NOT NULL DEFAULT 0', IF(@column_exists = 0, 'SELECT ''BLOCKED: homepagesectionproduct.sortOrder default would be applied to existing rows'' AS status', 'SELECT ''SKIP: homepagesectionproduct.sortOrder exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;

SET @pa_rows = 0;
SET @ddl = 'SELECT COUNT(*) INTO @pa_rows FROM `paymentattempt`';
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'id');
SET @ddl = IF(@column_exists = 0 AND @pa_rows = 0, 'ALTER TABLE `paymentattempt` ADD COLUMN `id` VARCHAR(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL', IF(@column_exists = 0, 'SELECT ''BLOCKED: paymentattempt.id missing on a non-empty table'' AS status', 'SELECT ''SKIP: paymentattempt.id exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'orderid');
SET @ddl = IF(@column_exists = 0 AND @pa_rows = 0, 'ALTER TABLE `paymentattempt` ADD COLUMN `orderId` VARCHAR(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL', IF(@column_exists = 0, 'SELECT ''BLOCKED: paymentattempt.orderId missing on a non-empty table'' AS status', 'SELECT ''SKIP: paymentattempt.orderId exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'paymentmethodid');
SET @ddl = IF(@column_exists = 0, 'ALTER TABLE `paymentattempt` ADD COLUMN `paymentMethodId` VARCHAR(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL', 'SELECT ''SKIP: paymentattempt.paymentMethodId exists'' AS status');
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'methodcode');
SET @ddl = IF(@column_exists = 0 AND @pa_rows = 0, 'ALTER TABLE `paymentattempt` ADD COLUMN `methodCode` VARCHAR(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL', IF(@column_exists = 0, 'SELECT ''BLOCKED: paymentattempt.methodCode missing on a non-empty table'' AS status', 'SELECT ''SKIP: paymentattempt.methodCode exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'provider');
SET @ddl = IF(@column_exists = 0 AND @pa_rows = 0, 'ALTER TABLE `paymentattempt` ADD COLUMN `provider` VARCHAR(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL', IF(@column_exists = 0, 'SELECT ''BLOCKED: paymentattempt.provider missing on a non-empty table'' AS status', 'SELECT ''SKIP: paymentattempt.provider exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'checkoutlockuserid');
SET @ddl = IF(@column_exists = 0, 'ALTER TABLE `paymentattempt` ADD COLUMN `checkoutLockUserId` VARCHAR(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL', 'SELECT ''SKIP: paymentattempt.checkoutLockUserId exists'' AS status');
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'merchanttransactionid');
SET @ddl = IF(@column_exists = 0 AND @pa_rows = 0, 'ALTER TABLE `paymentattempt` ADD COLUMN `merchantTransactionId` VARCHAR(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL', IF(@column_exists = 0, 'SELECT ''BLOCKED: paymentattempt.merchantTransactionId missing on a non-empty table'' AS status', 'SELECT ''SKIP: paymentattempt.merchantTransactionId exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'providersessionkey');
SET @ddl = IF(@column_exists = 0, 'ALTER TABLE `paymentattempt` ADD COLUMN `providerSessionKey` VARCHAR(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL', 'SELECT ''SKIP: paymentattempt.providerSessionKey exists'' AS status');
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'providertransactionid');
SET @ddl = IF(@column_exists = 0, 'ALTER TABLE `paymentattempt` ADD COLUMN `providerTransactionId` VARCHAR(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL', 'SELECT ''SKIP: paymentattempt.providerTransactionId exists'' AS status');
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'amount');
SET @ddl = IF(@column_exists = 0 AND @pa_rows = 0, 'ALTER TABLE `paymentattempt` ADD COLUMN `amount` DECIMAL(10,2) NOT NULL', IF(@column_exists = 0, 'SELECT ''BLOCKED: paymentattempt.amount missing on a non-empty table'' AS status', 'SELECT ''SKIP: paymentattempt.amount exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'currency');
SET @ddl = IF(@column_exists = 0 AND @pa_rows = 0, 'ALTER TABLE `paymentattempt` ADD COLUMN `currency` VARCHAR(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT ''BDT''', IF(@column_exists = 0, 'SELECT ''BLOCKED: paymentattempt.currency default would be applied to existing rows'' AS status', 'SELECT ''SKIP: paymentattempt.currency exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'status');
SET @ddl = IF(@column_exists = 0 AND @pa_rows = 0, 'ALTER TABLE `paymentattempt` ADD COLUMN `status` ENUM(''CREATED'', ''PENDING'', ''PAID'', ''FAILED'', ''CANCELLED'') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT ''CREATED''', IF(@column_exists = 0, 'SELECT ''BLOCKED: paymentattempt.status default would be applied to existing rows'' AS status', 'SELECT ''SKIP: paymentattempt.status exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'inventoryreserved');
SET @ddl = IF(@column_exists = 0 AND @pa_rows = 0, 'ALTER TABLE `paymentattempt` ADD COLUMN `inventoryReserved` BOOLEAN NOT NULL DEFAULT FALSE', IF(@column_exists = 0, 'SELECT ''BLOCKED: paymentattempt.inventoryReserved default would be applied to existing rows'' AS status', 'SELECT ''SKIP: paymentattempt.inventoryReserved exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'createdat');
SET @ddl = IF(@column_exists = 0 AND @pa_rows = 0, 'ALTER TABLE `paymentattempt` ADD COLUMN `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)', IF(@column_exists = 0, 'SELECT ''BLOCKED: paymentattempt.createdAt default would be applied to existing rows'' AS status', 'SELECT ''SKIP: paymentattempt.createdAt exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'updatedat');
SET @ddl = IF(@column_exists = 0 AND @pa_rows = 0, 'ALTER TABLE `paymentattempt` ADD COLUMN `updatedAt` DATETIME(3) NOT NULL', IF(@column_exists = 0, 'SELECT ''BLOCKED: paymentattempt.updatedAt missing on a non-empty table'' AS status', 'SELECT ''SKIP: paymentattempt.updatedAt exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;

SET @pe_rows = 0;
SET @ddl = 'SELECT COUNT(*) INTO @pe_rows FROM `paymentevent`';
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentevent' AND LOWER(column_name) = 'id');
SET @ddl = IF(@column_exists = 0 AND @pe_rows = 0, 'ALTER TABLE `paymentevent` ADD COLUMN `id` VARCHAR(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL', IF(@column_exists = 0, 'SELECT ''BLOCKED: paymentevent.id missing on a non-empty table'' AS status', 'SELECT ''SKIP: paymentevent.id exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentevent' AND LOWER(column_name) = 'orderid');
SET @ddl = IF(@column_exists = 0 AND @pe_rows = 0, 'ALTER TABLE `paymentevent` ADD COLUMN `orderId` VARCHAR(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL', IF(@column_exists = 0, 'SELECT ''BLOCKED: paymentevent.orderId missing on a non-empty table'' AS status', 'SELECT ''SKIP: paymentevent.orderId exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentevent' AND LOWER(column_name) = 'actorid');
SET @ddl = IF(@column_exists = 0, 'ALTER TABLE `paymentevent` ADD COLUMN `actorId` VARCHAR(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL', 'SELECT ''SKIP: paymentevent.actorId exists'' AS status');
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentevent' AND LOWER(column_name) = 'status');
SET @ddl = IF(@column_exists = 0 AND @pe_rows = 0, 'ALTER TABLE `paymentevent` ADD COLUMN `status` ENUM(''PENDING'', ''PENDING_VERIFICATION'', ''PAID'', ''FAILED'', ''REFUNDED'') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL', IF(@column_exists = 0, 'SELECT ''BLOCKED: paymentevent.status missing on a non-empty table'' AS status', 'SELECT ''SKIP: paymentevent.status exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentevent' AND LOWER(column_name) = 'source');
SET @ddl = IF(@column_exists = 0 AND @pe_rows = 0, 'ALTER TABLE `paymentevent` ADD COLUMN `source` ENUM(''SYSTEM'', ''ADMIN'', ''GATEWAY'') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT ''SYSTEM''', IF(@column_exists = 0, 'SELECT ''BLOCKED: paymentevent.source default would be applied to existing rows'' AS status', 'SELECT ''SKIP: paymentevent.source exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentevent' AND LOWER(column_name) = 'note');
SET @ddl = IF(@column_exists = 0, 'ALTER TABLE `paymentevent` ADD COLUMN `note` TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL', 'SELECT ''SKIP: paymentevent.note exists'' AS status');
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentevent' AND LOWER(column_name) = 'externalreference');
SET @ddl = IF(@column_exists = 0, 'ALTER TABLE `paymentevent` ADD COLUMN `externalReference` VARCHAR(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL', 'SELECT ''SKIP: paymentevent.externalReference exists'' AS status');
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentevent' AND LOWER(column_name) = 'createdat');
SET @ddl = IF(@column_exists = 0 AND @pe_rows = 0, 'ALTER TABLE `paymentevent` ADD COLUMN `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)', IF(@column_exists = 0, 'SELECT ''BLOCKED: paymentevent.createdAt default would be applied to existing rows'' AS status', 'SELECT ''SKIP: paymentevent.createdAt exists'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;

-- Add missing indexes to partial tables. Unique indexes are added only after
-- duplicate groups and index-name conflicts have been ruled out.
SET @hsp_has_id = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'homepagesectionproduct' AND LOWER(column_name) = 'id');
SET @hsp_bad_ids = -1;
SET @ddl = IF(@hsp_has_id = 1, 'SELECT COUNT(*) INTO @hsp_bad_ids FROM (SELECT `id` FROM `homepagesectionproduct` GROUP BY `id` HAVING `id` IS NULL OR COUNT(*) > 1) AS bad_ids', 'SELECT -1 INTO @hsp_bad_ids');
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @hsp_primary_exists = (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND LOWER(table_name) = 'homepagesectionproduct' AND index_name = 'PRIMARY');
SET @ddl = IF(@hsp_primary_exists > 0, 'SELECT ''SKIP: homepagesectionproduct primary key exists'' AS status', IF(@hsp_has_id = 1 AND @hsp_bad_ids = 0, 'ALTER TABLE `homepagesectionproduct` ADD PRIMARY KEY (`id`)', 'SELECT ''BLOCKED: homepagesectionproduct primary key requires a present, unique, non-NULL id'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;

SET @hsp_pair_columns = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'homepagesectionproduct' AND LOWER(column_name) IN ('sectionid', 'productid'));
SET @hsp_pair_duplicates = -1;
SET @ddl = IF(@hsp_pair_columns = 2, 'SELECT COUNT(*) INTO @hsp_pair_duplicates FROM (SELECT 1 FROM `homepagesectionproduct` GROUP BY `sectionId`, `productId` HAVING COUNT(*) > 1) AS duplicate_pairs', 'SELECT -1 INTO @hsp_pair_duplicates');
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @hsp_pair_index = (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND LOWER(table_name) = 'homepagesectionproduct' AND index_name = 'homepagesectionproduct_sectionId_productId_key');
SET @ddl = IF(@hsp_pair_index > 0, 'SELECT ''SKIP: HomepageSectionProduct unique index name exists; verify postflight'' AS status', IF(@hsp_pair_columns = 2 AND @hsp_pair_duplicates = 0, 'CREATE UNIQUE INDEX `homepagesectionproduct_sectionId_productId_key` ON `homepagesectionproduct` (`sectionId`, `productId`)', 'SELECT ''BLOCKED: HomepageSectionProduct unique index needs columns and duplicate review'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;

SET @hsp_section_index = (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND LOWER(table_name) = 'homepagesectionproduct' AND index_name = 'homepagesectionproduct_sectionId_sortOrder_idx');
SET @hsp_section_columns = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'homepagesectionproduct' AND LOWER(column_name) IN ('sectionid', 'sortorder'));
SET @ddl = IF(@hsp_section_index > 0, 'SELECT ''SKIP: HomepageSectionProduct section/order index name exists; verify postflight'' AS status', IF(@hsp_section_columns = 2, 'CREATE INDEX `homepagesectionproduct_sectionId_sortOrder_idx` ON `homepagesectionproduct` (`sectionId`, `sortOrder`)', 'SELECT ''BLOCKED: HomepageSectionProduct section/order index columns missing'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @hsp_product_index = (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND LOWER(table_name) = 'homepagesectionproduct' AND index_name = 'homepagesectionproduct_productId_idx');
SET @hsp_product_column = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'homepagesectionproduct' AND LOWER(column_name) = 'productid');
SET @ddl = IF(@hsp_product_index > 0, 'SELECT ''SKIP: HomepageSectionProduct product index name exists; verify postflight'' AS status', IF(@hsp_product_column = 1, 'CREATE INDEX `homepagesectionproduct_productId_idx` ON `homepagesectionproduct` (`productId`)', 'SELECT ''BLOCKED: HomepageSectionProduct product index column missing'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;

SET @pa_has_id = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'id');
SET @pa_bad_ids = -1;
SET @ddl = IF(@pa_has_id = 1, 'SELECT COUNT(*) INTO @pa_bad_ids FROM (SELECT `id` FROM `paymentattempt` GROUP BY `id` HAVING `id` IS NULL OR COUNT(*) > 1) AS bad_ids', 'SELECT -1 INTO @pa_bad_ids');
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @pa_primary_exists = (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND index_name = 'PRIMARY');
SET @ddl = IF(@pa_primary_exists > 0, 'SELECT ''SKIP: paymentattempt primary key exists'' AS status', IF(@pa_has_id = 1 AND @pa_bad_ids = 0, 'ALTER TABLE `paymentattempt` ADD PRIMARY KEY (`id`)', 'SELECT ''BLOCKED: paymentattempt primary key requires a present, unique, non-NULL id'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;

SET @pa_merchant_column = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'merchanttransactionid');
SET @pa_merchant_dupes = -1;
SET @ddl = IF(@pa_merchant_column = 1, 'SELECT COUNT(*) INTO @pa_merchant_dupes FROM (SELECT 1 FROM `paymentattempt` WHERE `merchantTransactionId` IS NOT NULL GROUP BY `merchantTransactionId` HAVING COUNT(*) > 1) AS duplicates_found', 'SELECT -1 INTO @pa_merchant_dupes');
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @pa_merchant_index = (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND index_name = 'paymentattempt_merchantTransactionId_key');
SET @ddl = IF(@pa_merchant_index > 0, 'SELECT ''SKIP: paymentattempt merchant transaction index name exists; verify postflight'' AS status', IF(@pa_merchant_column = 1 AND @pa_merchant_dupes = 0, 'CREATE UNIQUE INDEX `paymentattempt_merchantTransactionId_key` ON `paymentattempt` (`merchantTransactionId`)', 'SELECT ''BLOCKED: paymentattempt merchant transaction unique index needs duplicate review'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;

SET @pa_session_column = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'providersessionkey');
SET @pa_session_dupes = -1;
SET @ddl = IF(@pa_session_column = 1, 'SELECT COUNT(*) INTO @pa_session_dupes FROM (SELECT 1 FROM `paymentattempt` WHERE `providerSessionKey` IS NOT NULL GROUP BY `providerSessionKey` HAVING COUNT(*) > 1) AS duplicates_found', 'SELECT -1 INTO @pa_session_dupes');
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @pa_session_index = (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND index_name = 'paymentattempt_providerSessionKey_key');
SET @ddl = IF(@pa_session_index > 0, 'SELECT ''SKIP: paymentattempt provider session index name exists; verify postflight'' AS status', IF(@pa_session_column = 1 AND @pa_session_dupes = 0, 'CREATE UNIQUE INDEX `paymentattempt_providerSessionKey_key` ON `paymentattempt` (`providerSessionKey`)', 'SELECT ''BLOCKED: paymentattempt provider session unique index needs duplicate review'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;

SET @pa_transaction_column = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'providertransactionid');
SET @pa_transaction_dupes = -1;
SET @ddl = IF(@pa_transaction_column = 1, 'SELECT COUNT(*) INTO @pa_transaction_dupes FROM (SELECT 1 FROM `paymentattempt` WHERE `providerTransactionId` IS NOT NULL GROUP BY `providerTransactionId` HAVING COUNT(*) > 1) AS duplicates_found', 'SELECT -1 INTO @pa_transaction_dupes');
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @pa_transaction_index = (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND index_name = 'paymentattempt_providerTransactionId_key');
SET @ddl = IF(@pa_transaction_index > 0, 'SELECT ''SKIP: paymentattempt provider transaction index name exists; verify postflight'' AS status', IF(@pa_transaction_column = 1 AND @pa_transaction_dupes = 0, 'CREATE UNIQUE INDEX `paymentattempt_providerTransactionId_key` ON `paymentattempt` (`providerTransactionId`)', 'SELECT ''BLOCKED: paymentattempt provider transaction unique index needs duplicate review'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;

SET @pa_checkout_column = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'checkoutlockuserid');
SET @pa_checkout_dupes = -1;
SET @ddl = IF(@pa_checkout_column = 1, 'SELECT COUNT(*) INTO @pa_checkout_dupes FROM (SELECT 1 FROM `paymentattempt` WHERE `checkoutLockUserId` IS NOT NULL GROUP BY `checkoutLockUserId` HAVING COUNT(*) > 1) AS duplicates_found', 'SELECT -1 INTO @pa_checkout_dupes');
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @pa_checkout_index = (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND index_name = 'paymentattempt_checkoutLockUserId_key');
SET @ddl = IF(@pa_checkout_index > 0, 'SELECT ''SKIP: paymentattempt checkout lock index name exists; verify postflight'' AS status', IF(@pa_checkout_column = 1 AND @pa_checkout_dupes = 0, 'CREATE UNIQUE INDEX `paymentattempt_checkoutLockUserId_key` ON `paymentattempt` (`checkoutLockUserId`)', 'SELECT ''BLOCKED: paymentattempt checkout lock unique index needs duplicate review'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;

SET @pa_order_index = (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND index_name = 'paymentattempt_orderId_status_idx');
SET @pa_order_columns = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) IN ('orderid', 'status'));
SET @ddl = IF(@pa_order_index > 0, 'SELECT ''SKIP: paymentattempt order/status index name exists; verify postflight'' AS status', IF(@pa_order_columns = 2, 'CREATE INDEX `paymentattempt_orderId_status_idx` ON `paymentattempt` (`orderId`, `status`)', 'SELECT ''BLOCKED: paymentattempt order/status index columns missing'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @pa_method_index = (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND index_name = 'paymentattempt_paymentMethodId_idx');
SET @pa_method_column = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentattempt' AND LOWER(column_name) = 'paymentmethodid');
SET @ddl = IF(@pa_method_index > 0, 'SELECT ''SKIP: paymentattempt payment method index name exists; verify postflight'' AS status', IF(@pa_method_column = 1, 'CREATE INDEX `paymentattempt_paymentMethodId_idx` ON `paymentattempt` (`paymentMethodId`)', 'SELECT ''BLOCKED: paymentattempt payment method index column missing'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;

SET @pe_has_id = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentevent' AND LOWER(column_name) = 'id');
SET @pe_bad_ids = -1;
SET @ddl = IF(@pe_has_id = 1, 'SELECT COUNT(*) INTO @pe_bad_ids FROM (SELECT `id` FROM `paymentevent` GROUP BY `id` HAVING `id` IS NULL OR COUNT(*) > 1) AS bad_ids', 'SELECT -1 INTO @pe_bad_ids');
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @pe_primary_exists = (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentevent' AND index_name = 'PRIMARY');
SET @ddl = IF(@pe_primary_exists > 0, 'SELECT ''SKIP: paymentevent primary key exists'' AS status', IF(@pe_has_id = 1 AND @pe_bad_ids = 0, 'ALTER TABLE `paymentevent` ADD PRIMARY KEY (`id`)', 'SELECT ''BLOCKED: paymentevent primary key requires a present, unique, non-NULL id'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @pe_order_index = (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentevent' AND index_name = 'paymentevent_orderId_createdAt_idx');
SET @pe_order_columns = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentevent' AND LOWER(column_name) IN ('orderid', 'createdat'));
SET @ddl = IF(@pe_order_index > 0, 'SELECT ''SKIP: paymentevent order/created index name exists; verify postflight'' AS status', IF(@pe_order_columns = 2, 'CREATE INDEX `paymentevent_orderId_createdAt_idx` ON `paymentevent` (`orderId`, `createdAt`)', 'SELECT ''BLOCKED: paymentevent order/created index columns missing'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;
SET @pe_actor_index = (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentevent' AND index_name = 'paymentevent_actorId_createdAt_idx');
SET @pe_actor_columns = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentevent' AND LOWER(column_name) IN ('actorid', 'createdat'));
SET @ddl = IF(@pe_actor_index > 0, 'SELECT ''SKIP: paymentevent actor/created index name exists; verify postflight'' AS status', IF(@pe_actor_columns = 2, 'CREATE INDEX `paymentevent_actorId_createdAt_idx` ON `paymentevent` (`actorId`, `createdAt`)', 'SELECT ''BLOCKED: paymentevent actor/created index columns missing'' AS status'));
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl; EXECUTE tidb_safe_stmt; DEALLOCATE PREPARE tidb_safe_stmt;

-- Add only absent columns. Defaults affect only the newly added columns.

SET @table_exists = (
  SELECT COUNT(*) FROM information_schema.tables
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'category'
);
SET @category_rows = 0;
SET @ddl = IF(@table_exists = 1, 'SELECT COUNT(*) INTO @category_rows FROM `category`', 'SELECT 0 INTO @category_rows');
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (
  SELECT COUNT(*) FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'category'
    AND LOWER(column_name) = 'enableweightvariants'
);
SET @ddl = IF(
  @table_exists = 1 AND @column_exists = 0 AND @category_rows = 0,
  'ALTER TABLE `category` ADD COLUMN `enableWeightVariants` BOOLEAN NOT NULL DEFAULT FALSE',
  IF(@table_exists = 1 AND @column_exists = 0,
    'SELECT ''BLOCKED: category.enableWeightVariants default would be applied to existing rows'' AS status',
    'SELECT ''SKIP: category.enableWeightVariants exists or category is missing'' AS status')
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

SET @table_exists = (
  SELECT COUNT(*) FROM information_schema.tables
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'productvariant'
);
SET @column_exists = (
  SELECT COUNT(*) FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'productvariant'
    AND LOWER(column_name) = 'name'
);
SET @ddl = IF(
  @table_exists = 1 AND @column_exists = 0,
  'ALTER TABLE `productvariant` ADD COLUMN `name` VARCHAR(191) NULL',
  'SELECT ''SKIP: productvariant.name exists or table is missing'' AS status'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

SET @column_exists = (
  SELECT COUNT(*) FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'productvariant'
    AND LOWER(column_name) = 'regularprice'
);
SET @ddl = IF(
  @table_exists = 1 AND @column_exists = 0,
  'ALTER TABLE `productvariant` ADD COLUMN `regularPrice` DECIMAL(10, 2) NULL',
  'SELECT ''SKIP: productvariant.regularPrice exists or table is missing'' AS status'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

SET @column_exists = (
  SELECT COUNT(*) FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'productvariant'
    AND LOWER(column_name) = 'saleprice'
);
SET @ddl = IF(
  @table_exists = 1 AND @column_exists = 0,
  'ALTER TABLE `productvariant` ADD COLUMN `salePrice` DECIMAL(10, 2) NULL',
  'SELECT ''SKIP: productvariant.salePrice exists or table is missing'' AS status'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

SET @table_exists = (
  SELECT COUNT(*) FROM information_schema.tables
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'homepagesection'
);
SET @homepagesection_rows = 0;
SET @ddl = IF(@table_exists = 1, 'SELECT COUNT(*) INTO @homepagesection_rows FROM `homepagesection`', 'SELECT 0 INTO @homepagesection_rows');
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;
SET @column_exists = (
  SELECT COUNT(*) FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'homepagesection'
    AND LOWER(column_name) = 'usemanualproducts'
);
SET @ddl = IF(
  @table_exists = 1 AND @column_exists = 0 AND @homepagesection_rows = 0,
  'ALTER TABLE `homepagesection` ADD COLUMN `useManualProducts` BOOLEAN NOT NULL DEFAULT FALSE',
  IF(@table_exists = 1 AND @column_exists = 0,
    'SELECT ''BLOCKED: homepagesection.useManualProducts default would be applied to existing rows'' AS status',
    'SELECT ''SKIP: homepagesection.useManualProducts exists or table is missing'' AS status')
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

SET @table_exists = (
  SELECT COUNT(*) FROM information_schema.tables
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentmethod'
);
SET @column_exists = (
  SELECT COUNT(*) FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentmethod'
    AND LOWER(column_name) = 'type'
);
SET @paymentmethod_type_missing_before = IF(@table_exists = 1 AND @column_exists = 0, 1, 0);
SET @ddl = IF(
  @table_exists = 1 AND @column_exists = 0,
  'ALTER TABLE `paymentmethod` ADD COLUMN `type` ENUM(''COD'', ''BANK_TRANSFER'', ''MANUAL_WALLET'', ''GATEWAY'') NULL',
  'SELECT ''SKIP: paymentmethod.type exists or table is missing'' AS status'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;
SET @paymentmethod_type_added_this_run = IF(
  @reconciliation_blocked = 0
    AND @paymentmethod_type_missing_before = 1
    AND (SELECT COUNT(*) FROM information_schema.columns
         WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentmethod'
           AND LOWER(column_name) = 'type') = 1,
  1,
  0
);

SET @column_exists = (
  SELECT COUNT(*) FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentmethod'
    AND LOWER(column_name) = 'logourl'
);
SET @ddl = IF(
  @table_exists = 1 AND @column_exists = 0,
  'ALTER TABLE `paymentmethod` ADD COLUMN `logoUrl` VARCHAR(512) NULL',
  'SELECT ''SKIP: paymentmethod.logoUrl exists or table is missing'' AS status'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

SET @column_exists = (
  SELECT COUNT(*) FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentmethod'
    AND LOWER(column_name) = 'requirestransactionid'
);
SET @paymentmethod_requires_missing_before = IF(@table_exists = 1 AND @column_exists = 0, 1, 0);
SET @ddl = IF(
  @table_exists = 1 AND @column_exists = 0,
  'ALTER TABLE `paymentmethod` ADD COLUMN `requiresTransactionId` BOOLEAN NULL',
  'SELECT ''SKIP: paymentmethod.requiresTransactionId exists or table is missing'' AS status'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;
SET @paymentmethod_requires_added_this_run = IF(
  @reconciliation_blocked = 0
    AND @paymentmethod_requires_missing_before = 1
    AND (SELECT COUNT(*) FROM information_schema.columns
         WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentmethod'
           AND LOWER(column_name) = 'requirestransactionid') = 1,
  1,
  0
);

SET @column_exists = (
  SELECT COUNT(*) FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentmethod'
    AND LOWER(column_name) = 'gatewayprovider'
);
SET @ddl = IF(
  @table_exists = 1 AND @column_exists = 0,
  'ALTER TABLE `paymentmethod` ADD COLUMN `gatewayProvider` VARCHAR(32) NULL',
  'SELECT ''SKIP: paymentmethod.gatewayProvider exists or table is missing'' AS status'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

SET @column_exists = (
  SELECT COUNT(*) FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentmethod'
    AND LOWER(column_name) = 'gatewaychannel'
);
SET @ddl = IF(
  @table_exists = 1 AND @column_exists = 0,
  'ALTER TABLE `paymentmethod` ADD COLUMN `gatewayChannel` VARCHAR(64) NULL',
  'SELECT ''SKIP: paymentmethod.gatewayChannel exists or table is missing'' AS status'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

-- Backfill only NULL values for codes present in both the Aiven dump and the
-- application's DEFAULT_PAYMENT_METHODS registry. Unknown codes stay NULL and
-- prevent enforcement of the required Prisma fields until manually reviewed.
SET @paymentmethod_type = (
  SELECT LOWER(column_type) FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentmethod'
    AND LOWER(column_name) = 'type' LIMIT 1
);
SET @paymentmethod_type_nullable = (
  SELECT is_nullable FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentmethod'
    AND LOWER(column_name) = 'type' LIMIT 1
);
SET @paymentmethod_type_nulls = -1;
SET @ddl = IF(
  @paymentmethod_type = 'enum(''cod'',''bank_transfer'',''manual_wallet'',''gateway'')'
    AND @paymentmethod_type_nullable = 'YES'
    AND @paymentmethod_type_added_this_run = 1,
  'UPDATE `paymentmethod`
   SET `type` = CASE
     WHEN BINARY `code` = ''COD'' THEN ''COD''
     WHEN BINARY `code` IN (''BKASH'', ''NAGAD'') THEN ''MANUAL_WALLET''
     WHEN BINARY `code` = ''BANK'' THEN ''BANK_TRANSFER''
     ELSE NULL
   END
   WHERE `type` IS NULL
     AND BINARY `code` IN (''COD'', ''BKASH'', ''NAGAD'', ''BANK'')',
  'SELECT ''SKIP: paymentmethod.type is not a nullable expected enum'' AS status'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;
SET @ddl = IF(
  @paymentmethod_type = 'enum(''cod'',''bank_transfer'',''manual_wallet'',''gateway'')',
  'SELECT COUNT(*) INTO @paymentmethod_type_nulls
   FROM `paymentmethod` WHERE `type` IS NULL',
  'SELECT -1 INTO @paymentmethod_type_nulls'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;
SET @paymentmethod_type_default = (
  SELECT column_default FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentmethod'
    AND LOWER(column_name) = 'type' LIMIT 1
);
SET @ddl = IF(
  @paymentmethod_type = 'enum(''cod'',''bank_transfer'',''manual_wallet'',''gateway'')'
    AND @paymentmethod_type_nullable = 'YES'
    AND @paymentmethod_type_nulls = 0,
  'ALTER TABLE `paymentmethod` MODIFY COLUMN `type`
    ENUM(''COD'', ''BANK_TRANSFER'', ''MANUAL_WALLET'', ''GATEWAY'')
    NOT NULL DEFAULT ''MANUAL_WALLET''',
  IF(
    @paymentmethod_type = 'enum(''cod'',''bank_transfer'',''manual_wallet'',''gateway'')'
      AND @paymentmethod_type_nullable = 'NO'
      AND @paymentmethod_type_default = 'MANUAL_WALLET',
    'SELECT ''SKIP: paymentmethod.type already matches Prisma'' AS status',
    'SELECT ''BLOCKED: paymentmethod.type needs manual review'' AS status'
  )
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

SET @paymentmethod_requires_nullable = (
  SELECT is_nullable FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentmethod'
    AND LOWER(column_name) = 'requirestransactionid' LIMIT 1
);
SET @paymentmethod_requires_type = (
  SELECT data_type FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentmethod'
    AND LOWER(column_name) = 'requirestransactionid' LIMIT 1
);
SET @ddl = IF(
  @paymentmethod_requires_type = 'tinyint'
    AND @paymentmethod_requires_nullable = 'YES'
    AND @paymentmethod_requires_added_this_run = 1,
  'UPDATE `paymentmethod`
   SET `requiresTransactionId` = CASE
     WHEN BINARY `code` IN (''BKASH'', ''NAGAD'') THEN TRUE
     WHEN BINARY `code` IN (''COD'', ''BANK'') THEN FALSE
     ELSE NULL
   END
   WHERE `requiresTransactionId` IS NULL
     AND BINARY `code` IN (''COD'', ''BKASH'', ''NAGAD'', ''BANK'')',
  'SELECT ''SKIP: paymentmethod.requiresTransactionId is not a nullable boolean'' AS status'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;
SET @paymentmethod_requires_nulls = -1;
SET @ddl = IF(
  @paymentmethod_requires_type = 'tinyint',
  'SELECT COUNT(*) INTO @paymentmethod_requires_nulls
   FROM `paymentmethod` WHERE `requiresTransactionId` IS NULL',
  'SELECT -1 INTO @paymentmethod_requires_nulls'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;
SET @paymentmethod_requires_default = (
  SELECT column_default FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'paymentmethod'
    AND LOWER(column_name) = 'requirestransactionid' LIMIT 1
);
SET @ddl = IF(
  @paymentmethod_requires_type = 'tinyint'
    AND @paymentmethod_requires_nullable = 'YES'
    AND @paymentmethod_requires_nulls = 0,
  'ALTER TABLE `paymentmethod` MODIFY COLUMN `requiresTransactionId`
    BOOLEAN NOT NULL DEFAULT FALSE',
  IF(
    @paymentmethod_requires_type = 'tinyint'
      AND @paymentmethod_requires_nullable = 'NO'
      AND @paymentmethod_requires_default IN ('0', 0),
    'SELECT ''SKIP: paymentmethod.requiresTransactionId already matches Prisma'' AS status',
    'SELECT ''BLOCKED: paymentmethod.requiresTransactionId needs manual review'' AS status'
  )
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

-- Relax Product.categoryId only from the known VARCHAR(191) NOT NULL shape.
-- This does not change existing values; it only permits future NULL values.
SET @category_type = (
  SELECT data_type FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'product'
    AND LOWER(column_name) = 'categoryid' LIMIT 1
);
SET @category_length = (
  SELECT character_maximum_length FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'product'
    AND LOWER(column_name) = 'categoryid' LIMIT 1
);
SET @category_nullable = (
  SELECT is_nullable FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'product'
    AND LOWER(column_name) = 'categoryid' LIMIT 1
);
SET @category_charset = (
  SELECT character_set_name FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'product'
    AND LOWER(column_name) = 'categoryid' LIMIT 1
);
SET @category_collation = (
  SELECT collation_name FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'product'
    AND LOWER(column_name) = 'categoryid' LIMIT 1
);
SET @category_max_chars = 0;
SET @ddl = IF(
  @category_type = 'varchar',
  'SELECT COALESCE(MAX(CHAR_LENGTH(`categoryId`)), 0) INTO @category_max_chars FROM `product`',
  'SELECT 0 INTO @category_max_chars'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;
SET @category_can_relax = (
  @category_type = 'varchar' AND @category_length = 191
  AND @category_charset = 'utf8mb4'
  AND @category_collation = 'utf8mb4_unicode_ci'
  AND @category_max_chars <= 191
);
SET @ddl = IF(
  @category_can_relax AND @category_nullable = 'NO',
  'ALTER TABLE `product` MODIFY COLUMN `categoryId`
    VARCHAR(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL',
  IF(
    @category_can_relax AND @category_nullable = 'YES',
    'SELECT ''SKIP: product.categoryId is already nullable'' AS status',
    'SELECT ''BLOCKED: unexpected product.categoryId definition or data shape'' AS status'
  )
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

-- Widen only the known utf8mb4 VARCHAR(191) Brand.description column.
-- LONGTEXT is a widening conversion; no value is rewritten by a backfill.
SET @brand_desc_type = (
  SELECT data_type FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'brand'
    AND LOWER(column_name) = 'description' LIMIT 1
);
SET @brand_desc_length = (
  SELECT character_maximum_length FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'brand'
    AND LOWER(column_name) = 'description' LIMIT 1
);
SET @brand_desc_nullable = (
  SELECT is_nullable FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'brand'
    AND LOWER(column_name) = 'description' LIMIT 1
);
SET @brand_desc_charset = (
  SELECT character_set_name FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'brand'
    AND LOWER(column_name) = 'description' LIMIT 1
);
SET @brand_desc_collation = (
  SELECT collation_name FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'brand'
    AND LOWER(column_name) = 'description' LIMIT 1
);
SET @brand_desc_max_chars = 0;
SET @ddl = IF(
  @brand_desc_type = 'varchar',
  'SELECT COALESCE(MAX(CHAR_LENGTH(`description`)), 0) INTO @brand_desc_max_chars FROM `brand`',
  'SELECT 0 INTO @brand_desc_max_chars'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;
SET @brand_can_widen = (
  @brand_desc_type = 'varchar' AND @brand_desc_length <= 191
  AND @brand_desc_charset = 'utf8mb4'
  AND @brand_desc_collation = 'utf8mb4_unicode_ci'
  AND @brand_desc_max_chars <= 191
);
SET @ddl = IF(
  @brand_can_widen,
  'ALTER TABLE `brand` MODIFY COLUMN `description` LONGTEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL',
  IF(
    @brand_desc_type = 'longtext' AND @brand_desc_nullable = 'YES'
      AND @brand_desc_charset = 'utf8mb4'
      AND @brand_desc_collation = 'utf8mb4_unicode_ci',
    'SELECT ''SKIP: brand.description is already compatible LONGTEXT'' AS status',
    'SELECT ''BLOCKED: unexpected brand.description definition or collation'' AS status'
  )
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

-- Add only the missing enum member. The exact legacy enum and every stored
-- value are checked first; unknown enum definitions/values are not rewritten.
SET @order_status_column_exists = (
  SELECT COUNT(*) FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'order'
    AND LOWER(column_name) = 'paymentstatus'
);
SET @order_status_type = (
  SELECT LOWER(column_type) FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'order'
    AND LOWER(column_name) = 'paymentstatus' LIMIT 1
);
SET @order_status_nullable = (
  SELECT is_nullable FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'order'
    AND LOWER(column_name) = 'paymentstatus' LIMIT 1
);
SET @order_status_default = (
  SELECT column_default FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'order'
    AND LOWER(column_name) = 'paymentstatus' LIMIT 1
);
SET @order_status_collation = (
  SELECT collation_name FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'order'
    AND LOWER(column_name) = 'paymentstatus' LIMIT 1
);
SET @order_status_bad_values = -1;
SET @ddl = IF(
  @order_status_column_exists = 1,
  'SELECT COUNT(*) INTO @order_status_bad_values FROM `order`
   WHERE `paymentStatus` IS NULL
      OR `paymentStatus` NOT IN (''PENDING'', ''PENDING_VERIFICATION'', ''PAID'', ''FAILED'', ''REFUNDED'')',
  'SELECT -1 INTO @order_status_bad_values'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;
SET @ddl = IF(
  @order_status_column_exists = 1
    AND @order_status_type = 'enum(''pending'',''pending_verification'',''paid'',''failed'',''refunded'')'
    AND @order_status_nullable = 'NO'
    AND @order_status_default = 'PENDING'
    AND @order_status_collation = 'utf8mb4_unicode_ci'
    AND @order_status_bad_values = 0,
  'SELECT ''SKIP: Order.paymentStatus already has the Prisma enum'' AS status',
  IF(
    @order_status_column_exists = 1
      AND @order_status_type = 'enum(''pending'',''paid'',''failed'',''refunded'')'
      AND @order_status_nullable = 'NO'
      AND @order_status_default = 'PENDING'
      AND @order_status_collation = 'utf8mb4_unicode_ci'
      AND @order_status_bad_values = 0,
    'ALTER TABLE `order` MODIFY COLUMN `paymentStatus`
      ENUM(''PENDING'', ''PENDING_VERIFICATION'', ''PAID'', ''FAILED'', ''REFUNDED'')
      CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT ''PENDING''',
    'SELECT ''BLOCKED: Order.paymentStatus type, default, nullability, or stored values need manual review'' AS status'
  )
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

-- Add Review's unique index only when its exact columns are not already unique
-- and the duplicate-group check returns zero. No duplicate rows are removed.
SET @review_columns_exist = (
  SELECT COUNT(*) = 2 FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'review'
    AND LOWER(column_name) IN ('userid', 'productid')
);
SET @review_duplicate_groups = -1;
SET @ddl = IF(
  @review_columns_exist,
  'SELECT COUNT(*) INTO @review_duplicate_groups
   FROM (
     SELECT 1 FROM `review`
     GROUP BY `userId`, `productId`
     HAVING COUNT(*) > 1
   ) AS duplicate_groups',
  'SELECT -1 INTO @review_duplicate_groups'
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;
SET @review_unique_exists = (
  SELECT COUNT(*) FROM (
    SELECT index_name
    FROM information_schema.statistics
    WHERE table_schema = DATABASE() AND LOWER(table_name) = 'review'
    GROUP BY index_name
    HAVING MAX(non_unique) = 0
       AND SUM(sub_part IS NOT NULL) = 0
       AND LOWER(GROUP_CONCAT(column_name ORDER BY seq_in_index SEPARATOR ',')) = 'userid,productid'
  ) AS equivalent_indexes
);
SET @review_index_name_exists = (
  SELECT COUNT(*) FROM information_schema.statistics
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'review'
    AND index_name = 'Review_userId_productId_key'
);
SET @ddl = IF(
  @review_unique_exists > 0,
  'SELECT ''SKIP: equivalent Review unique index already exists'' AS status',
  IF(
    @review_columns_exist AND @review_duplicate_groups = 0 AND @review_index_name_exists = 0,
    'CREATE UNIQUE INDEX `Review_userId_productId_key` ON `review` (`userId`, `productId`)',
    'SELECT ''BLOCKED: Review unique index needs manual review; check duplicates and index-name conflicts'' AS status'
  )
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

-- Add AdminActivity indexes only when their exact single-column index is absent.
SET @adminactivity_table_exists = (
  SELECT COUNT(*) FROM information_schema.tables
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'adminactivity'
);
SET @adminactivity_createdat_column_exists = (
  SELECT COUNT(*) FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'adminactivity'
    AND LOWER(column_name) = 'createdat'
);
SET @adminactivity_createdat_index_exists = (
  SELECT COUNT(*) FROM (
    SELECT index_name
    FROM information_schema.statistics
    WHERE table_schema = DATABASE() AND LOWER(table_name) = 'adminactivity'
    GROUP BY index_name
    HAVING MAX(non_unique) = 1
       AND SUM(sub_part IS NOT NULL) = 0
       AND LOWER(GROUP_CONCAT(column_name ORDER BY seq_in_index SEPARATOR ',')) = 'createdat'
  ) AS equivalent_indexes
);
SET @adminactivity_createdat_name_exists = (
  SELECT COUNT(*) FROM information_schema.statistics
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'adminactivity'
    AND index_name = 'AdminActivity_createdAt_idx'
);
SET @ddl = IF(
  @adminactivity_createdat_index_exists > 0,
  'SELECT ''SKIP: AdminActivity.createdAt index already exists'' AS status',
  IF(
    @adminactivity_table_exists = 1
      AND @adminactivity_createdat_column_exists = 1
      AND @adminactivity_createdat_name_exists = 0,
    'CREATE INDEX `AdminActivity_createdAt_idx` ON `adminactivity` (`createdAt`)',
    'SELECT ''BLOCKED: AdminActivity.createdAt index needs manual review'' AS status'
  )
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

SET @adminactivity_entity_column_exists = (
  SELECT COUNT(*) FROM information_schema.columns
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'adminactivity'
    AND LOWER(column_name) = 'entity'
);
SET @adminactivity_entity_index_exists = (
  SELECT COUNT(*) FROM (
    SELECT index_name
    FROM information_schema.statistics
    WHERE table_schema = DATABASE() AND LOWER(table_name) = 'adminactivity'
    GROUP BY index_name
    HAVING MAX(non_unique) = 1
       AND SUM(sub_part IS NOT NULL) = 0
       AND LOWER(GROUP_CONCAT(column_name ORDER BY seq_in_index SEPARATOR ',')) = 'entity'
  ) AS equivalent_indexes
);
SET @adminactivity_entity_name_exists = (
  SELECT COUNT(*) FROM information_schema.statistics
  WHERE table_schema = DATABASE() AND LOWER(table_name) = 'adminactivity'
    AND index_name = 'AdminActivity_entity_idx'
);
SET @ddl = IF(
  @adminactivity_entity_index_exists > 0,
  'SELECT ''SKIP: AdminActivity.entity index already exists'' AS status',
  IF(
    @adminactivity_table_exists = 1
      AND @adminactivity_entity_column_exists = 1
      AND @adminactivity_entity_name_exists = 0,
    'CREATE INDEX `AdminActivity_entity_idx` ON `adminactivity` (`entity`)',
    'SELECT ''BLOCKED: AdminActivity.entity index needs manual review'' AS status'
  )
);
SET @ddl = IF(@reconciliation_blocked = 1, 'SELECT 1 WHERE 0', @ddl);
PREPARE tidb_safe_stmt FROM @ddl;
EXECUTE tidb_safe_stmt;
DEALLOCATE PREPARE tidb_safe_stmt;

-- Re-run tidb_postflight_checks.sql after this script. DDL is committed
-- statement-by-statement by TiDB; rerunning is safe after reviewing any BLOCKED
-- status, but this script does not roll back earlier successful DDL.
