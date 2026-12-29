-- Optimize the existing notifications table for the user notification center.
SET @schema_name = DATABASE();

SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'notifications' AND INDEX_NAME = 'idx_notifications_user_read_created') = 0,
    'CREATE INDEX idx_notifications_user_read_created ON notifications(user_id, is_read, created_at)',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
