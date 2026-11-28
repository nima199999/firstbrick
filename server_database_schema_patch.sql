-- Khesht / Laravel server schema patch
-- Source comparison:
--   - local Drift schema: lib/local/tables + current SQLite snapshots
--   - server schema: test1_backup_2026-11-15_06-00-01.sql.gz
--
-- Safety properties:
--   * No DROP, TRUNCATE, DELETE, or UPDATE of existing business rows.
--   * Existing server-only columns are intentionally retained.
--   * New history/snapshot fields are nullable so existing rows remain valid.
--   * The script is intended for MySQL 8.0.46 (the version in the supplied dump).
--
-- Run this while connected to the target database. Take the normal database
-- backup first, and run the Laravel application migration/deploy separately.

/* 1) Fields required by the current local invoice/person models. */
SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'invoices' AND COLUMN_NAME = 'marketer_uuid'), 'SELECT 1', 'ALTER TABLE `invoices` ADD COLUMN `marketer_uuid` varchar(36) NULL AFTER `customer_uuid`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'people' AND COLUMN_NAME = 'marketer_uuid'), 'SELECT 1', 'ALTER TABLE `people` ADD COLUMN `marketer_uuid` varchar(36) NULL AFTER `name`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'people' AND COLUMN_NAME = 'marketer_document_mode'), 'SELECT 1', 'ALTER TABLE `people` ADD COLUMN `marketer_document_mode` varchar(50) NULL AFTER `marketer_uuid`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'people' AND COLUMN_NAME = 'marketer_sms_copy_phone'), 'SELECT 1', 'ALTER TABLE `people` ADD COLUMN `marketer_sms_copy_phone` varchar(225) NULL AFTER `marketer_document_mode`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

/* 2) Immutable catalog snapshots used by existing invoice history. */
SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'invoice_details' AND COLUMN_NAME = 'buy_price_snapshot'), 'SELECT 1', 'ALTER TABLE `invoice_details` ADD COLUMN `buy_price_snapshot` bigint NULL AFTER `price`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'invoice_details' AND COLUMN_NAME = 'sale_price_snapshot'), 'SELECT 1', 'ALTER TABLE `invoice_details` ADD COLUMN `sale_price_snapshot` bigint NULL AFTER `buy_price_snapshot`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'invoice_details' AND COLUMN_NAME = 'ware_name_snapshot'), 'SELECT 1', 'ALTER TABLE `invoice_details` ADD COLUMN `ware_name_snapshot` text NULL AFTER `sale_price_snapshot`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'invoice_details' AND COLUMN_NAME = 'ware_unit_snapshot'), 'SELECT 1', 'ALTER TABLE `invoice_details` ADD COLUMN `ware_unit_snapshot` varchar(255) NULL AFTER `ware_name_snapshot`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'invoice_details' AND COLUMN_NAME = 'ware_unit_weight_snapshot'), 'SELECT 1', 'ALTER TABLE `invoice_details` ADD COLUMN `ware_unit_weight_snapshot` double NULL AFTER `ware_unit_snapshot`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'invoice_details' AND COLUMN_NAME = 'ware_number_per_pack_snapshot'), 'SELECT 1', 'ALTER TABLE `invoice_details` ADD COLUMN `ware_number_per_pack_snapshot` bigint NULL AFTER `ware_unit_weight_snapshot`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'invoice_details' AND COLUMN_NAME = 'ware_number_per_meter_snapshot'), 'SELECT 1', 'ALTER TABLE `invoice_details` ADD COLUMN `ware_number_per_meter_snapshot` double NULL AFTER `ware_number_per_pack_snapshot`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'invoice_details' AND COLUMN_NAME = 'ware_length_snapshot'), 'SELECT 1', 'ALTER TABLE `invoice_details` ADD COLUMN `ware_length_snapshot` double NULL AFTER `ware_number_per_meter_snapshot`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'invoice_details' AND COLUMN_NAME = 'ware_width_snapshot'), 'SELECT 1', 'ALTER TABLE `invoice_details` ADD COLUMN `ware_width_snapshot` double NULL AFTER `ware_length_snapshot`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'invoice_details' AND COLUMN_NAME = 'ware_thickness_snapshot'), 'SELECT 1', 'ALTER TABLE `invoice_details` ADD COLUMN `ware_thickness_snapshot` double NULL AFTER `ware_width_snapshot`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'submit_details' AND COLUMN_NAME = 'warehouse_cost_final'), 'SELECT 1', 'ALTER TABLE `submit_details` ADD COLUMN `warehouse_cost_final` tinyint(1) NULL AFTER `price`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'submit_details' AND COLUMN_NAME = 'ware_name_snapshot'), 'SELECT 1', 'ALTER TABLE `submit_details` ADD COLUMN `ware_name_snapshot` text NULL AFTER `warehouse_cost_final`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'submit_details' AND COLUMN_NAME = 'ware_unit_snapshot'), 'SELECT 1', 'ALTER TABLE `submit_details` ADD COLUMN `ware_unit_snapshot` varchar(255) NULL AFTER `ware_name_snapshot`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'submit_details' AND COLUMN_NAME = 'ware_unit_weight_snapshot'), 'SELECT 1', 'ALTER TABLE `submit_details` ADD COLUMN `ware_unit_weight_snapshot` double NULL AFTER `ware_unit_snapshot`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'submit_details' AND COLUMN_NAME = 'ware_number_per_pack_snapshot'), 'SELECT 1', 'ALTER TABLE `submit_details` ADD COLUMN `ware_number_per_pack_snapshot` bigint NULL AFTER `ware_unit_weight_snapshot`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'submit_details' AND COLUMN_NAME = 'ware_number_per_meter_snapshot'), 'SELECT 1', 'ALTER TABLE `submit_details` ADD COLUMN `ware_number_per_meter_snapshot` double NULL AFTER `ware_number_per_pack_snapshot`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'submit_details' AND COLUMN_NAME = 'ware_length_snapshot'), 'SELECT 1', 'ALTER TABLE `submit_details` ADD COLUMN `ware_length_snapshot` double NULL AFTER `ware_number_per_meter_snapshot`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'submit_details' AND COLUMN_NAME = 'ware_width_snapshot'), 'SELECT 1', 'ALTER TABLE `submit_details` ADD COLUMN `ware_width_snapshot` double NULL AFTER `ware_length_snapshot`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'submit_details' AND COLUMN_NAME = 'ware_thickness_snapshot'), 'SELECT 1', 'ALTER TABLE `submit_details` ADD COLUMN `ware_thickness_snapshot` double NULL AFTER `ware_width_snapshot`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

