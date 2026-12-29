ALTER TABLE `productseo`
  ADD COLUMN `aiDraft` JSON NULL;

ALTER TABLE `productseo`
  ADD COLUMN `searchIntent` VARCHAR(191) NULL;
