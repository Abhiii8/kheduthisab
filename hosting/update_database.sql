-- Run these queries in phpMyAdmin (or your SQL console) to add the missing columns to your existing tables.

-- 1. Updates for season_records table
ALTER TABLE `season_records` ADD `cropType` VARCHAR(50) DEFAULT 'general' AFTER `totalBhag`;

-- 2. Updates for majoor_upad table
ALTER TABLE `majoor_upad` ADD `total` DOUBLE DEFAULT 0 AFTER `perDayAmount`;
ALTER TABLE `majoor_upad` ADD `isLumpsum` TINYINT DEFAULT 0 AFTER `total`;
ALTER TABLE `majoor_upad` ADD `wageType` VARCHAR(50) DEFAULT 'daily' AFTER `isLumpsum`;
ALTER TABLE `majoor_upad` ADD `subLabourName` VARCHAR(255) NULL AFTER `wageType`;
ALTER TABLE `majoor_upad` ADD `note` TEXT NULL AFTER `subLabourName`;

-- 3. Updates for anaj_upad table (If not already added)
ALTER TABLE `anaj_upad` ADD `totalIncome` DOUBLE DEFAULT 0 AFTER `pricePerMann`;
ALTER TABLE `anaj_upad` ADD `isLabourWithdrawal` TINYINT DEFAULT 0 AFTER `unit`;
ALTER TABLE `anaj_upad` ADD `isLumpsum` TINYINT DEFAULT 0 AFTER `isLabourWithdrawal`;

-- 4. Updates for product_sales table (If not already added)
ALTER TABLE `product_sales` ADD `totalAmount` DOUBLE DEFAULT 0 AFTER `pricePerMann`;
ALTER TABLE `product_sales` ADD `unit` VARCHAR(20) DEFAULT 'mann' AFTER `note`;
ALTER TABLE `product_sales` ADD `isLumpsum` TINYINT DEFAULT 0 AFTER `unit`;