/* 3) Current delivery/catalog fields used by the mobile client. */
SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'submits' AND COLUMN_NAME = 'driver_phone'), 'SELECT 1', 'ALTER TABLE `submits` ADD COLUMN `driver_phone` varchar(225) NULL AFTER `driver_uuid`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

SET @khesht_ddl = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wares' AND COLUMN_NAME = 'sale_price_updated_at'), 'SELECT 1', 'ALTER TABLE `wares` ADD COLUMN `sale_price_updated_at` datetime NULL AFTER `sale_price`');
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

/* 4) Make the two existing columns accept the null values allowed locally.
   These are loosening changes only; existing values are preserved. */
ALTER TABLE `addresses`
    MODIFY COLUMN `address` text CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL;

ALTER TABLE `phones`
    MODIFY COLUMN `phone` varchar(20) COLLATE utf8mb4_general_ci NULL;

/* New local records default to SMS enabled, matching the current Drift table.
   This changes only the default for future inserts; it does not rewrite rows. */
ALTER TABLE `people`
    ALTER COLUMN `sms_allow` SET DEFAULT 1;

/* 5) Message type compatibility.
   Older MySQL deployments keep messages.type as an ENUM that does not
   contain LIST_FOR_CUSTOMER (and may miss other newer client values). MySQL
   accepts the insert with a warning and stores an empty enum value, which
   makes delivery confirmation look like a sync failure on the phone.
   Keep this column textual so new message types remain forward-compatible.
   Existing values are preserved. */
SET @khesht_ddl = IF(
    EXISTS (
        SELECT 1
        FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = 'messages'
          AND COLUMN_NAME = 'type'
          AND DATA_TYPE = 'enum'
    ),
    'ALTER TABLE `messages` MODIFY COLUMN `type` varchar(64) NOT NULL',
    'SELECT 1'
);
PREPARE khesht_stmt FROM @khesht_ddl;
EXECUTE khesht_stmt;
DEALLOCATE PREPARE khesht_stmt;

/* 6) Bank entity used by the current client sync code.
   The supplied server dump has no banks table or Bank model. */
CREATE TABLE IF NOT EXISTS `banks` (
    `uuid` varchar(36) NOT NULL,
    `name` varchar(225) NOT NULL,
    `sender` varchar(255) NOT NULL,
    `balance_key` varchar(255) NOT NULL,
    `account_number` varchar(255) NOT NULL DEFAULT '',
    `balance` bigint NOT NULL DEFAULT 0,
    `balance_date` datetime NULL,
    `created_at` datetime NULL,
    `updated_at` datetime NULL,
    PRIMARY KEY (`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

/* 6) Read-only verification. */
SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND (
      (TABLE_NAME = 'invoices' AND COLUMN_NAME = 'marketer_uuid')
      OR (TABLE_NAME = 'people' AND COLUMN_NAME IN ('marketer_uuid', 'marketer_document_mode', 'marketer_sms_copy_phone'))
      OR (TABLE_NAME = 'invoice_details' AND COLUMN_NAME LIKE '%_snapshot')
      OR (TABLE_NAME = 'submit_details' AND (COLUMN_NAME LIKE '%_snapshot' OR COLUMN_NAME = 'warehouse_cost_final'))
      OR (TABLE_NAME = 'submits' AND COLUMN_NAME = 'driver_phone')
      OR (TABLE_NAME = 'wares' AND COLUMN_NAME = 'sale_price_updated_at')
      OR (TABLE_NAME = 'banks')
  )
ORDER BY TABLE_NAME, ORDINAL_POSITION;
-- DDL may take metadata locks and commits implicitly. Test on a restored copy
-- and schedule production execution in a maintenance window after backup.
-- Historical snapshots remain NULL; historical values cannot be inferred.
-- This script has not been executed on a running MySQL server here.

