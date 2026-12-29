-- Add lessons.video_url safely for databases created before lesson video support.
SET @schema_name = DATABASE();

SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'lessons' AND COLUMN_NAME = 'video_url') = 0,
    'ALTER TABLE lessons ADD COLUMN video_url VARCHAR(1000) NULL AFTER content',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql = IF(
    (SELECT COALESCE(CHARACTER_MAXIMUM_LENGTH, 0) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'lessons' AND COLUMN_NAME = 'video_url') < 1000,
    'ALTER TABLE lessons MODIFY COLUMN video_url VARCHAR(1000) NULL',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
