-- Canonicalize user_level_groups so Java and MySQL use one relationship column only:
-- user_level_groups.level_group_id -> learning_level_groups.id.
-- Legacy group_id/joined_at are migrated and then removed.
SET @schema_name = DATABASE();

-- Copy any legacy group_id values into level_group_id before dropping the old column.
SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'user_level_groups' AND COLUMN_NAME = 'group_id') > 0,
    'UPDATE user_level_groups SET level_group_id = COALESCE(level_group_id, group_id) WHERE level_group_id IS NULL',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- If duplicate rows exist for one user, keep the newest assignment only.
DELETE older
FROM user_level_groups older
JOIN user_level_groups newer
  ON newer.user_id = older.user_id
 AND (
      COALESCE(newer.assigned_at, '1970-01-01 00:00:00') > COALESCE(older.assigned_at, '1970-01-01 00:00:00')
      OR (COALESCE(newer.assigned_at, '1970-01-01 00:00:00') = COALESCE(older.assigned_at, '1970-01-01 00:00:00') AND newer.id > older.id)
 );

-- Drop the legacy FK on group_id if it exists.
SET @legacy_fk = (
    SELECT CONSTRAINT_NAME
    FROM information_schema.KEY_COLUMN_USAGE
    WHERE TABLE_SCHEMA = @schema_name
      AND TABLE_NAME = 'user_level_groups'
      AND COLUMN_NAME = 'group_id'
      AND REFERENCED_TABLE_NAME = 'learning_level_groups'
    LIMIT 1
);
SET @sql = IF(@legacy_fk IS NULL, 'SELECT 1', CONCAT('ALTER TABLE user_level_groups DROP FOREIGN KEY `', @legacy_fk, '`'));
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Drop legacy group_id index if it remains.
SET @legacy_idx = (
    SELECT INDEX_NAME
    FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = @schema_name
      AND TABLE_NAME = 'user_level_groups'
      AND COLUMN_NAME = 'group_id'
      AND INDEX_NAME <> 'PRIMARY'
    LIMIT 1
);
SET @sql = IF(@legacy_idx IS NULL, 'SELECT 1', CONCAT('ALTER TABLE user_level_groups DROP INDEX `', @legacy_idx, '`'));
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Remove legacy columns after their data is migrated.
SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'user_level_groups' AND COLUMN_NAME = 'group_id') > 0,
    'ALTER TABLE user_level_groups DROP COLUMN group_id',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'user_level_groups' AND COLUMN_NAME = 'joined_at') > 0,
    'ALTER TABLE user_level_groups DROP COLUMN joined_at',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- level_group_id is now the single required level-group relationship.
ALTER TABLE user_level_groups MODIFY COLUMN level_group_id BIGINT NOT NULL;

-- Add canonical FK if missing.
SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.KEY_COLUMN_USAGE
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'user_level_groups'
       AND COLUMN_NAME = 'level_group_id' AND REFERENCED_TABLE_NAME = 'learning_level_groups') = 0,
    'ALTER TABLE user_level_groups ADD CONSTRAINT fk_user_level_level_group FOREIGN KEY (level_group_id) REFERENCES learning_level_groups(id) ON DELETE CASCADE ON UPDATE RESTRICT',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- One user has one current level assignment. AuthService updates this row instead of appending duplicates.
SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'user_level_groups' AND INDEX_NAME = 'uk_user_level_groups_user') = 0,
    'ALTER TABLE user_level_groups ADD UNIQUE INDEX uk_user_level_groups_user (user_id)',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'user_level_groups' AND INDEX_NAME = 'idx_user_level_groups_level_group') = 0,
    'CREATE INDEX idx_user_level_groups_level_group ON user_level_groups(level_group_id)',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
