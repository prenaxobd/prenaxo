CREATE TABLE `aiintegrationsettings` (
  `id` VARCHAR(191) NOT NULL,
  `provider` VARCHAR(32) NOT NULL DEFAULT 'GEMINI',
  `modelId` VARCHAR(191) NOT NULL DEFAULT '',
  `encryptedApiKey` TEXT NULL,
  `keyLastFour` VARCHAR(4) NULL,
  `featureSettings` JSON NULL,
  `connectionStatus` VARCHAR(32) NOT NULL DEFAULT 'NOT_CONFIGURED',
  `lastConnectionTestAt` DATETIME(3) NULL,
  `lastConnectionError` TEXT NULL,
  `requestCount` INTEGER NOT NULL DEFAULT 0,
  `inputTokens` INTEGER NOT NULL DEFAULT 0,
  `outputTokens` INTEGER NOT NULL DEFAULT 0,
  `lastRequestAt` DATETIME(3) NULL,
  `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` DATETIME(3) NOT NULL,
  PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
