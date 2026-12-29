-- Secure and optimize the existing customer_reviews table without deleting old reviews.
SET @schema_name = DATABASE();

ALTER TABLE customer_reviews CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

UPDATE customer_reviews SET status = 'PENDING'
WHERE status IS NULL OR UPPER(status) NOT IN ('PENDING', 'APPROVED', 'REJECTED');

UPDATE customer_reviews SET review_type = 'SYSTEM', lesson_id = NULL, document_id = NULL
WHERE review_type IS NULL OR UPPER(review_type) NOT IN ('SYSTEM', 'LESSON', 'DOCUMENT');

UPDATE customer_reviews r LEFT JOIN lessons l ON l.id = r.lesson_id
SET r.lesson_id = NULL WHERE r.lesson_id IS NOT NULL AND l.id IS NULL;

UPDATE customer_reviews r LEFT JOIN learning_documents d ON d.id = r.document_id
SET r.document_id = NULL WHERE r.document_id IS NOT NULL AND d.id IS NULL;

UPDATE customer_reviews SET review_type = 'SYSTEM'
WHERE (UPPER(review_type) = 'LESSON' AND lesson_id IS NULL)
   OR (UPPER(review_type) = 'DOCUMENT' AND document_id IS NULL);

SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'customer_reviews'
       AND INDEX_NAME = 'idx_customer_reviews_status_created') = 0,
    'CREATE INDEX idx_customer_reviews_status_created ON customer_reviews(status, created_at)',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'customer_reviews'
       AND INDEX_NAME = 'idx_customer_reviews_user_created') = 0,
    'CREATE INDEX idx_customer_reviews_user_created ON customer_reviews(user_id, created_at)',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'customer_reviews'
       AND INDEX_NAME = 'idx_customer_reviews_lesson') = 0,
    'CREATE INDEX idx_customer_reviews_lesson ON customer_reviews(lesson_id)',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'customer_reviews'
       AND INDEX_NAME = 'idx_customer_reviews_document') = 0,
    'CREATE INDEX idx_customer_reviews_document ON customer_reviews(document_id)',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.KEY_COLUMN_USAGE
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'customer_reviews'
       AND COLUMN_NAME = 'user_id' AND REFERENCED_TABLE_NAME = 'users') = 0
    AND (SELECT COUNT(*) FROM customer_reviews r LEFT JOIN users u ON u.id = r.user_id WHERE u.id IS NULL) = 0,
    'ALTER TABLE customer_reviews ADD CONSTRAINT fk_customer_reviews_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.KEY_COLUMN_USAGE
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'customer_reviews'
       AND COLUMN_NAME = 'lesson_id' AND REFERENCED_TABLE_NAME = 'lessons') = 0,
    'ALTER TABLE customer_reviews ADD CONSTRAINT fk_customer_reviews_lesson FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE SET NULL',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.KEY_COLUMN_USAGE
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'customer_reviews'
       AND COLUMN_NAME = 'document_id' AND REFERENCED_TABLE_NAME = 'learning_documents') = 0,
    'ALTER TABLE customer_reviews ADD CONSTRAINT fk_customer_reviews_document FOREIGN KEY (document_id) REFERENCES learning_documents(id) ON DELETE SET NULL',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
