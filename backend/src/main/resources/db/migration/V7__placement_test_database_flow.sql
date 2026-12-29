-- Seed the canonical active placement test in tests/test_questions.
-- The application now loads questions from these tables and saves completed attempts to test_results.

INSERT INTO tests (title, duration, test_type, pass_score, is_active, created_at, updated_at)
SELECT 'EnglishAI Placement Test', 20, 'PLACEMENT', 12.00, 1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
WHERE NOT EXISTS (
    SELECT 1 FROM tests WHERE UPPER(test_type) = 'PLACEMENT' AND is_active = 1
);

SET @placement_test_id = (
    SELECT id FROM tests
    WHERE UPPER(test_type) = 'PLACEMENT' AND is_active = 1
    ORDER BY id ASC LIMIT 1
);

-- Seed only when the selected placement test has no questions.
INSERT INTO test_questions
(test_id, question_text, option_a, option_b, option_c, option_d, correct_option, explanation)
SELECT @placement_test_id, seed.question_text, seed.option_a, seed.option_b, seed.option_c, seed.option_d, seed.correct_option, seed.explanation
FROM (
    SELECT 1 AS ord, 'Hello! ___ name is Anna.' question_text, 'I' option_a, 'My' option_b, 'Me' option_c, 'Mine' option_d, 'B' correct_option, 'Dùng tính từ sở hữu My trước danh từ name.' explanation
    UNION ALL SELECT 2, 'She ___ a student.', 'am', 'is', 'are', 'be', 'B', 'Chủ ngữ she đi với is.'
    UNION ALL SELECT 3, 'I have ___ apple.', 'a', 'an', 'the', 'many', 'B', 'Apple bắt đầu bằng nguyên âm nên dùng an.'
    UNION ALL SELECT 4, 'They ___ football every Sunday.', 'plays', 'play', 'playing', 'played', 'B', 'They dùng động từ nguyên mẫu ở hiện tại đơn.'
    UNION ALL SELECT 5, 'What time ___ you get up?', 'do', 'does', 'are', 'is', 'A', 'Câu hỏi hiện tại đơn với you dùng do.'
    UNION ALL SELECT 6, 'There ___ two books on the table.', 'is', 'are', 'am', 'be', 'B', 'Danh từ số nhiều two books dùng are.'
    UNION ALL SELECT 7, 'I ___ to school yesterday.', 'go', 'goes', 'went', 'gone', 'C', 'Yesterday yêu cầu quá khứ đơn: went.'
    UNION ALL SELECT 8, 'This bag is ___ than that one.', 'big', 'bigger', 'biggest', 'the bigger', 'B', 'So sánh hơn của big là bigger.'
    UNION ALL SELECT 9, 'She is interested ___ music.', 'on', 'at', 'in', 'for', 'C', 'Cụm đúng là interested in.'
    UNION ALL SELECT 10, 'We ___ English now.', 'learn', 'learns', 'are learning', 'learned', 'C', 'Now gợi ý hiện tại tiếp diễn.'
    UNION ALL SELECT 11, 'He doesn''t ___ coffee.', 'like', 'likes', 'liked', 'liking', 'A', 'Sau doesn''t dùng động từ nguyên mẫu.'
    UNION ALL SELECT 12, 'How ___ water do you drink every day?', 'many', 'much', 'old', 'long', 'B', 'Water là danh từ không đếm được nên dùng much.'
    UNION ALL SELECT 13, 'I have lived here ___ 2020.', 'for', 'since', 'at', 'on', 'B', 'Mốc thời gian 2020 dùng since.'
    UNION ALL SELECT 14, 'If it rains, we ___ at home.', 'stay', 'will stay', 'stayed', 'staying', 'B', 'Điều kiện loại 1: If + hiện tại, will + động từ.'
    UNION ALL SELECT 15, 'The movie was very ___. I almost fell asleep.', 'bored', 'boring', 'interest', 'excite', 'B', 'Sự vật gây cảm giác dùng tính từ -ing: boring.'
    UNION ALL SELECT 16, 'She speaks English very ___.', 'good', 'well', 'better', 'best', 'B', 'Bổ nghĩa cho động từ speaks cần trạng từ well.'
    UNION ALL SELECT 17, 'I need to ___ my homework before dinner.', 'make', 'do', 'take', 'have', 'B', 'Cụm đúng là do homework.'
    UNION ALL SELECT 18, 'The email ___ by my teacher yesterday.', 'sent', 'was sent', 'is send', 'send', 'B', 'Câu bị động quá khứ: was sent.'
    UNION ALL SELECT 19, 'Could you tell me where the station ___?', 'is', 'are', 'does', 'be', 'A', 'Câu hỏi gián tiếp giữ trật tự chủ ngữ + động từ: station is.'
    UNION ALL SELECT 20, 'I would travel more if I ___ more money.', 'have', 'had', 'will have', 'am having', 'B', 'Điều kiện loại 2 dùng if + quá khứ đơn: had.'
) seed
WHERE @placement_test_id IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM test_questions WHERE test_id = @placement_test_id)
ORDER BY seed.ord;

SET @schema_name = DATABASE();
SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'test_questions' AND INDEX_NAME = 'idx_test_questions_test_id_id') = 0,
    'CREATE INDEX idx_test_questions_test_id_id ON test_questions(test_id, id)',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'test_results' AND INDEX_NAME = 'idx_test_results_user_completed') = 0,
    'CREATE INDEX idx_test_results_user_completed ON test_results(user_id, completed_at)',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
