-- Align the existing customer_reviews table with CustomerReview.java.
-- Safe for an existing database: only add columns when they are missing.

SET @schema_name = DATABASE();

SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'customer_reviews' AND COLUMN_NAME = 'title') = 0,
    'ALTER TABLE customer_reviews ADD COLUMN title VARCHAR(255) NULL AFTER rating',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'customer_reviews' AND COLUMN_NAME = 'status') = 0,
    'ALTER TABLE customer_reviews ADD COLUMN status VARCHAR(30) NOT NULL DEFAULT ''PENDING'' AFTER review_type',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
