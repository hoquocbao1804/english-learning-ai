UPDATE users
SET learning_level = 'RECOGNITION'
WHERE UPPER(learning_level) IN ('BASIC', 'INTERMEDIATE');

UPDATE learning_level_groups
SET name = 'Nhận biết',
    description = 'Nhóm dành cho người đã có khả năng nhận biết kiến thức tiếng Anh cơ bản',
    min_score = 12,
    max_score = 20
WHERE UPPER(code) = 'RECOGNITION';

DELETE FROM learning_level_groups
WHERE UPPER(code) IN ('BASIC', 'INTERMEDIATE');

INSERT INTO learning_level_groups
(code, name, description, min_score, max_score)
SELECT
    'RECOGNITION',
    'Nhận biết',
    'Nhóm dành cho người đã có khả năng nhận biết kiến thức tiếng Anh cơ bản',
    12,
    20
    WHERE NOT EXISTS (
    SELECT 1
    FROM learning_level_groups
    WHERE UPPER(code) = 'RECOGNITION'
);