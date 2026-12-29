-- Make account deletion consistent with the domain model.
-- learning_histories belongs to a user and must be removed with the account.
-- system_documents can remain after an admin account is removed, so admin_id becomes NULL.
SET @schema_name = DATABASE();

SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.KEY_COLUMN_USAGE
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'learning_histories'
       AND COLUMN_NAME = 'user_id' AND REFERENCED_TABLE_NAME = 'users') = 0,
    'ALTER TABLE learning_histories ADD CONSTRAINT fk_learning_histories_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE RESTRICT',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @system_admin_fk = (
    SELECT CONSTRAINT_NAME
    FROM information_schema.KEY_COLUMN_USAGE
    WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'system_documents'
      AND COLUMN_NAME = 'admin_id' AND REFERENCED_TABLE_NAME = 'users'
    LIMIT 1
);
SET @sql = IF(@system_admin_fk IS NULL, 'SELECT 1', CONCAT('ALTER TABLE system_documents DROP FOREIGN KEY `', @system_admin_fk, '`'));
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

ALTER TABLE system_documents
    ADD CONSTRAINT fk_system_documents_admin
    FOREIGN KEY (admin_id) REFERENCES users(id)
    ON DELETE SET NULL ON UPDATE RESTRICT;
