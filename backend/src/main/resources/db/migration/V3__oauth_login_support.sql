-- OAuth login + first-login onboarding support.
-- No rows are deleted. Existing LOCAL users keep their accounts and passwords.

ALTER TABLE users
    MODIFY COLUMN learning_level VARCHAR(30) NULL DEFAULT NULL;

-- Canonical user-level values for the current two-level product.
UPDATE users
SET learning_level = 'BASIC'
WHERE UPPER(COALESCE(learning_level, '')) IN (
    'RECOGNITION', 'INTERMEDIATE', 'ELEMENTARY', 'NHAN_BIET', 'UPPER_INTERMEDIATE', 'ADVANCED'
);

-- Ensure the canonical BASIC group exists without colliding with a legacy RECOGNITION row.
INSERT INTO learning_level_groups (code, name, description, min_score, max_score, created_at)
SELECT 'BASIC', 'Cơ bản', 'Nhóm dành cho người đã có kiến thức tiếng Anh cơ bản', 12, 20, CURRENT_TIMESTAMP
WHERE NOT EXISTS (
    SELECT 1 FROM learning_level_groups WHERE UPPER(code) = 'BASIC'
);

UPDATE learning_level_groups
SET min_score = 0, max_score = 11
WHERE UPPER(code) = 'BEGINNER';

UPDATE learning_level_groups
SET name = 'Cơ bản', min_score = 12, max_score = 20
WHERE UPPER(code) = 'BASIC';

-- Re-point historical level assignments to BASIC when they reference legacy two-level groups.
UPDATE user_level_groups ulg
JOIN learning_level_groups old_group ON old_group.id = ulg.level_group_id
JOIN learning_level_groups basic_group ON UPPER(basic_group.code) = 'BASIC'
SET ulg.level_group_id = basic_group.id
WHERE UPPER(old_group.code) IN ('RECOGNITION', 'INTERMEDIATE', 'ELEMENTARY', 'NHAN_BIET');

-- Normalize content-level values if an older database used legacy names.
UPDATE units SET level = 'BASIC' WHERE UPPER(COALESCE(level, '')) IN ('RECOGNITION', 'INTERMEDIATE');
UPDATE lessons SET level = 'BASIC' WHERE UPPER(COALESCE(level, '')) IN ('RECOGNITION', 'INTERMEDIATE');
UPDATE vocabularies SET level = 'BASIC' WHERE UPPER(COALESCE(level, '')) IN ('RECOGNITION', 'INTERMEDIATE');
UPDATE exercises SET level = 'BASIC' WHERE UPPER(COALESCE(level, '')) IN ('RECOGNITION', 'INTERMEDIATE');
UPDATE learning_documents SET learning_level = 'BASIC' WHERE UPPER(COALESCE(learning_level, '')) IN ('RECOGNITION', 'INTERMEDIATE');
UPDATE user_documents SET learning_level = 'BASIC' WHERE UPPER(COALESCE(learning_level, '')) IN ('RECOGNITION', 'INTERMEDIATE');
UPDATE system_documents SET learning_level = 'BASIC' WHERE UPPER(COALESCE(learning_level, '')) IN ('RECOGNITION', 'INTERMEDIATE');
