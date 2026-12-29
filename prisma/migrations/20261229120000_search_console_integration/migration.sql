CREATE TABLE `searchconsoleintegration` (
  `id` VARCHAR(191) NOT NULL DEFAULT 'google-search-console',
  `propertyUrl` VARCHAR(191) NOT NULL DEFAULT 'https://www.prenaxo.com/',
  `encryptedRefreshToken` TEXT NULL,
  `grantedScope` VARCHAR(191) NULL,
  `connectionStatus` VARCHAR(32) NOT NULL DEFAULT 'NOT_CONFIGURED',
  `lastConnectionTestAt` DATETIME(3) NULL,
  `lastConnectionError` TEXT NULL,
  `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` DATETIME(3) NOT NULL,
  PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
