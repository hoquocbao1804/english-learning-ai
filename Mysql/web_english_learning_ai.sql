/*
 Navicat Premium Dump SQL

 Source Server         : localhost
 Source Server Type    : MySQL
 Source Server Version : 100432 (10.4.32-MariaDB)
 Source Host           : localhost:3306
 Source Schema         : web_english_learning_ai

 Target Server Type    : MySQL
 Target Server Version : 100432 (10.4.32-MariaDB)
 File Encoding         : 65001

 Date: 28/08/2026 11:36:28
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for ai_chat_histories
-- ----------------------------
DROP TABLE IF EXISTS `ai_chat_histories`;
CREATE TABLE `ai_chat_histories`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `user_document_id` bigint NULL DEFAULT NULL,
  `session_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `question` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `answer` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `model_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `created_at` datetime NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_ai_chat_user`(`user_id` ASC) USING BTREE,
  INDEX `fk_ai_chat_user_document`(`user_document_id` ASC) USING BTREE,
  CONSTRAINT `fk_ai_chat_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `fk_ai_chat_user_document` FOREIGN KEY (`user_document_id`) REFERENCES `user_documents` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 18 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of ai_chat_histories
-- ----------------------------

-- ----------------------------
-- Table structure for ai_system_settings
-- ----------------------------
DROP TABLE IF EXISTS `ai_system_settings`;
CREATE TABLE `ai_system_settings`  (
  `setting_key` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `setting_value` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`setting_key`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of ai_system_settings
-- ----------------------------

-- ----------------------------
-- Table structure for courses
-- ----------------------------
DROP TABLE IF EXISTS `courses`;
CREATE TABLE `courses`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `level` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'BEGINNER',
  `thumbnail_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'DRAFT',
  `sort_order` int NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NULL DEFAULT current_timestamp(),
  `updated_at` datetime NULL DEFAULT current_timestamp() ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of courses
-- ----------------------------
INSERT INTO `courses` VALUES (1, 'Tiếng Anh cho người mới bắt đầu', 'Lộ trình 8 Unit × 10 bài', 'BEGINNER', NULL, 'PUBLISHED', 1, 1, '2026-07-18 21:25:24', '2026-07-18 21:25:24');

-- ----------------------------
-- Table structure for customer_reviews
-- ----------------------------
DROP TABLE IF EXISTS `customer_reviews`;
CREATE TABLE `customer_reviews`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `lesson_id` bigint NULL DEFAULT NULL,
  `document_id` bigint NULL DEFAULT NULL,
  `rating` int NOT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `review_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDING',
  `admin_reply` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `created_at` datetime NULL DEFAULT current_timestamp(),
  `updated_at` datetime NULL DEFAULT current_timestamp() ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_customer_reviews_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_customer_reviews_lesson_id`(`lesson_id` ASC) USING BTREE,
  INDEX `idx_customer_reviews_document_id`(`document_id` ASC) USING BTREE,
  INDEX `idx_customer_reviews_status_created`(`status` ASC, `created_at` ASC) USING BTREE,
  INDEX `idx_customer_reviews_user_created`(`user_id` ASC, `created_at` ASC) USING BTREE,
  INDEX `idx_customer_reviews_lesson`(`lesson_id` ASC) USING BTREE,
  INDEX `idx_customer_reviews_document`(`document_id` ASC) USING BTREE,
  CONSTRAINT `fk_customer_reviews_document` FOREIGN KEY (`document_id`) REFERENCES `learning_documents` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_customer_reviews_lesson` FOREIGN KEY (`lesson_id`) REFERENCES `lessons` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_customer_reviews_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of customer_reviews
-- ----------------------------

-- ----------------------------
-- Table structure for dictionary
-- ----------------------------
DROP TABLE IF EXISTS `dictionary`;
CREATE TABLE `dictionary`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `word` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `phonetic` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `pos` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `definition` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `example` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `created_at` datetime NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_dictionary_word`(`word` ASC) USING BTREE,
  INDEX `idx_dictionary_pos`(`pos` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 131 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of dictionary
-- ----------------------------
INSERT INTO `dictionary` VALUES (1, 'I', '', 'pronoun', 'tôi - first-person singular subject pronoun', 'I am a student.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (2, 'you', '', 'pronoun', 'bạn/các bạn - second-person pronoun', 'You are welcome.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (3, 'he', '', 'pronoun', 'anh ấy - male subject pronoun', 'He works in an office.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (4, 'she', '', 'pronoun', 'cô ấy - female subject pronoun', 'She wants a refund.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (5, 'it', '', 'pronoun', 'nó - thing/animal pronoun', 'It is useful.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (6, 'we', '', 'pronoun', 'chúng tôi/chúng ta - first-person plural pronoun', 'We are ready.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (7, 'they', '', 'pronoun', 'họ/chúng - third-person plural pronoun', 'They receive poor service.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (8, 'my', '', 'possessive adjective', 'của tôi - belonging to me', 'This is my book.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (9, 'mine', '', 'possessive pronoun', 'của tôi - my one/my ones', 'The instruction manual is mine.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (10, 'myself', '', 'reflexive pronoun', 'chính tôi - used when I refer back to myself', 'I kept telling myself to try again.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (11, 'this', '', 'demonstrative pronoun', 'cái này/người này - near singular thing or person', 'This is the new calendar.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (12, 'that', '', 'demonstrative pronoun', 'cái kia/người kia - far singular thing/person or previous idea', 'That convinced me.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (13, 'these', '', 'demonstrative pronoun', 'những cái này - near plural things or people', 'These notes are hers.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (14, 'those', '', 'demonstrative pronoun', 'những cái kia - far plural things or people', 'Those are our colleagues.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (15, 'someone', '', 'indefinite pronoun', 'ai đó - an unknown person', 'Someone is waiting outside.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (16, 'anyone', '', 'indefinite pronoun', 'bất cứ ai/có ai - any person', 'Is anyone helping Claire?', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (17, 'everything', '', 'indefinite pronoun', 'mọi thứ - all things', 'Everything is ready.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (18, 'nothing', '', 'indefinite pronoun', 'không có gì - not anything', 'Nothing much happened.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (19, 'both', '', 'determiner/pronoun', 'cả hai - two people or things together', 'Both of us were invited.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (20, 'neither', '', 'determiner/pronoun', 'không cái nào trong hai - not one and not the other', 'Neither of my brothers lives at home.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (21, 'comfortable', '', 'adjective', 'thoải mái - giving comfort', 'The chair is comfortable.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (22, 'reliable', '', 'adjective', 'đáng tin cậy - able to be trusted', 'She is a reliable worker.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (23, 'beautiful', '', 'adjective', 'đẹp - pleasing to look at', 'It is a beautiful place.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (24, 'harmful', '', 'adjective', 'có hại - causing harm', 'Smoking is harmful.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (25, 'active', '', 'adjective', 'năng động/hoạt động - doing many things', 'He is very active.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (26, 'inactive', '', 'adjective', 'không hoạt động - not active', 'The account is inactive.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (27, 'creative', '', 'adjective', 'sáng tạo - using new ideas', 'She has a creative design.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (28, 'dangerous', '', 'adjective', 'nguy hiểm - likely to cause harm', 'The road is dangerous.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (29, 'boring', '', 'adjective', 'gây chán - not interesting', 'The meeting was boring.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (30, 'bored', '', 'adjective', 'cảm thấy chán - feeling uninterested', 'I felt bored at the meeting.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (31, 'accountant', '', 'n', 'nhân viên kế toán - a person whose job is to keep or check financial accounts', 'The word \"accountant\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (32, 'airport', '', 'n', 'sân bay - a place where aircraft take off and land', 'The word \"airport\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (33, 'applicant', '', 'n', 'ứng viên - a person who applies for something', 'The word \"applicant\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (34, 'attendant', '', 'n', 'nhân viên phục vụ - a person who serves or helps others', 'The word \"attendant\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (35, 'bicycle', '', 'n', 'xe đạp - a vehicle with two wheels', 'The word \"bicycle\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (36, 'brochure', '', 'n', 'tờ gấp quảng cáo - a small book giving information', 'The word \"brochure\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (37, 'cafeteria', '', 'n', 'quán ăn tự phục vụ - a restaurant where you serve yourself', 'The word \"cafeteria\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (38, 'caller', '', 'n', 'người gọi điện - a person who makes a phone call', 'The word \"caller\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (39, 'candidate', '', 'n', 'ứng cử viên - a person considered for a position', 'The word \"candidate\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (40, 'chef', '', 'n', 'đầu bếp - a professional cook', 'The word \"chef\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (41, 'client', '', 'n', 'khách hàng - someone who pays for a service', 'The word \"client\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (42, 'conference', '', 'n', 'hội nghị - a formal meeting', 'The word \"conference\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (43, 'deadline', '', 'n', 'hạn chót - the latest time to finish work', 'The word \"deadline\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (44, 'e-book', '', 'n', 'sách điện tử - an electronic book', 'The word \"e-book\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (45, 'elevator', '', 'n', 'thang máy - a machine that carries people between floors', 'The word \"elevator\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (46, 'invoice', '', 'n', 'hóa đơn - a request for payment', 'The word \"invoice\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (47, 'luggage', '', 'n', 'hành lý - bags used when travelling', 'The word \"luggage\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (48, 'receipt', '', 'n', 'biên lai - proof of payment', 'The word \"receipt\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (49, 'reservation', '', 'n', 'sự đặt trước - arrangement to keep something for later', 'The word \"reservation\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (50, 'website', '', 'n', 'trang web - a set of web pages', 'The word \"website\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (51, 'admission', '', 'n', 'sự nhập học/sự nhận vào - the act of being allowed to enter', 'The word \"admission\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (52, 'airplane', '', 'n', 'máy bay - a powered flying vehicle', 'The word \"airplane\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (53, 'appliance', '', 'n', 'thiết bị - a machine used for a specific task', 'The word \"appliance\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (54, 'assignment', '', 'n', 'bài tập/nhiệm vụ - a piece of work given to someone', 'The word \"assignment\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (55, 'attendee', '', 'n', 'người tham dự - a person attending an event', 'The word \"attendee\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (56, 'birthday', '', 'n', 'sinh nhật - the day a person was born', 'The word \"birthday\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (57, 'cafe', '', 'n', 'quán cà phê - a small restaurant serving drinks', 'The word \"cafe\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (58, 'cellphone', '', 'n', 'điện thoại di động - a mobile phone', 'The word \"cellphone\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (59, 'clue', '', 'n', 'manh mối - information that helps solve a problem', 'The word \"clue\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (60, 'compact', '', 'adj', 'nhỏ gọn - small and efficient', 'The word \"compact\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (61, 'convenient', '', 'adj', 'tiện lợi - easy to use or suitable', 'The word \"convenient\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (62, 'coupon', '', 'n', 'phiếu giảm giá - a ticket for a discount', 'The word \"coupon\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (63, 'coworker', '', 'n', 'đồng nghiệp - a person working with you', 'The word \"coworker\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (64, 'destination', '', 'n', 'điểm đến - the place you travel to', 'The word \"destination\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (65, 'garage', '', 'n', 'nhà để xe - a place to keep a car', 'The word \"garage\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (66, 'identification', '', 'n', 'giấy tờ định danh - document showing who someone is', 'The word \"identification\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (67, 'keyboard', '', 'n', 'bàn phím - a set of keys for typing', 'The word \"keyboard\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (68, 'laptop', '', 'n', 'máy tính xách tay - a portable computer', 'The word \"laptop\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (69, 'passport', '', 'n', 'hộ chiếu - official document for travelling', 'The word \"passport\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (70, 'supermarket', '', 'n', 'siêu thị - a large self-service store', 'The word \"supermarket\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (71, 'aisle', '', 'n', 'lối đi - a long narrow passage', 'The word \"aisle\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (72, 'architect', '', 'n', 'kiến trúc sư - a person who designs buildings', 'The word \"architect\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (73, 'baggage', '', 'n', 'hành lý - bags and cases for travel', 'The word \"baggage\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (74, 'banquet', '', 'n', 'yến tiệc - a formal meal for many people', 'The word \"banquet\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (75, 'beverage', '', 'n', 'đồ uống - a drink', 'The word \"beverage\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (76, 'bulletin', '', 'n', 'bản tin - a short news report', 'The word \"bulletin\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (77, 'calendar', '', 'n', 'lịch - a chart showing days and months', 'The word \"calendar\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (78, 'certificate', '', 'n', 'giấy chứng nhận - an official document', 'The word \"certificate\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (79, 'closet', '', 'n', 'tủ quần áo - a cupboard or small room', 'The word \"closet\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (80, 'container', '', 'n', 'vật chứa - something that holds things', 'The word \"container\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (81, 'convenience', '', 'n', 'sự tiện lợi - the quality of being easy', 'The word \"convenience\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (82, 'copier', '', 'n', 'máy photocopy - a machine that makes paper copies', 'The word \"copier\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (83, 'departure', '', 'n', 'sự khởi hành - the act of leaving', 'The word \"departure\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (84, 'dial', '', 'v', 'bấm số điện thoại - to press numbers to make a call', 'The word \"dial\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (85, 'donation', '', 'n', 'sự quyên góp - money or goods given to charity', 'The word \"donation\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (86, 'eligible', '', 'adj', 'đủ điều kiện - allowed or qualified', 'The word \"eligible\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (87, 'feedback', '', 'n', 'phản hồi - comments about quality', 'The word \"feedback\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (88, 'fitness', '', 'n', 'thể lực - good physical health', 'The word \"fitness\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (89, 'ingredient', '', 'n', 'nguyên liệu - one item used in a recipe', 'The word \"ingredient\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (90, 'workplace', '', 'n', 'nơi làm việc - the place where you do your job', 'The word \"workplace\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (91, 'accommodate', '', 'v', 'đáp ứng/chứa được - to provide what is needed', 'The word \"accommodate\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (92, 'administrative', '', 'adj', 'thuộc hành chính - related to office management', 'The word \"administrative\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (93, 'advisor', '', 'n', 'cố vấn - someone who gives advice', 'The word \"advisor\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (94, 'alike', '', 'adj', 'giống nhau - similar', 'The word \"alike\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (95, 'announcer', '', 'n', 'người thông báo - someone who gives messages publicly', 'The word \"announcer\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (96, 'aspect', '', 'n', 'khía cạnh - a part or feature', 'The word \"aspect\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (97, 'audit', '', 'v', 'kiểm toán - to check accounts', 'The word \"audit\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (98, 'authorize', '', 'v', 'cho phép - to give official permission', 'The word \"authorize\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (99, 'battery', '', 'n', 'pin - a device that provides electricity', 'The word \"battery\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (100, 'bonus', '', 'n', 'tiền thưởng - extra money', 'The word \"bonus\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (101, 'briefcase', '', 'n', 'cặp tài liệu - a small case for papers', 'The word \"briefcase\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (102, 'cart', '', 'n', 'xe đẩy - a vehicle for carrying items', 'The word \"cart\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (103, 'cleaner', '', 'n', 'người dọn dẹp - a person who cleans', 'The word \"cleaner\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (104, 'cloudy', '', 'adj', 'nhiều mây - with many clouds', 'The word \"cloudy\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (105, 'commonly', '', 'adv', 'thường xuyên - usually', 'The word \"commonly\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (106, 'commuter', '', 'n', 'người đi làm xa - someone who travels to work', 'The word \"commuter\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (107, 'contractor', '', 'n', 'nhà thầu - a person/company hired for work', 'The word \"contractor\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (108, 'delicious', '', 'adj', 'ngon - tasting good', 'The word \"delicious\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (109, 'download', '', 'v', 'tải xuống - to transfer a file to your device', 'The word \"download\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (110, 'weekday', '', 'n', 'ngày trong tuần - Monday to Friday', 'The word \"weekday\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (111, 'affordable', '', 'adj', 'giá phải chăng - not expensive', 'The word \"affordable\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (112, 'annoy', '', 'v', 'làm phiền - to make someone slightly angry', 'The word \"annoy\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (113, 'authority', '', 'n', 'thẩm quyền - power to make decisions', 'The word \"authority\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (114, 'automobile', '', 'n', 'xe hơi - a car', 'The word \"automobile\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (115, 'availability', '', 'n', 'sự có sẵn - the state of being available', 'The word \"availability\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (116, 'bargain', '', 'n', 'món hời - something bought cheaply', 'The word \"bargain\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (117, 'bookstore', '', 'n', 'hiệu sách - a shop that sells books', 'The word \"bookstore\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (118, 'captain', '', 'n', 'thuyền trưởng/cơ trưởng - person in charge of a ship or airplane', 'The word \"captain\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (119, 'carrier', '', 'n', 'hãng vận chuyển - company that carries goods/people', 'The word \"carrier\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (120, 'cater', '', 'v', 'phục vụ tiệc - to provide food and service', 'The word \"cater\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (121, 'commute', '', 'v', 'đi làm hằng ngày - to travel between home and work', 'The word \"commute\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (122, 'complimentary', '', 'adj', 'miễn phí - provided free', 'The word \"complimentary\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (123, 'coordinate', '', 'v', 'phối hợp - to organize people or activities', 'The word \"coordinate\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (124, 'courier', '', 'n', 'người chuyển phát - person who carries documents/packages', 'The word \"courier\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (125, 'dental', '', 'adj', 'thuộc nha khoa - relating to teeth', 'The word \"dental\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (126, 'designate', '', 'v', 'chỉ định - to choose someone for something', 'The word \"designate\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (127, 'duration', '', 'n', 'khoảng thời gian - how long something lasts', 'The word \"duration\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (128, 'exclusive', '', 'adj', 'độc quyền - limited to one person or group', 'The word \"exclusive\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (129, 'productive', '', 'adj', 'hiệu quả - useful or producing good results', 'The word \"productive\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');
INSERT INTO `dictionary` VALUES (130, 'worldwide', '', 'adv/adj', 'toàn cầu - all over the world', 'The word \"worldwide\" is useful in TOEIC business and daily communication.', '2026-06-25 02:14:13');

-- ----------------------------
-- Table structure for document_chunks
-- ----------------------------
DROP TABLE IF EXISTS `document_chunks`;
CREATE TABLE `document_chunks`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_document_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `chunk_index` int NOT NULL,
  `page_number` int NULL DEFAULT NULL,
  `content` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `embedding` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `embedding_model` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_document_chunks_user_doc`(`user_id` ASC, `user_document_id` ASC, `chunk_index` ASC) USING BTREE,
  INDEX `fk_document_chunks_user_document`(`user_document_id` ASC) USING BTREE,
  CONSTRAINT `fk_document_chunks_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `fk_document_chunks_user_document` FOREIGN KEY (`user_document_id`) REFERENCES `user_documents` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 13 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of document_chunks
-- ----------------------------

-- ----------------------------
-- Table structure for exercise_results
-- ----------------------------
DROP TABLE IF EXISTS `exercise_results`;
CREATE TABLE `exercise_results`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `exercise_id` bigint NOT NULL,
  `user_answer` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `is_correct` tinyint(1) NULL DEFAULT NULL,
  `score` decimal(5, 2) NULL DEFAULT 0.00,
  `submitted_at` datetime NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_result_user`(`user_id` ASC) USING BTREE,
  INDEX `fk_result_exercise`(`exercise_id` ASC) USING BTREE,
  CONSTRAINT `fk_result_exercise` FOREIGN KEY (`exercise_id`) REFERENCES `exercises` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `fk_result_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of exercise_results
-- ----------------------------

-- ----------------------------
-- Table structure for exercises
-- ----------------------------
DROP TABLE IF EXISTS `exercises`;
CREATE TABLE `exercises`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `lesson_id` bigint NULL DEFAULT NULL,
  `unit_id` bigint NULL DEFAULT NULL,
  `question` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `question_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'MULTIPLE_CHOICE',
  `option_a` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `option_b` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `option_c` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `option_d` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `correct_answer` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `correct_option` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `explanation` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `category` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `tags` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `level` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'BEGINNER',
  `created_at` datetime NULL DEFAULT current_timestamp(),
  `updated_at` datetime NULL DEFAULT current_timestamp() ON UPDATE CURRENT_TIMESTAMP,
  `sort_order` int NOT NULL DEFAULT 0,
  `points` decimal(5, 2) NOT NULL DEFAULT 1.00,
  `difficulty` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'EASY',
  `audio_url` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `image_url` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_exercises_unit`(`unit_id` ASC) USING BTREE,
  INDEX `idx_exercises_category`(`category` ASC) USING BTREE,
  INDEX `idx_exercises_level`(`level` ASC) USING BTREE,
  INDEX `idx_exercises_lesson_id`(`lesson_id` ASC) USING BTREE,
  CONSTRAINT `fk_exercises_unit` FOREIGN KEY (`unit_id`) REFERENCES `units` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 150 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of exercises
-- ----------------------------
INSERT INTO `exercises` VALUES (30, 81, 9, 'Bảng chữ cái tiếng Anh có bao nhiêu chữ cái?', 'multiple_choice', '24', '25', '26', '29', '26', 'C', 'Bảng chữ cái tiếng Anh có 26 chữ cái.', 'alphabet', 'lesson-1', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 1, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (31, 81, 9, 'Chữ A được đọc như thế nào?', 'multiple_choice', '/eɪ/', '/iː/', '/aɪ/', '/oʊ/', '/eɪ/', 'A', 'Tên chữ A được phát âm là /eɪ/.', 'pronunciation', 'lesson-1', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 2, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (32, 81, 9, 'Cách đánh vần đúng của Nam là gì?', 'multiple_choice', 'M-A-N', 'N-A-M', 'N-M-A', 'A-N-M', 'N-A-M', 'B', 'Các chữ trong Nam theo thứ tự N, A, M.', 'spelling', 'lesson-1', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 3, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (33, 81, 9, 'Tên nào được viết đúng?', 'multiple_choice', 'mai', 'mAI', 'Mai', 'MAi', 'Mai', 'C', 'Tên người bắt đầu bằng chữ viết hoa.', 'writing', 'lesson-1', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 4, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (34, 81, 9, 'A-N-N-A tạo thành tên nào?', 'multiple_choice', 'Ana', 'Anna', 'Ann', 'Lana', 'Anna', 'B', 'Anna có hai chữ N.', 'spelling', 'lesson-1', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 5, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (35, 81, 9, 'Câu nào có nghĩa là “Vui lòng nói lại”?', 'multiple_choice', 'Again, please.', 'Spell your name.', 'Good morning.', 'See you.', 'Again, please.', 'A', 'Again, please dùng khi muốn người khác nói lại.', 'communication', 'lesson-1', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 6, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (36, 82, 9, 'Nhóm nào gồm toàn bộ năm chữ cái nguyên âm?', 'multiple_choice', 'A, E, I, O, U', 'A, B, C, D, E', 'E, G, P, T, V', 'I, J, K, L, M', 'A, E, I, O, U', 'A', 'A, E, I, O và U là năm chữ cái nguyên âm.', 'pronunciation', 'lesson-2', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 1, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (37, 82, 9, 'Chữ nào là phụ âm?', 'multiple_choice', 'A', 'E', 'B', 'U', 'B', 'C', 'B không thuộc nhóm A, E, I, O, U.', 'alphabet', 'lesson-2', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 2, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (38, 82, 9, 'Nguyên âm trong từ pen là chữ nào?', 'multiple_choice', 'p', 'e', 'n', 'a', 'e', 'B', 'Pen có nguyên âm e.', 'vowel', 'lesson-2', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 3, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (39, 82, 9, 'Từ nào có nguyên âm o?', 'multiple_choice', 'cat', 'pen', 'dog', 'sun', 'dog', 'C', 'Dog có chữ o.', 'vowel', 'lesson-2', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 4, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (40, 82, 9, 'Phiên âm đúng của cat là gì?', 'multiple_choice', '/kæt/', '/ket/', '/kɪt/', '/kʌt/', '/kæt/', 'A', 'Cat có nguyên âm /æ/.', 'pronunciation', 'lesson-2', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 5, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (41, 82, 9, 'Phát biểu nào đúng?', 'multiple_choice', 'Tên chữ cái luôn giống âm trong từ.', 'Tên chữ cái có thể khác âm trong từ.', 'Tiếng Anh không có nguyên âm.', 'Mọi từ chỉ có một chữ cái.', 'Tên chữ cái có thể khác âm trong từ.', 'B', 'Ví dụ tên chữ A là /eɪ/ nhưng a trong cat là /æ/.', 'theory', 'lesson-2', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 6, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (42, 83, 9, 'Câu nào là lời chào thông dụng?', 'multiple_choice', 'Hello.', 'Goodbye.', 'See you.', 'Again, please.', 'Hello.', 'A', 'Hello là lời chào khi gặp người khác.', 'greeting', 'lesson-3', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 1, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (43, 83, 9, 'Buổi sáng nên nói câu nào?', 'multiple_choice', 'Good evening.', 'Good morning.', 'Goodbye.', 'See you.', 'Good morning.', 'B', 'Good morning là lời chào buổi sáng.', 'greeting', 'lesson-3', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 2, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (44, 83, 9, 'Câu trả lời phù hợp cho How are you? là gì?', 'multiple_choice', 'I am fine, thank you.', 'Goodbye.', 'Spell your name.', 'A-N-N-A.', 'I am fine, thank you.', 'A', 'Đây là câu trả lời hỏi thăm cơ bản.', 'communication', 'lesson-3', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 3, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (45, 83, 9, 'Câu nào dùng khi tạm biệt?', 'multiple_choice', 'Hello.', 'Good morning.', 'See you.', 'How are you?', 'See you.', 'C', 'See you có nghĩa là hẹn gặp lại.', 'goodbye', 'lesson-3', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 4, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (46, 83, 9, 'Sắp xếp hội thoại hợp lý.', 'multiple_choice', 'Hello. – Hi.', 'Goodbye. – Good morning.', 'See you. – How are you?', 'Fine. – Spell.', 'Hello. – Hi.', 'A', 'Hello và Hi là một cặp chào hỏi tự nhiên.', 'dialogue', 'lesson-3', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 5, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (47, 83, 9, 'Từ nào có âm /θ/ cần đặt lưỡi giữa hai hàm răng?', 'multiple_choice', 'hello', 'morning', 'thank', 'goodbye', 'thank', 'C', 'Thank bắt đầu bằng âm /θ/.', 'pronunciation', 'lesson-3', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 6, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (48, 84, 9, 'Đại từ thay cho Nam là gì?', 'multiple_choice', 'he', 'she', 'it', 'they', 'he', 'A', 'Nam là một người nam nên dùng he.', 'pronoun', 'lesson-4', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 1, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (49, 84, 9, 'Đại từ thay cho Mai là gì?', 'multiple_choice', 'he', 'she', 'it', 'we', 'she', 'B', 'Mai là một người nữ nên dùng she.', 'pronoun', 'lesson-4', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 2, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (50, 84, 9, 'Đại từ thay cho a book là gì?', 'multiple_choice', 'he', 'she', 'it', 'we', 'it', 'C', 'Một đồ vật số ít được thay bằng it.', 'pronoun', 'lesson-4', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 3, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (51, 84, 9, 'Đại từ thay cho Tom and Anna là gì?', 'multiple_choice', 'he', 'she', 'we', 'they', 'they', 'D', 'Nhiều người được thay bằng they.', 'pronoun', 'lesson-4', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 4, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (52, 84, 9, 'Đại từ thay cho Mai and I là gì?', 'multiple_choice', 'we', 'they', 'you', 'it', 'we', 'A', 'Nhóm có người nói được thay bằng we.', 'pronoun', 'lesson-4', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 5, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (53, 84, 9, 'Cách viết nào đúng?', 'multiple_choice', 'i', 'I', 'iI', 'ii', 'I', 'B', 'Đại từ I luôn được viết hoa.', 'writing', 'lesson-4', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 6, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (54, 85, 9, 'Chọn từ đúng: I ___ Nam.', 'multiple_choice', 'am', 'is', 'are', 'be', 'am', 'A', 'I luôn đi với am.', 'grammar', 'lesson-5', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 1, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (55, 85, 9, 'Chọn từ đúng: She ___ Mai.', 'multiple_choice', 'am', 'is', 'are', 'be', 'is', 'B', 'She đi với is.', 'grammar', 'lesson-5', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 2, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (56, 85, 9, 'Chọn từ đúng: They ___ students.', 'multiple_choice', 'am', 'is', 'are', 'be', 'are', 'C', 'They đi với are.', 'grammar', 'lesson-5', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 3, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (57, 85, 9, 'Dạng viết tắt đúng của I am là gì?', 'multiple_choice', 'I\'s', 'I\'re', 'I\'m', 'Im\'', 'I\'m', 'C', 'I am được viết tắt thành I\'m.', 'contraction', 'lesson-5', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 4, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (58, 85, 9, 'Câu nào đúng?', 'multiple_choice', 'He are Tom.', 'He am Tom.', 'He is Tom.', 'He be Tom.', 'He is Tom.', 'C', 'He đi với is.', 'grammar', 'lesson-5', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 5, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (59, 85, 9, 'Câu nào sai?', 'multiple_choice', 'We are students.', 'It is a book.', 'You are Mai.', 'She are a teacher.', 'She are a teacher.', 'D', 'She phải đi với is: She is a teacher.', 'error-correction', 'lesson-5', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 6, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (60, 86, 9, 'Chọn câu khẳng định đúng.', 'multiple_choice', 'I am a student.', 'I a student.', 'I is a student.', 'I are student.', 'I am a student.', 'A', 'Câu cần am và a trước nghề nghiệp số ít.', 'grammar', 'lesson-6', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 1, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (61, 86, 9, 'Điền từ: She ___ a doctor.', 'multiple_choice', 'am', 'is', 'are', 'not', 'is', 'B', 'She đi với is.', 'fill-blank', 'lesson-6', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 2, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (62, 86, 9, 'Chọn mạo từ đúng: He is ___ engineer.', 'multiple_choice', 'a', 'an', 'the', 'không dùng mạo từ', 'an', 'B', 'Engineer bắt đầu bằng âm nguyên âm nên dùng an.', 'article', 'lesson-6', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 3, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (63, 86, 9, 'Câu nào dùng đúng a/an?', 'multiple_choice', 'She is an teacher.', 'He is a engineer.', 'She is a doctor.', 'I am an student.', 'She is a doctor.', 'C', 'Doctor bắt đầu bằng âm phụ âm nên dùng a.', 'article', 'lesson-6', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 4, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (64, 86, 9, 'Sắp xếp đúng: happy / are / We', 'multiple_choice', 'Happy we are.', 'We happy are.', 'We are happy.', 'Are we happy.', 'We are happy.', 'C', 'Câu khẳng định có thứ tự Subject + are + adjective.', 'word-order', 'lesson-6', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 5, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (65, 86, 9, 'Sửa lỗi: She teacher.', 'multiple_choice', 'She is a teacher.', 'She are teacher.', 'She am a teacher.', 'She a teacher is.', 'She is a teacher.', 'A', 'Không được bỏ is và cần a trước teacher.', 'error-correction', 'lesson-6', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 6, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (66, 87, 9, 'Công thức câu phủ định đúng là gì?', 'multiple_choice', 'Subject + not + be', 'Subject + am/is/are + not + complement', 'Not + subject + complement', 'Subject + complement + not', 'Subject + am/is/are + not + complement', 'B', 'Not đứng sau am, is hoặc are.', 'grammar', 'lesson-7', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 1, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (67, 87, 9, 'Đổi sang phủ định: I am a teacher.', 'multiple_choice', 'I not a teacher.', 'I am not a teacher.', 'I is not a teacher.', 'Not I am a teacher.', 'I am not a teacher.', 'B', 'Đặt not sau am.', 'negative', 'lesson-7', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 2, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (68, 87, 9, 'Dạng viết tắt của is not là gì?', 'multiple_choice', 'is\'t', 'isn\'t', 'aren\'t', 'amn\'t', 'isn\'t', 'B', 'Is not được viết tắt thành isn\'t.', 'contraction', 'lesson-7', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 3, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (69, 87, 9, 'Dạng viết tắt của are not là gì?', 'multiple_choice', 'aren\'t', 'isn\'t', 'are\'t', 'amn\'t', 'aren\'t', 'A', 'Are not được viết tắt thành aren\'t.', 'contraction', 'lesson-7', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 4, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (70, 87, 9, 'Câu nào đúng?', 'multiple_choice', 'She not is tired.', 'She is not tired.', 'She are not tired.', 'She not tired.', 'She is not tired.', 'B', 'She đi với is và not đứng sau is.', 'negative', 'lesson-7', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 5, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (71, 87, 9, 'Cách nói thông dụng của I am not là gì?', 'multiple_choice', 'I amn\'t', 'I\'m not', 'I isn\'t', 'I aren\'t', 'I\'m not', 'B', 'Tiếng Anh thông dụng dùng I\'m not, không dùng amn\'t.', 'contraction', 'lesson-7', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 6, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (72, 88, 9, 'Đổi thành câu hỏi: You are a student.', 'multiple_choice', 'You are a student?', 'Are you a student?', 'Is you a student?', 'Do you are a student?', 'Are you a student?', 'B', 'Đưa are lên trước chủ ngữ you.', 'question', 'lesson-8', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 1, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (73, 88, 9, 'Đổi thành câu hỏi: She is a doctor.', 'multiple_choice', 'Is she a doctor?', 'She is a doctor?', 'Are she a doctor?', 'Does she is a doctor?', 'Is she a doctor?', 'A', 'Đưa is lên trước chủ ngữ she.', 'question', 'lesson-8', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 2, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (74, 88, 9, 'Trả lời khẳng định: Are you a student?', 'multiple_choice', 'Yes, I\'m.', 'Yes, I am.', 'Yes, you are.', 'Yes, I is.', 'Yes, I am.', 'B', 'Câu trả lời ngắn dùng Yes, I am, không dùng Yes, I\'m.', 'short-answer', 'lesson-8', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 3, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (75, 88, 9, 'Trả lời phủ định: Is she a teacher?', 'multiple_choice', 'No, she not.', 'No, she aren\'t.', 'No, she isn\'t.', 'No, she\'s.', 'No, she isn\'t.', 'C', 'She dùng is; dạng phủ định ngắn là isn\'t.', 'short-answer', 'lesson-8', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 4, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (76, 88, 9, 'Câu hỏi nào đúng?', 'multiple_choice', 'Are they students?', 'Is they students?', 'They are students?', 'Do they are students?', 'Are they students?', 'A', 'They đi với are và are được đưa lên đầu câu.', 'question', 'lesson-8', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 5, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (77, 88, 9, 'Trả lời đúng cho Are they doctors? là gì?', 'multiple_choice', 'Yes, they is.', 'Yes, they\'re.', 'Yes, they are.', 'Yes, are they.', 'Yes, they are.', 'C', 'Câu trả lời ngắn đầy đủ là Yes, they are.', 'short-answer', 'lesson-8', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 6, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (78, 89, 9, 'Câu nào dùng để giới thiệu tên?', 'multiple_choice', 'My name is Nam.', 'I from Hanoi.', 'I twenty years old.', 'I a student.', 'My name is Nam.', 'A', 'My name is + tên dùng để giới thiệu tên.', 'introduction', 'lesson-9', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 1, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (79, 89, 9, 'Hoàn thành: I ___ twenty years old.', 'multiple_choice', 'am', 'is', 'are', 'be', 'am', 'A', 'Chủ ngữ I đi với am.', 'age', 'lesson-9', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 2, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (80, 89, 9, 'Câu nào nói quê quán đúng?', 'multiple_choice', 'I am from Hanoi.', 'I is from Hanoi.', 'I from am Hanoi.', 'I am Hanoi from.', 'I am from Hanoi.', 'A', 'Cấu trúc là I am from + địa điểm.', 'origin', 'lesson-9', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 3, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (81, 89, 9, 'Câu nào nói nghề nghiệp đúng?', 'multiple_choice', 'I am student.', 'I am a student.', 'I is a student.', 'I a student am.', 'I am a student.', 'B', 'Cần am và a trước nghề nghiệp số ít.', 'job', 'lesson-9', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 4, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (82, 89, 9, 'Câu nào dùng đúng an?', 'multiple_choice', 'I am an teacher.', 'I am an doctor.', 'I am an engineer.', 'I am an student.', 'I am an engineer.', 'C', 'Engineer bắt đầu bằng âm nguyên âm.', 'article', 'lesson-9', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 5, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (83, 89, 9, 'Câu kết thúc phù hợp khi làm quen là gì?', 'multiple_choice', 'Spell your name.', 'Nice to meet you.', 'I am from Hanoi.', 'I am twenty.', 'Nice to meet you.', 'B', 'Nice to meet you có nghĩa là rất vui được gặp bạn.', 'communication', 'lesson-9', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 6, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (84, 90, 9, 'Cách đánh vần đúng của Mai là gì?', 'multiple_choice', 'M-I-A', 'M-A-I', 'A-M-I', 'M-A-E', 'M-A-I', 'B', 'Mai gồm M, A và I theo đúng thứ tự.', 'review', 'lesson-10', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 1, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (85, 90, 9, 'Chữ nào là nguyên âm?', 'multiple_choice', 'B', 'T', 'E', 'M', 'E', 'C', 'E là một trong năm nguyên âm.', 'review', 'lesson-10', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 2, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (86, 90, 9, 'Lời chào buổi sáng là gì?', 'multiple_choice', 'Good morning.', 'Good evening.', 'Goodbye.', 'See you.', 'Good morning.', 'A', 'Good morning dùng vào buổi sáng.', 'review', 'lesson-10', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 3, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (87, 90, 9, 'Đại từ thay cho Lan là gì?', 'multiple_choice', 'he', 'she', 'it', 'they', 'she', 'B', 'Lan là một người nữ nên dùng she.', 'review', 'lesson-10', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 4, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (88, 90, 9, 'Chọn từ đúng: He ___ Tom.', 'multiple_choice', 'am', 'is', 'are', 'not', 'is', 'B', 'He đi với is.', 'review', 'lesson-10', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 5, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (89, 90, 9, 'Câu khẳng định nào đúng?', 'multiple_choice', 'They is students.', 'They are students.', 'They am students.', 'They students.', 'They are students.', 'B', 'They đi với are.', 'review', 'lesson-10', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 6, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (90, 90, 9, 'Câu phủ định nào đúng?', 'multiple_choice', 'She not a doctor.', 'She is not a doctor.', 'She are not a doctor.', 'Not she is a doctor.', 'She is not a doctor.', 'B', 'Not đứng sau is.', 'review', 'lesson-10', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 7, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (91, 90, 9, 'Câu hỏi nào đúng?', 'multiple_choice', 'You are a student?', 'Are you a student?', 'Is you a student?', 'Do you are a student?', 'Are you a student?', 'B', 'Đưa are lên trước you.', 'review', 'lesson-10', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 8, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (92, 90, 9, 'Trả lời đúng cho Is he a teacher? là gì?', 'multiple_choice', 'Yes, he is.', 'Yes, he\'s.', 'Yes, he are.', 'Yes, is he.', 'Yes, he is.', 'A', 'Câu trả lời ngắn là Yes, he is.', 'review', 'lesson-10', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 9, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (93, 90, 9, 'Câu giới thiệu bản thân nào đúng?', 'multiple_choice', 'I am from Vietnam.', 'I is from Vietnam.', 'I from Vietnam.', 'I are Vietnam.', 'I am from Vietnam.', 'A', 'Cấu trúc đúng là I am from + địa điểm.', 'review', 'lesson-10', 'BEGINNER', '2026-07-20 00:05:12', '2026-07-20 00:05:12', 10, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (94, 3, 2, 'Từ nào dưới đây là danh từ chỉ người?', 'multiple_choice', 'teacher', 'happy', 'is', 'blue', 'teacher', 'A', 'Teacher gọi tên một người làm công việc dạy học, vì vậy đây là danh từ chỉ người.', 'noun', 'unit-2,lesson-1,person', 'BEGINNER', '2026-07-20 01:34:00', '2026-07-20 01:34:00', 1, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (95, 3, 2, 'Book thuộc nhóm danh từ nào?', 'multiple_choice', 'Người', 'Đồ vật', 'Nơi chốn', 'Hoạt động', 'Đồ vật', 'B', 'Book là quyển sách, một đồ vật quen thuộc.', 'noun', 'unit-2,lesson-1,thing', 'BEGINNER', '2026-07-20 01:34:00', '2026-07-20 01:34:00', 2, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (96, 3, 2, 'School thuộc nhóm danh từ nào?', 'multiple_choice', 'Người', 'Đồ vật', 'Nơi chốn', 'Màu sắc', 'Nơi chốn', 'C', 'School là trường học, một nơi chốn.', 'noun', 'unit-2,lesson-1,place', 'BEGINNER', '2026-07-20 01:34:00', '2026-07-20 01:34:00', 3, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (97, 3, 2, 'Trong câu “She is a student.”, từ nào là danh từ?', 'multiple_choice', 'She', 'is', 'a', 'student', 'student', 'D', 'Student gọi tên một người học nên là danh từ.', 'noun-identification', 'unit-2,lesson-1,person', 'BEGINNER', '2026-07-20 01:34:00', '2026-07-20 01:34:00', 4, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (98, 3, 2, 'Trong câu “It is a pen.”, từ nào gọi tên đồ vật?', 'multiple_choice', 'It', 'is', 'a', 'pen', 'pen', 'D', 'Pen gọi tên một đồ vật dùng để viết.', 'noun-identification', 'unit-2,lesson-1,thing', 'BEGINNER', '2026-07-20 01:34:00', '2026-07-20 01:34:00', 5, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (99, 3, 2, 'Nhóm nào gồm một người, một đồ vật và một nơi chốn theo đúng thứ tự?', 'multiple_choice', 'teacher – book – classroom', 'book – teacher – classroom', 'classroom – book – teacher', 'teacher – classroom – book', 'teacher – book – classroom', 'A', 'Teacher là người, book là đồ vật và classroom là nơi chốn.', 'classification', 'unit-2,lesson-1,person-thing-place', 'BEGINNER', '2026-07-20 01:34:00', '2026-07-20 01:34:00', 6, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (100, 3, 2, 'Từ nào KHÔNG phải là danh từ trong các lựa chọn sau?', 'multiple_choice', 'bag', 'home', 'teacher', 'happy', 'happy', 'D', 'Happy diễn tả trạng thái vui; bag, home và teacher đều gọi tên vật, nơi hoặc người.', 'noun-identification', 'unit-2,lesson-1,contrast', 'BEGINNER', '2026-07-20 01:34:00', '2026-07-20 01:34:00', 7, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (101, 3, 2, 'Lan đang ở lớp học. Từ tiếng Anh nào gọi tên nơi Lan đang học?', 'multiple_choice', 'student', 'pen', 'classroom', 'teacher', 'classroom', 'C', 'Classroom có nghĩa là phòng học, một nơi chốn quen thuộc.', 'context', 'unit-2,lesson-1,place', 'BEGINNER', '2026-07-20 01:34:00', '2026-07-20 01:34:00', 8, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (102, 5, 3, 'Từ nào dưới đây là tính từ?', 'multiple_choice', 'teacher', 'school', 'tall', 'book', 'tall', 'C', 'Tall có nghĩa là cao và dùng để miêu tả một người hoặc vật, vì vậy tall là tính từ.', 'adjective', 'unit-3,lesson-1,identification', 'BEGINNER', '2026-07-20 02:00:00', '2026-07-20 02:00:00', 1, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (103, 5, 3, 'Trong câu “Nam is tall.”, từ nào miêu tả Nam?', 'multiple_choice', 'Nam', 'is', 'tall', 'Không có từ nào', 'tall', 'C', 'Tall cho biết Nam có đặc điểm cao nên đây là tính từ.', 'adjective-identification', 'unit-3,lesson-1,to-be', 'BEGINNER', '2026-07-20 02:00:00', '2026-07-20 02:00:00', 2, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (104, 5, 3, 'Cặp nào gồm một danh từ rồi đến một tính từ?', 'multiple_choice', 'student – young', 'happy – school', 'kind – teacher', 'tall – book', 'student – young', 'A', 'Student gọi tên người học nên là danh từ; young miêu tả độ tuổi nên là tính từ.', 'noun-vs-adjective', 'unit-3,lesson-1,comparison', 'BEGINNER', '2026-07-20 02:00:00', '2026-07-20 02:00:00', 3, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (105, 5, 3, 'Trong câu “Lan is a student. She is friendly.”, từ nào là tính từ?', 'multiple_choice', 'Lan', 'student', 'She', 'friendly', 'friendly', 'D', 'Student gọi tên một người nên là danh từ; friendly miêu tả tính cách nên là tính từ.', 'noun-vs-adjective', 'unit-3,lesson-1,comparison', 'BEGINNER', '2026-07-20 02:00:00', '2026-07-20 02:00:00', 4, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (106, 5, 3, 'Mai luôn mỉm cười và vui vẻ. Tính từ nào phù hợp nhất?', 'multiple_choice', 'happy', 'book', 'teacher', 'home', 'happy', 'A', 'Happy miêu tả trạng thái vui vẻ của Mai.', 'context', 'unit-3,lesson-1,feeling', 'BEGINNER', '2026-07-20 02:00:00', '2026-07-20 02:00:00', 5, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (107, 5, 3, 'Nhóm nào gồm toàn tính từ?', 'multiple_choice', 'tall – young – kind', 'teacher – student – friend', 'book – pen – bag', 'school – classroom – home', 'tall – young – kind', 'A', 'Tall, young và kind đều dùng để miêu tả đặc điểm của người.', 'classification', 'unit-3,lesson-1,adjectives', 'BEGINNER', '2026-07-20 02:00:00', '2026-07-20 02:00:00', 6, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (108, 5, 3, 'Chọn câu dùng to be để miêu tả một người.', 'multiple_choice', 'He is kind.', 'He a teacher.', 'Kind he.', 'He book.', 'He is kind.', 'A', 'He is kind dùng is đã học ở Unit 1 và kind để miêu tả tính cách.', 'to-be-review', 'unit-3,lesson-1,to-be', 'BEGINNER', '2026-07-20 02:00:00', '2026-07-20 02:00:00', 7, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (109, 5, 3, 'Điều nào đúng về tính từ?', 'multiple_choice', 'Tính từ dùng để gọi tên người, vật hoặc nơi.', 'Tính từ dùng để miêu tả người hoặc vật.', 'Tính từ luôn là tên riêng.', 'Tính từ là một con số.', 'Tính từ dùng để miêu tả người hoặc vật.', 'B', 'Tính từ cung cấp thêm thông tin về đặc điểm, trạng thái hoặc tính cách.', 'theory', 'unit-3,lesson-1,definition', 'BEGINNER', '2026-07-20 02:00:00', '2026-07-20 02:00:00', 8, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (110, 31, 4, 'Từ nào dưới đây là động từ?', 'multiple_choice', 'student', 'happy', 'read', 'school', 'read', 'C', 'Read diễn tả hành động đọc nên là động từ.', 'verb', 'unit-4,lesson-1,identification', 'BEGINNER', '2026-07-20 02:30:00', '2026-07-20 02:30:00', 1, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (111, 31, 4, 'Trong câu “I cook.”, từ nào chỉ hành động?', 'multiple_choice', 'I', 'cook', 'Cả I và cook', 'Không có từ nào', 'cook', 'B', 'Cook diễn tả hành động nấu ăn nên là động từ.', 'verb-identification', 'unit-4,lesson-1,action', 'BEGINNER', '2026-07-20 02:30:00', '2026-07-20 02:30:00', 2, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (112, 31, 4, 'Cặp nào gồm một danh từ rồi đến một động từ?', 'multiple_choice', 'book – read', 'happy – student', 'cook – kind', 'study – school', 'book – read', 'A', 'Book gọi tên một đồ vật nên là danh từ; read diễn tả hành động đọc nên là động từ.', 'noun-vs-verb', 'unit-4,lesson-1,comparison', 'BEGINNER', '2026-07-20 02:30:00', '2026-07-20 02:30:00', 3, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (113, 31, 4, 'Trong ba từ “student – happy – study”, thứ tự loại từ đúng là gì?', 'multiple_choice', 'Danh từ – tính từ – động từ', 'Tính từ – danh từ – động từ', 'Động từ – tính từ – danh từ', 'Danh từ – động từ – tính từ', 'Danh từ – tính từ – động từ', 'A', 'Student gọi tên người học, happy miêu tả trạng thái và study diễn tả hành động học.', 'word-class', 'unit-4,lesson-1,noun-adjective-verb', 'BEGINNER', '2026-07-20 02:30:00', '2026-07-20 02:30:00', 4, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (114, 31, 4, 'Nam đang dùng bàn chải làm sạch răng. Động từ phù hợp là gì?', 'multiple_choice', 'brush', 'read', 'cook', 'study', 'brush', 'A', 'Brush có nghĩa là chải; brush my teeth là đánh răng.', 'context', 'unit-4,lesson-1,daily-action', 'BEGINNER', '2026-07-20 02:30:00', '2026-07-20 02:30:00', 5, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (115, 31, 4, 'Nhóm nào gồm toàn động từ?', 'multiple_choice', 'study – work – read', 'student – teacher – friend', 'happy – kind – tall', 'school – home – classroom', 'study – work – read', 'A', 'Study, work và read đều diễn tả hành động.', 'classification', 'unit-4,lesson-1,verbs', 'BEGINNER', '2026-07-20 02:30:00', '2026-07-20 02:30:00', 6, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (116, 31, 4, 'Chọn câu đơn giản nói về một hành động.', 'multiple_choice', 'I study.', 'I am student.', 'Happy I.', 'I a school.', 'I study.', 'A', 'I study có chủ ngữ I và động từ study để nói hành động học.', 'simple-sentence', 'unit-4,lesson-1,basic-use', 'BEGINNER', '2026-07-20 02:30:00', '2026-07-20 02:30:00', 7, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (117, 31, 4, 'Điều nào đúng về động từ?', 'multiple_choice', 'Động từ dùng để gọi tên người hoặc vật.', 'Động từ dùng để miêu tả màu sắc.', 'Động từ thường cho biết một hành động.', 'Động từ luôn là tên địa điểm.', 'Động từ thường cho biết một hành động.', 'C', 'Trong bài này, động từ được hiểu đơn giản là từ chỉ hành động như read, cook hoặc study.', 'theory', 'unit-4,lesson-1,definition', 'BEGINNER', '2026-07-20 02:30:00', '2026-07-20 02:30:00', 8, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (118, 41, 5, 'Trong câu “The book is on the table.”, từ nào chỉ vị trí?', 'multiple_choice', 'book', 'is', 'on', 'table', 'on', 'C', 'On cho biết quyển sách ở phía trên và tiếp xúc với mặt bàn.', 'preposition', 'unit-5,lesson-1,identification', 'BEGINNER', '2026-07-20 03:00:00', '2026-07-20 03:00:00', 1, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (119, 41, 5, 'Quyển sách nằm trên mặt bàn. Chọn từ phù hợp: The book is ___ the table.', 'multiple_choice', 'in', 'on', 'under', 'book', 'on', 'B', 'Dùng on khi đồ vật ở trên và chạm vào một bề mặt.', 'position', 'unit-5,lesson-1,on', 'BEGINNER', '2026-07-20 03:00:00', '2026-07-20 03:00:00', 2, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (120, 41, 5, 'Con mèo ở phía dưới chiếc ghế. Chọn câu đúng.', 'multiple_choice', 'The cat is in the chair.', 'The cat is on the chair.', 'The cat is under the chair.', 'The chair is under the cat.', 'The cat is under the chair.', 'C', 'Under diễn tả vị trí thấp hơn hoặc ở phía dưới vật khác.', 'position', 'unit-5,lesson-1,under', 'BEGINNER', '2026-07-20 03:00:00', '2026-07-20 03:00:00', 3, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (121, 41, 5, 'Cây bút ở bên trong chiếc túi. Chọn từ phù hợp: The pen is ___ the bag.', 'multiple_choice', 'in', 'on', 'under', 'table', 'in', 'A', 'In cho biết cây bút nằm bên trong chiếc túi.', 'position', 'unit-5,lesson-1,in', 'BEGINNER', '2026-07-20 03:00:00', '2026-07-20 03:00:00', 4, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (122, 41, 5, 'Giới từ chỉ vị trí giúp trả lời câu hỏi nào?', 'multiple_choice', 'Đồ vật ở đâu?', 'Đồ vật có màu gì?', 'Ai đang hành động?', 'Có bao nhiêu đồ vật?', 'Đồ vật ở đâu?', 'A', 'Giới từ chỉ vị trí giúp nói một người hoặc đồ vật ở đâu so với vật khác.', 'theory', 'unit-5,lesson-1,function', 'BEGINNER', '2026-07-20 03:00:00', '2026-07-20 03:00:00', 5, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (123, 41, 5, 'Nhóm nào gồm toàn giới từ chỉ vị trí?', 'multiple_choice', 'in – on – under', 'book – table – chair', 'happy – tall – kind', 'read – cook – study', 'in – on – under', 'A', 'In, on và under đều cho biết mối quan hệ vị trí.', 'classification', 'unit-5,lesson-1,prepositions', 'BEGINNER', '2026-07-20 03:00:00', '2026-07-20 03:00:00', 6, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (124, 41, 5, 'Cặp nào gồm một danh từ rồi đến một giới từ?', 'multiple_choice', 'table – under', 'on – book', 'in – happy', 'read – chair', 'table – under', 'A', 'Table gọi tên đồ vật nên là danh từ; under cho biết vị trí nên là giới từ.', 'word-class', 'unit-5,lesson-1,noun-preposition', 'BEGINNER', '2026-07-20 03:00:00', '2026-07-20 03:00:00', 7, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (125, 41, 5, 'Đọc tình huống: The book is on the table. Where is the book?', 'multiple_choice', 'It is on the table.', 'It is under the chair.', 'It is in the bag.', 'It is a book.', 'It is on the table.', 'A', 'Câu đầu cho biết quyển sách nằm trên bàn.', 'reading', 'unit-5,lesson-1,comprehension', 'BEGINNER', '2026-07-20 03:00:00', '2026-07-20 03:00:00', 8, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (126, 51, 6, 'Từ nào là danh từ có thể đếm trực tiếp từng đơn vị?', 'multiple_choice', 'apple', 'happy', 'eat', 'cheap', 'apple', 'A', 'Ta có thể đếm one apple, two apples, three apples nên apple là danh từ đếm được.', 'countable-noun', 'unit-6,lesson-1,identification', 'BEGINNER', '2026-07-20 03:30:00', '2026-07-20 03:30:00', 1, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (127, 51, 6, 'Cách nói nào đúng?', 'multiple_choice', 'one bananas', 'one banana', 'two banana', 'three banana', 'one banana', 'B', 'Sau one dùng danh từ số ít: one banana.', 'singular', 'unit-6,lesson-1,review', 'BEGINNER', '2026-07-20 03:30:00', '2026-07-20 03:30:00', 2, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (128, 51, 6, 'Chọn cụm từ đúng để nói “một quả trứng”.', 'multiple_choice', 'a egg', 'an egg', 'one eggs', 'an eggs', 'an egg', 'B', 'Egg bắt đầu bằng âm nguyên âm nên dùng an; một đồ vật dùng danh từ số ít.', 'article-review', 'unit-6,lesson-1,a-an', 'BEGINNER', '2026-07-20 03:30:00', '2026-07-20 03:30:00', 3, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (129, 51, 6, 'Dạng số nhiều đúng của egg là gì?', 'multiple_choice', 'eggs', 'egges', 'eggses', 'egg', 'eggs', 'A', 'Egg là danh từ đếm được; dạng số nhiều thông thường thêm s: eggs.', 'plural-review', 'unit-6,lesson-1,plural', 'BEGINNER', '2026-07-20 03:30:00', '2026-07-20 03:30:00', 4, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (130, 51, 6, 'Nhóm nào gồm toàn danh từ đếm được?', 'multiple_choice', 'apple – banana – egg', 'happy – kind – tall', 'eat – cook – read', 'in – on – under', 'apple – banana – egg', 'A', 'Apple, banana và egg đều có thể được đếm từng quả hoặc từng đơn vị.', 'classification', 'unit-6,lesson-1,countable-food', 'BEGINNER', '2026-07-20 03:30:00', '2026-07-20 03:30:00', 5, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (131, 51, 6, 'Điền từ đúng: three ___.', 'multiple_choice', 'orange', 'oranges', 'an orange', 'a oranges', 'oranges', 'B', 'Sau số lượng lớn hơn một, dùng danh từ số nhiều: three oranges.', 'quantity', 'unit-6,lesson-1,plural', 'BEGINNER', '2026-07-20 03:30:00', '2026-07-20 03:30:00', 6, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (132, 51, 6, 'Vì sao bottle, cup và bowl là danh từ đếm được?', 'multiple_choice', 'Vì có thể đếm one bottle, two cups, three bowls.', 'Vì chúng là tính từ.', 'Vì chúng không có số nhiều.', 'Vì chúng luôn đứng sau to be.', 'Vì có thể đếm one bottle, two cups, three bowls.', 'A', 'Chai, cốc và bát là các vật riêng biệt nên có thể đếm trực tiếp.', 'container', 'unit-6,lesson-1,countable-object', 'BEGINNER', '2026-07-20 03:30:00', '2026-07-20 03:30:00', 7, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (133, 51, 6, 'Điều nào đúng về danh từ đếm được?', 'multiple_choice', 'Có thể đếm từng người hoặc vật bằng số.', 'Không bao giờ có dạng số nhiều.', 'Luôn là động từ chỉ hành động.', 'Chỉ dùng để miêu tả tính cách.', 'Có thể đếm từng người hoặc vật bằng số.', 'A', 'Danh từ đếm được chỉ người hoặc vật có thể tách thành từng đơn vị để đếm.', 'theory', 'unit-6,lesson-1,definition', 'BEGINNER', '2026-07-20 03:30:00', '2026-07-20 03:30:00', 8, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (134, 61, 7, 'Dạng -ing đúng của play là gì?', 'multiple_choice', 'plaing', 'playying', 'playing', 'playeing', 'playing', 'C', 'Play không kết thúc bằng e câm và không cần gấp đôi phụ âm; chỉ thêm ing: playing.', 'verb-ing', 'unit-7,lesson-1,add-ing', 'BEGINNER', '2026-07-20 04:00:00', '2026-07-20 04:00:00', 1, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (135, 61, 7, 'Dạng -ing đúng của make là gì?', 'multiple_choice', 'makeing', 'making', 'makking', 'makeeing', 'making', 'B', 'Make kết thúc bằng e câm nên bỏ e rồi thêm ing: make → making.', 'verb-ing', 'unit-7,lesson-1,drop-e', 'BEGINNER', '2026-07-20 04:00:00', '2026-07-20 04:00:00', 2, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (136, 61, 7, 'Dạng -ing đúng của run là gì?', 'multiple_choice', 'runing', 'running', 'runeing', 'runnning', 'running', 'B', 'Run là động từ ngắn có dạng phụ âm – nguyên âm – phụ âm, nên gấp đôi n rồi thêm ing.', 'verb-ing', 'unit-7,lesson-1,double-consonant', 'BEGINNER', '2026-07-20 04:00:00', '2026-07-20 04:00:00', 3, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (137, 61, 7, 'Chọn cách biến đổi đúng.', 'multiple_choice', 'write → writeing', 'write → writing', 'write → writting', 'write → writeeing', 'write → writing', 'B', 'Write kết thúc bằng e câm nên bỏ e rồi thêm ing.', 'verb-ing', 'unit-7,lesson-1,drop-e', 'BEGINNER', '2026-07-20 04:00:00', '2026-07-20 04:00:00', 4, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (138, 61, 7, 'Dạng -ing đúng của swim là gì?', 'multiple_choice', 'swiming', 'swimming', 'swimeing', 'swimmimg', 'swimming', 'B', 'Swim là động từ ngắn có dạng phụ âm – nguyên âm – phụ âm, nên gấp đôi m rồi thêm ing.', 'verb-ing', 'unit-7,lesson-1,double-consonant', 'BEGINNER', '2026-07-20 04:00:00', '2026-07-20 04:00:00', 5, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (139, 61, 7, 'Động từ lie đổi sang dạng -ing như thế nào?', 'multiple_choice', 'lieing', 'liing', 'lying', 'lieying', 'lying', 'C', 'Động từ kết thúc bằng ie đổi ie thành y rồi thêm ing: lie → lying.', 'verb-ing', 'unit-7,lesson-1,ie-to-y', 'BEGINNER', '2026-07-20 04:00:00', '2026-07-20 04:00:00', 6, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (140, 61, 7, 'Bảng biến đổi nào hoàn toàn đúng?', 'multiple_choice', 'play → playing; make → making; run → running', 'play → plaing; make → makeing; run → runing', 'play → playying; make → makking; run → rune', 'play → played; make → made; run → ran', 'play → playing; make → making; run → running', 'A', 'Ba dạng đúng đại diện cho ba quy tắc: thêm ing, bỏ e và gấp đôi phụ âm cuối.', 'comparison', 'unit-7,lesson-1,required-table', 'BEGINNER', '2026-07-20 04:00:00', '2026-07-20 04:00:00', 7, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (141, 61, 7, 'Bài 1 tập trung vào nội dung nào?', 'multiple_choice', 'Cách tạo dạng động từ thêm ing.', 'Toàn bộ câu hỏi hiện tại tiếp diễn.', 'Cách dùng can và can’t.', 'Cách phân biệt hiện tại đơn và quá khứ đơn.', 'Cách tạo dạng động từ thêm ing.', 'A', 'Bài này chỉ học cách viết dạng -ing; cấu trúc hiện tại tiếp diễn với am/is/are thuộc Bài 2.', 'theory', 'unit-7,lesson-1,scope', 'BEGINNER', '2026-07-20 04:00:00', '2026-07-20 04:00:00', 8, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (142, 71, 8, 'Chọn từ đúng: I ___ happy yesterday.', 'multiple_choice', 'am', 'is', 'was', 'were', 'was', 'C', 'I đi với am ở hiện tại và was ở quá khứ.', 'was-were', 'unit-8,lesson-1,i-was', 'BEGINNER', '2026-07-20 04:30:00', '2026-07-20 04:30:00', 1, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (143, 71, 8, 'Chọn từ đúng: She ___ at home last night.', 'multiple_choice', 'was', 'were', 'are', 'am', 'was', 'A', 'She đi với is ở hiện tại và was ở quá khứ.', 'was-were', 'unit-8,lesson-1,she-was', 'BEGINNER', '2026-07-20 04:30:00', '2026-07-20 04:30:00', 2, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (144, 71, 8, 'Chọn từ đúng: They ___ at school yesterday.', 'multiple_choice', 'was', 'were', 'is', 'am', 'were', 'B', 'They đi với are ở hiện tại và were ở quá khứ.', 'was-were', 'unit-8,lesson-1,they-were', 'BEGINNER', '2026-07-20 04:30:00', '2026-07-20 04:30:00', 3, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (145, 71, 8, 'Bảng chuyển đổi nào đúng?', 'multiple_choice', 'am/is → was; are → were', 'am/is → were; are → was', 'am → are; is → were', 'was → am; were → is', 'am/is → was; are → were', 'A', 'Ở quá khứ, am và is đổi thành was; are đổi thành were.', 'comparison', 'unit-8,lesson-1,required-table', 'BEGINNER', '2026-07-20 04:30:00', '2026-07-20 04:30:00', 4, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (146, 71, 8, 'Câu nào nói về hiện tại?', 'multiple_choice', 'I am busy today.', 'I was busy yesterday.', 'They were tired last night.', 'She was at home last week.', 'I am busy today.', 'A', 'Am và today cho biết câu đang nói về hiện tại.', 'present-vs-past', 'unit-8,lesson-1,present', 'BEGINNER', '2026-07-20 04:30:00', '2026-07-20 04:30:00', 5, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (147, 71, 8, 'Dạng phủ định đúng của “He was tired.” là gì?', 'multiple_choice', 'He not was tired.', 'He was not tired.', 'He were not tired.', 'He did not tired.', 'He was not tired.', 'B', 'Với to be quá khứ, đặt not sau was: He was not tired.', 'negative', 'unit-8,lesson-1,was-not', 'BEGINNER', '2026-07-20 04:30:00', '2026-07-20 04:30:00', 6, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (148, 71, 8, 'Câu hỏi nào đúng?', 'multiple_choice', 'Was she at school yesterday?', 'Did she was at school yesterday?', 'She was at school yesterday?', 'Were she at school yesterday?', 'Was she at school yesterday?', 'A', 'Với she, đưa was lên trước chủ ngữ để tạo câu hỏi.', 'question', 'unit-8,lesson-1,was-question', 'BEGINNER', '2026-07-20 04:30:00', '2026-07-20 04:30:00', 7, 1.00, 'EASY', NULL, NULL, 1);
INSERT INTO `exercises` VALUES (149, 71, 8, 'Chọn câu đúng về một nhóm người trong quá khứ.', 'multiple_choice', 'We was happy yesterday.', 'We were happy yesterday.', 'We are happy yesterday.', 'We am happy yesterday.', 'We were happy yesterday.', 'B', 'We đi với were khi nói về quá khứ.', 'was-were', 'unit-8,lesson-1,we-were', 'BEGINNER', '2026-07-20 04:30:00', '2026-07-20 04:30:00', 8, 1.00, 'EASY', NULL, NULL, 1);

-- ----------------------------
-- Table structure for flyway_schema_history
-- ----------------------------
DROP TABLE IF EXISTS `flyway_schema_history`;
CREATE TABLE `flyway_schema_history`  (
  `installed_rank` int NOT NULL,
  `version` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `script` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `checksum` int NULL DEFAULT NULL,
  `installed_by` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `installed_on` timestamp NOT NULL DEFAULT current_timestamp(),
  `execution_time` int NOT NULL,
  `success` tinyint(1) NOT NULL,
  PRIMARY KEY (`installed_rank`) USING BTREE,
  INDEX `flyway_schema_history_s_idx`(`success` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of flyway_schema_history
-- ----------------------------
INSERT INTO `flyway_schema_history` VALUES (1, '0', '<< Flyway Baseline >>', 'BASELINE', '<< Flyway Baseline >>', NULL, 'root', '2026-08-22 09:57:10', 0, 1);
INSERT INTO `flyway_schema_history` VALUES (2, '2', 'fix customer reviews', 'SQL', 'V2__fix_customer_reviews.sql', -835146427, 'root', '2026-08-25 00:31:55', 20, 1);
INSERT INTO `flyway_schema_history` VALUES (3, '3', 'oauth login support', 'SQL', 'V3__oauth_login_support.sql', 496845218, 'root', '2026-08-25 00:31:55', 8, 1);
INSERT INTO `flyway_schema_history` VALUES (4, '4', 'secure customer reviews', 'SQL', 'V4__secure_customer_reviews.sql', -2028336674, 'root', '2026-08-27 01:47:08', 124, 1);
INSERT INTO `flyway_schema_history` VALUES (5, '5', 'add lesson video url', 'SQL', 'V5__add_lesson_video_url.sql', 2106085343, 'root', '2026-08-27 01:47:08', 10, 1);
INSERT INTO `flyway_schema_history` VALUES (6, '6', 'normalize user level groups', 'SQL', 'V6__normalize_user_level_groups.sql', 940904144, 'root', '2026-08-27 01:47:08', 21, 1);
INSERT INTO `flyway_schema_history` VALUES (7, '7', 'placement test database flow', 'SQL', 'V7__placement_test_database_flow.sql', 1037322974, 'root', '2026-08-27 01:47:08', 8, 1);
INSERT INTO `flyway_schema_history` VALUES (8, '8', 'notifications indexes', 'SQL', 'V8__notifications_indexes.sql', -1460977181, 'root', '2026-08-27 01:47:08', 4, 1);
INSERT INTO `flyway_schema_history` VALUES (9, '9', 'user delete data integrity', 'SQL', 'V9__user_delete_data_integrity.sql', -1353306018, 'root', '2026-08-27 01:47:08', 25, 1);
INSERT INTO `flyway_schema_history` VALUES (10, '10', 'document rag chunks', 'SQL', 'V10__document_rag_chunks.sql', 1685696055, 'root', '2026-08-27 02:36:20', 10, 1);
INSERT INTO `flyway_schema_history` VALUES (11, '11', 'canonical recognition level', 'SQL', 'V11__canonical_recognition_level.sql', 513632450, 'root', '2026-08-27 13:39:38', 9, 1);
INSERT INTO `flyway_schema_history` VALUES (12, '12', 'auto publish reviews and ai settings', 'SQL', 'V12__auto_publish_reviews_and_ai_settings.sql', -1673082183, 'root', '2026-08-27 13:39:38', 15, 1);
INSERT INTO `flyway_schema_history` VALUES (13, '13', 'harden password reset otp', 'SQL', 'V13__harden_password_reset_otp.sql', 1947948444, 'root', '2026-08-27 16:22:45', 18, 1);

-- ----------------------------
-- Table structure for grammars
-- ----------------------------
DROP TABLE IF EXISTS `grammars`;
CREATE TABLE `grammars`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `lesson_id` bigint NULL DEFAULT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `structure_text` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `explanation` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `example_sentence` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `created_at` datetime NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_grammars_lesson_id`(`lesson_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 56 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of grammars
-- ----------------------------
INSERT INTO `grammars` VALUES (37, 84, 'Đại từ nhân xưng làm chủ ngữ', 'I / you / he / she / it / we / they + động từ', 'Đại từ nhân xưng thay cho tên người hoặc vật và thường đứng ở vị trí chủ ngữ.', 'Nam → he; Mai → she; Nam and Mai → they.', '2026-07-20 00:05:12');
INSERT INTO `grammars` VALUES (38, 85, 'To be ở hiện tại', 'I + am; he/she/it + is; you/we/they + are', 'Am, is và are thay đổi theo chủ ngữ.', 'I am Nam. She is Mai. They are students.', '2026-07-20 00:05:12');
INSERT INTO `grammars` VALUES (39, 85, 'Dạng viết tắt của to be', 'I\'m; you\'re; he\'s; she\'s; it\'s; we\'re; they\'re', 'Dạng viết tắt thường dùng trong nói và văn viết thân mật.', 'I\'m Nam. She\'s Mai. They\'re students.', '2026-07-20 00:05:12');
INSERT INTO `grammars` VALUES (40, 86, 'Câu khẳng định với to be', 'Subject + am/is/are + complement', 'Dùng để giới thiệu hoặc mô tả người và vật.', 'I am Nam. She is a doctor. We are students.', '2026-07-20 00:05:12');
INSERT INTO `grammars` VALUES (41, 86, 'A và an trước nghề nghiệp', 'a + consonant sound; an + vowel sound', 'Danh từ nghề nghiệp số ít thường có a hoặc an.', 'He is a teacher. She is an engineer.', '2026-07-20 00:05:12');
INSERT INTO `grammars` VALUES (42, 87, 'Câu phủ định với to be', 'Subject + am/is/are + not + complement', 'Đặt not ngay sau am, is hoặc are.', 'I am not a teacher. She isn\'t tired. They aren\'t doctors.', '2026-07-20 00:05:12');
INSERT INTO `grammars` VALUES (43, 88, 'Câu hỏi Yes/No với to be', 'Am/Is/Are + subject + complement?', 'Đưa am, is hoặc are lên trước chủ ngữ.', 'Are you a student? Is she a doctor?', '2026-07-20 00:05:12');
INSERT INTO `grammars` VALUES (44, 88, 'Câu trả lời ngắn', 'Yes, subject + am/is/are. / No, subject + am/is/are + not.', 'Dùng đúng đại từ và to be trong câu trả lời.', 'Yes, I am. No, she isn\'t. Yes, they are.', '2026-07-20 00:05:12');
INSERT INTO `grammars` VALUES (45, 89, 'Giới thiệu tên', 'My name is + name. / I am + name.', 'Dùng để nói tên của bản thân.', 'My name is Mai. I am Mai.', '2026-07-20 00:05:12');
INSERT INTO `grammars` VALUES (46, 89, 'Giới thiệu tuổi', 'I am + number + years old.', 'Dùng to be để nói tuổi trong tiếng Anh.', 'I am twenty years old.', '2026-07-20 00:05:12');
INSERT INTO `grammars` VALUES (47, 89, 'Giới thiệu quê quán', 'I am from + place.', 'From đứng trước tên thành phố hoặc quốc gia.', 'I am from Hanoi, Vietnam.', '2026-07-20 00:05:12');
INSERT INTO `grammars` VALUES (48, 89, 'Giới thiệu nghề nghiệp', 'I am a/an + job.', 'Dùng a hoặc an trước nghề nghiệp số ít.', 'I am a student. I am an engineer.', '2026-07-20 00:05:12');
INSERT INTO `grammars` VALUES (49, 3, 'Danh từ chỉ người, đồ vật và nơi chốn', 'Noun = person / thing / place', 'Danh từ là từ dùng để gọi tên. Person là người, thing là đồ vật và place là nơi chốn. Ở bài này chỉ nhận biết từng danh từ đơn giản; quy tắc số nhiều sẽ học ở bài sau.', 'teacher = person; book = thing; school = place.', '2026-07-20 01:34:00');
INSERT INTO `grammars` VALUES (50, 5, 'Tính từ dùng để miêu tả', 'Noun = name; adjective = description', 'Danh từ dùng để gọi tên người, vật hoặc nơi; tính từ giúp người nghe hình dung đặc điểm, trạng thái hoặc tính cách. Bài này chỉ nhận biết chức năng miêu tả của tính từ. Vị trí của tính từ sẽ được học riêng ở Bài 2 và Bài 3.', 'Nam is a student. He is tall and friendly. Student là danh từ; tall và friendly là tính từ.', '2026-07-20 02:00:00');
INSERT INTO `grammars` VALUES (51, 31, 'Động từ chỉ hành động', 'Noun = name; adjective = description; verb = action', 'Danh từ gọi tên người, vật hoặc nơi; tính từ miêu tả; động từ cho biết người hoặc vật làm gì. Bài này chỉ nhận biết và dùng một số câu hành động rất đơn giản. Thì hiện tại đơn sẽ được học từ Bài 2.', 'Student là danh từ; happy là tính từ; study là động từ. I study. I read. I cook.', '2026-07-20 02:30:00');
INSERT INTO `grammars` VALUES (52, 41, 'Giới từ chỉ vị trí', 'Thing + is + preposition + place', 'Giới từ chỉ vị trí là từ nhỏ cho biết một người hoặc đồ vật ở đâu so với đồ vật hay nơi chốn khác. Bài này chỉ làm quen với in, on và under; Bài 2 sẽ giải thích kỹ cách dùng từng từ.', 'The pen is in the bag. The book is on the table. The cat is under the chair.', '2026-07-20 03:00:00');
INSERT INTO `grammars` VALUES (53, 51, 'Danh từ đếm được: số ít và số nhiều', 'one / a / an + singular countable noun; number greater than one + plural countable noun', 'Danh từ đếm được chỉ người hoặc vật có thể tách thành từng đơn vị để đếm. Kiến thức số ít, số nhiều và a/an được kế thừa từ Unit 2. Bài này chưa giải thích sâu danh từ không đếm được.', 'one apple; an egg; two bananas; three oranges; four cups.', '2026-07-20 03:30:00');
INSERT INTO `grammars` VALUES (54, 61, 'Quy tắc tạo dạng động từ thêm -ing', 'most verbs: verb + ing; final silent e: remove e + ing; short CVC verb: double final consonant + ing; final ie: change ie to y + ing', 'Dạng -ing được tạo theo hình thức của động từ gốc. Bài này chỉ học cách viết dạng từ; chưa học đầy đủ công thức hiện tại tiếp diễn với am, is và are.', 'play → playing; make → making; run → running; lie → lying.', '2026-07-20 04:00:00');
INSERT INTO `grammars` VALUES (55, 71, 'To be ở hiện tại và quá khứ: was/were', 'Present: I am; he/she/it is; you/we/they are. Past: I/he/she/it was; you/we/they were.', 'Was và were là dạng quá khứ của am, is và are. Am/is đổi thành was; are đổi thành were. Phủ định đặt not sau was/were; câu hỏi đưa was/were lên trước chủ ngữ.', 'I am happy today → I was happy yesterday. They are busy today → They were busy yesterday.', '2026-07-20 04:30:00');

-- ----------------------------
-- Table structure for learning_documents
-- ----------------------------
DROP TABLE IF EXISTS `learning_documents`;
CREATE TABLE `learning_documents`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NULL DEFAULT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `original_file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `file_url` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `file_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `file_size` bigint NULL DEFAULT NULL,
  `extracted_text` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'PROCESSED',
  `learning_level` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `is_system` tinyint(1) NULL DEFAULT 0,
  `uploaded_at` datetime NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_learning_documents_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_learning_documents_system_level`(`is_system` ASC, `learning_level` ASC, `uploaded_at` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of learning_documents
-- ----------------------------

-- ----------------------------
-- Table structure for learning_histories
-- ----------------------------
DROP TABLE IF EXISTS `learning_histories`;
CREATE TABLE `learning_histories`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `lesson_id` bigint NULL DEFAULT NULL,
  `document_id` bigint NULL DEFAULT NULL,
  `activity_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `duration_minutes` int NULL DEFAULT 0,
  `progress_percent` decimal(5, 2) NULL DEFAULT 0.00,
  `learned_at` datetime NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_learning_histories_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_learning_histories_lesson_id`(`lesson_id` ASC) USING BTREE,
  INDEX `idx_learning_histories_document_id`(`document_id` ASC) USING BTREE,
  CONSTRAINT `fk_learning_histories_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of learning_histories
-- ----------------------------

-- ----------------------------
-- Table structure for learning_level_groups
-- ----------------------------
DROP TABLE IF EXISTS `learning_level_groups`;
CREATE TABLE `learning_level_groups`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `min_score` int NULL DEFAULT 0,
  `max_score` int NULL DEFAULT 100,
  `created_at` datetime NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `code`(`code` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of learning_level_groups
-- ----------------------------
INSERT INTO `learning_level_groups` VALUES (1, 'BEGINNER', 'Mới bắt đầu', 'Nhóm dành cho người mới bắt đầu học tiếng Anh', 0, 11, '2026-06-04 23:40:35');
INSERT INTO `learning_level_groups` VALUES (2, 'RECOGNITION', 'Nhận biết', 'Nhóm dành cho người đã có khả năng nhận biết kiến thức tiếng Anh cơ bản', 12, 20, '2026-06-04 23:40:35');

-- ----------------------------
-- Table structure for learning_statistics
-- ----------------------------
DROP TABLE IF EXISTS `learning_statistics`;
CREATE TABLE `learning_statistics`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `statistic_date` date NOT NULL,
  `total_lessons_completed` int NULL DEFAULT 0,
  `total_exercises_done` int NULL DEFAULT 0,
  `total_correct_answers` int NULL DEFAULT 0,
  `total_study_minutes` int NULL DEFAULT 0,
  `average_score` decimal(5, 2) NULL DEFAULT 0.00,
  `created_at` datetime NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uq_user_statistic_date`(`user_id` ASC, `statistic_date` ASC) USING BTREE,
  CONSTRAINT `fk_statistics_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of learning_statistics
-- ----------------------------

-- ----------------------------
-- Table structure for lesson_sections
-- ----------------------------
DROP TABLE IF EXISTS `lesson_sections`;
CREATE TABLE `lesson_sections`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `lesson_id` bigint NOT NULL,
  `section_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `content` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `media_url` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `sort_order` int NOT NULL DEFAULT 0,
  `is_required` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NULL DEFAULT current_timestamp(),
  `updated_at` datetime NULL DEFAULT current_timestamp() ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_sections_lesson_sort`(`lesson_id` ASC, `sort_order` ASC) USING BTREE,
  CONSTRAINT `fk_sections_lesson` FOREIGN KEY (`lesson_id`) REFERENCES `lessons` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 118 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of lesson_sections
-- ----------------------------
INSERT INTO `lesson_sections` VALUES (1, 81, 'THEORY', 'Bảng chữ cái và cách đánh vần', 'Bảng chữ cái tiếng Anh có 26 chữ cái. Mỗi chữ có dạng viết hoa và viết thường.\nTên người bắt đầu bằng chữ viết hoa: Nam, Mai, Tom, Anna.\nĐánh vần là đọc riêng từng chữ cái: Minh → M-I-N-H.\nLỗi thường gặp: đọc theo tên chữ cái tiếng Việt, đảo thứ tự hoặc bỏ chữ cái lặp lại.', NULL, 1, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (2, 81, 'PRONUNCIATION', 'Phát âm trọng tâm', 'A /eɪ/: mở miệng vừa rồi khép nhẹ; không đọc như chữ a tiếng Việt.\nE /iː/: kéo dài âm i; không đọc thành ê.\nI /aɪ/: chuyển từ a sang i; không đọc giống E.\nG /dʒiː/ và J /dʒeɪ/: chú ý âm cuối khác nhau.\nW /ˈdʌbəl.juː/: chia thành ba phần rồi ghép lại.', NULL, 2, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (3, 81, 'READING', 'Luyện đọc', 'Nam: N-A-M.\nMai: M-A-I.\nLan: L-A-N.\nMinh: M-I-N-H.\nTom: T-O-M.\nAnna: A-N-N-A.\nCâu hỏi: Tên nào có hai chữ N? Đáp án: Anna.', NULL, 3, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (4, 81, 'SPEAKING', 'Luyện nói và ghi âm', 'Lặp lại: A-B-C-D-E; M-N-O-P-Q; N-A-M; M-A-I; A-N-N-A.\nHội thoại: Teacher: Spell your name, please. Nam: N-A-M. Teacher: Again, please. Nam: N-A-M.\nNhiệm vụ: ghi âm 30 giây, nói tên và đánh vần tên hai lần.\nTiêu chí: đủ chữ, đúng thứ tự, phát âm rõ và có khoảng dừng.', NULL, 4, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (5, 81, 'VIDEO_SCRIPT', 'Kịch bản video', 'Chào bạn! Hôm nay chúng ta học 26 chữ cái tiếng Anh và cách đánh vần tên.\nHãy nghe và lặp lại theo từng nhóm: A-B-C-D-E; F-G-H-I-J; K-L-M-N-O; P-Q-R-S-T; U-V-W-X-Y-Z.\nTên Nam được đánh vần N-A-M. Tên Anna được đánh vần A-N-N-A. Đừng bỏ chữ N thứ hai.\nKhi muốn người khác đánh vần, nói: Spell your name, please. Khi chưa nghe rõ, nói: Again, please.\nCuối video, hãy ghi âm tên của bạn và đánh vần hai lần.', NULL, 5, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (6, 81, 'SUMMARY', 'Tóm tắt', 'Nhớ 26 chữ cái, chữ hoa/chữ thường, đọc từng chữ khi đánh vần, giữ đúng thứ tự và dùng Again, please khi cần nghe lại.', NULL, 6, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (7, 82, 'THEORY', 'Nguyên âm và phụ âm', 'Năm chữ cái nguyên âm: A, E, I, O, U.\nHai mươi mốt chữ cái còn lại là phụ âm.\nTrong một từ đơn giản thường có ít nhất một nguyên âm.\nVí dụ: cat có nguyên âm a; pen có nguyên âm e; dog có nguyên âm o.', NULL, 1, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (8, 82, 'PRONUNCIATION', 'Năm âm trong từ mẫu', '/æ/ trong cat: mở miệng rộng, lưỡi thấp.\n/e/ trong pen: miệng mở vừa.\n/ɪ/ trong sit: âm i ngắn, không kéo dài.\n/ɒ/ trong dog: môi hơi tròn.\n/ʌ/ trong sun: miệng thả lỏng, âm ngắn.', NULL, 2, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (9, 82, 'READING', 'Luyện đọc từ ngắn', 'cat – pen – sit – dog – sun\nmap – ten – six – box – bus\nCâu hỏi: Nguyên âm trong pen là gì? Đáp án: e.', NULL, 3, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (10, 82, 'SPEAKING', 'Luyện nói', 'Nhìn và đọc: cat, pen, sit, dog, sun.\nNói nguyên âm xuất hiện trong từng từ.\nNhiệm vụ ghi âm: đọc hai lần mười từ trong phần luyện đọc.', NULL, 4, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (11, 82, 'VIDEO_SCRIPT', 'Kịch bản video', 'Trong 26 chữ cái, A, E, I, O và U là nguyên âm.\nHãy đọc: A-E-I-O-U. Các chữ còn lại là phụ âm.\nBây giờ luyện năm từ: cat, pen, sit, dog, sun. Nghe, nhìn miệng và lặp lại.\nCuối video, hãy chỉ ra nguyên âm trong từng từ và ghi âm phần đọc của bạn.', NULL, 5, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (12, 82, 'SUMMARY', 'Tóm tắt', 'A, E, I, O, U là nguyên âm. Tên chữ cái có thể khác âm của chữ trong từ. Hãy học âm qua từ mẫu.', NULL, 6, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (13, 83, 'THEORY', 'Cách chào hỏi và tạm biệt', 'Hello/Hi: chào thông dụng.\nGood morning: chào buổi sáng. Good afternoon: chào buổi chiều. Good evening: chào buổi tối.\nHow are you? – I am fine, thank you.\nGoodbye/Bye/See you: dùng khi kết thúc cuộc gặp.', NULL, 1, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (14, 83, 'PRONUNCIATION', 'Phát âm trọng tâm', 'hello /həˈloʊ/: bật hơi nhẹ ở /h/.\nhi /haɪ/: chuyển từ a sang i.\nmorning /ˈmɔːr.nɪŋ/: âm cuối /ŋ/, không thêm gờ.\nthank /θæŋk/: đặt đầu lưỡi nhẹ giữa hai hàm răng.', NULL, 2, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (15, 83, 'DIALOGUE', 'Hội thoại', 'Nam: Hello, Mai.\nMai: Hi, Nam.\nNam: How are you?\nMai: I am fine, thank you.\nNam: Goodbye.\nMai: See you.', NULL, 3, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (16, 83, 'SPEAKING', 'Luyện nói', 'Lặp lại năm câu: Hello. Good morning. How are you? I am fine, thank you. See you.\nNhiệm vụ: ghi âm một đoạn chào hỏi và tạm biệt dài 30 giây.', NULL, 4, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (17, 83, 'VIDEO_SCRIPT', 'Kịch bản video', 'Khi gặp một người, bạn có thể nói Hello hoặc Hi.\nBuổi sáng nói Good morning. Sau đó hỏi How are you? và trả lời I am fine, thank you.\nKhi rời đi, nói Goodbye hoặc See you.\nHãy đóng cả hai vai trong hội thoại Nam và Mai rồi ghi âm.', NULL, 5, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (18, 83, 'SUMMARY', 'Tóm tắt', 'Dùng lời chào phù hợp thời điểm, hỏi thăm bằng How are you? và kết thúc bằng Goodbye hoặc See you.', NULL, 6, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (19, 84, 'THEORY', 'Bảng đại từ nhân xưng', 'I: tôi. You: bạn hoặc các bạn.\nHe: anh ấy. She: cô ấy. It: nó.\nWe: chúng tôi hoặc chúng ta. They: họ hoặc chúng.\nNam → he; Mai → she; a book → it; Nam and Mai → they; Mai and I → we.', NULL, 1, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (20, 84, 'GRAMMAR', 'Cách thay danh từ bằng đại từ', 'Một người nam → he. Một người nữ → she. Một vật → it.\nNhiều người hoặc vật → they. Người nói cùng người khác → we.\nSai: Nam → she. Sửa: Nam → he.\nSai: I viết thường là i. Sửa: luôn viết I.', NULL, 2, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (21, 84, 'READING', 'Luyện nhận diện', 'Nam: he. Mai: she. A book: it. Nam and Mai: they. Mai and I: we.\nCâu hỏi: Đại từ thay cho Tom and Anna là gì? Đáp án: they.', NULL, 3, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (22, 84, 'SPEAKING', 'Luyện nói', 'Giáo viên nói một tên hoặc vật; học viên nói đại từ phù hợp.\nNam – he. Anna – she. A pen – it. Tom and Mai – they. Nam and I – we.', NULL, 4, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (23, 84, 'VIDEO_SCRIPT', 'Kịch bản video', 'Đại từ giúp chúng ta không phải lặp lại tên người hoặc vật.\nNam là một người nam, vì vậy dùng he. Mai là một người nữ, dùng she. Một quyển sách dùng it.\nNam và Mai là hai người, dùng they. Mai và tôi có người nói ở trong nhóm, dùng we.\nHãy nhìn từng hình và nói đại từ phù hợp.', NULL, 5, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (24, 84, 'SUMMARY', 'Tóm tắt', 'I, you, he, she, it, we, they là đại từ chủ ngữ. Chọn đại từ theo người, vật và số lượng.', NULL, 6, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (25, 85, 'THEORY', 'Bảng am, is, are', 'I am.\nYou are.\nHe is. She is. It is.\nWe are. They are.\nMẹo nhớ: am chỉ đi với I; is đi với một người hoặc vật; are đi với you và chủ ngữ số nhiều.', NULL, 1, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (26, 85, 'GRAMMAR', 'Công thức cơ bản', 'Subject + am/is/are + name: I am Nam.\nSubject + am/is/are + noun: She is a teacher.\nSubject + am/is/are + adjective: He is happy.\nTrong bài này tập trung chọn đúng am, is, are.', NULL, 2, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (27, 85, 'PRONUNCIATION', 'Dạng đầy đủ và viết tắt', 'I am → I\'m /aɪm/.\nYou are → you\'re /jʊr/.\nHe is → he\'s /hiːz/.\nWe are → we\'re /wɪr/.\nThey are → they\'re /ðer/.', NULL, 3, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (28, 85, 'READING', 'Luyện đọc', 'I am Nam. She is Mai. He is Tom. It is a book. We are students. They are teachers.\nCâu hỏi: Từ nào đi với she? Đáp án: is.', NULL, 4, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (29, 85, 'SPEAKING', 'Luyện nói', 'Lặp lại: I am. You are. He is. She is. We are.\nNhiệm vụ: nói bảy cặp đại từ và to be, sau đó nói ba câu mẫu.', NULL, 5, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (30, 85, 'VIDEO_SCRIPT', 'Kịch bản video', 'To be ở hiện tại có ba dạng: am, is và are.\nI luôn đi với am. He, she, it đi với is. You, we, they đi với are.\nHãy hoàn thành: I ... Nam. Đáp án: am. She ... Mai. Đáp án: is. They ... students. Đáp án: are.\nCuối video, hãy đọc bảng kết hợp hai lần.', NULL, 6, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (31, 85, 'SUMMARY', 'Tóm tắt', 'I am; he/she/it is; you/we/they are. Không bỏ to be và không dùng sai dạng.', NULL, 7, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (32, 86, 'GRAMMAR', 'Cấu trúc câu khẳng định', 'Subject + am/is/are + name: I am Nam.\nSubject + am/is/are + a/an + job: She is a doctor. He is an engineer.\nSubject + am/is/are + adjective: I am happy.\nSubject + am/is/are + plural noun: We are students.', NULL, 1, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (33, 86, 'THEORY', 'A và an với nghề nghiệp', 'Dùng a trước âm phụ âm: a student, a teacher, a doctor, a worker.\nDùng an trước âm nguyên âm: an engineer.\nKhông dùng a/an trước danh từ số nhiều: They are students.', NULL, 2, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (34, 86, 'READING', 'Bài đọc', 'I am Nam. I am a student. Mai is my friend. She is a student, too. Tom is a teacher. He is kind. We are happy.\nDịch: Tôi là Nam. Tôi là học sinh. Mai là bạn tôi. Cô ấy cũng là học sinh. Tom là giáo viên. Anh ấy tốt bụng. Chúng tôi vui.', NULL, 3, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (35, 86, 'SPEAKING', 'Luyện nói', 'Hoàn thành và nói: I am ...; She is ...; He is ...; We are ...; They are ...\nNhiệm vụ: ghi âm năm câu khẳng định, trong đó có tên, nghề nghiệp và trạng thái.', NULL, 4, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (36, 86, 'VIDEO_SCRIPT', 'Kịch bản video', 'Câu khẳng định cho biết một thông tin là đúng.\nCông thức là chủ ngữ cộng am, is hoặc are, sau đó là thông tin.\nI am Nam. She is a doctor. He is an engineer. We are students.\nHãy nhớ thêm a hoặc an trước nghề nghiệp số ít. Cuối video, viết ba câu về bản thân.', NULL, 5, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (37, 86, 'SUMMARY', 'Tóm tắt', 'Câu khẳng định: chủ ngữ + am/is/are + thông tin. Không bỏ to be; dùng a/an với nghề nghiệp số ít.', NULL, 6, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (38, 87, 'GRAMMAR', 'Cấu trúc phủ định', 'I am not ...\nHe/She/It is not ...\nYou/We/They are not ...\nNot luôn đứng sau am, is hoặc are.', NULL, 1, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (39, 87, 'THEORY', 'Dạng viết tắt', 'I am not → I\'m not.\nHe is not → He isn\'t hoặc He\'s not.\nWe are not → We aren\'t hoặc We\'re not.\nKhông dùng amn\'t trong tiếng Anh thông dụng.', NULL, 2, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (40, 87, 'READING', 'Bài đọc', 'I am Nam. I am a student. I am not a teacher. Mai is my friend. She is not a doctor. Tom is a teacher. He is not a student.\nDịch: Tôi là Nam. Tôi là học sinh. Tôi không phải giáo viên. Mai là bạn tôi. Cô ấy không phải bác sĩ. Tom là giáo viên. Anh ấy không phải học sinh.', NULL, 3, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (41, 87, 'SPEAKING', 'Luyện nói', 'Đổi sang phủ định: I am a teacher → I am not a teacher.\nShe is tired → She is not tired. They are doctors → They are not doctors.\nNhiệm vụ: nói ba thông tin không đúng về bản thân bằng câu phủ định.', NULL, 4, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (42, 87, 'VIDEO_SCRIPT', 'Kịch bản video', 'Muốn nói một thông tin không đúng, đặt not sau am, is hoặc are.\nI am not a teacher. She is not tired. They are not doctors.\nTa có thể nói ngắn hơn: she isn\'t và they aren\'t. Với I, hãy nói I\'m not.\nHãy đổi ba câu khẳng định trên màn hình thành câu phủ định.', NULL, 5, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (43, 87, 'SUMMARY', 'Tóm tắt', 'Câu phủ định: chủ ngữ + am/is/are + not. Not không đứng trước to be.', NULL, 6, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (44, 88, 'GRAMMAR', 'Tạo câu hỏi', 'Câu khẳng định: You are a student.\nCâu hỏi: Are you a student?\nCâu khẳng định: She is a doctor.\nCâu hỏi: Is she a doctor?\nĐưa am/is/are từ sau chủ ngữ lên đầu câu.', NULL, 1, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (45, 88, 'GRAMMAR', 'Trả lời ngắn', 'Are you a student? – Yes, I am. / No, I am not.\nIs he a teacher? – Yes, he is. / No, he isn\'t.\nAre they doctors? – Yes, they are. / No, they aren\'t.', NULL, 2, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (46, 88, 'DIALOGUE', 'Hội thoại', 'Mai: Are you a student?\nNam: Yes, I am.\nNam: Are you a teacher?\nMai: No, I am not.\nMai: Is Tom a teacher?\nNam: Yes, he is.', NULL, 3, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (47, 88, 'SPEAKING', 'Luyện nói', 'Đổi câu khẳng định thành câu hỏi.\nThực hành theo cặp: Are you a student? Is Mai a teacher? Are Nam and Minh friends?\nNhiệm vụ: ghi âm ba câu hỏi và ba câu trả lời ngắn.', NULL, 4, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (48, 88, 'VIDEO_SCRIPT', 'Kịch bản video', 'Để tạo câu hỏi, đưa am, is hoặc are lên trước chủ ngữ.\nYou are a student trở thành Are you a student?\nTrả lời Yes, I am hoặc No, I am not. Không nói Yes, I\'m.\nCuối video, hãy hỏi và tự trả lời ba câu.', NULL, 5, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (49, 88, 'SUMMARY', 'Tóm tắt', 'Câu hỏi bắt đầu bằng am/is/are. Câu trả lời ngắn phải có chủ ngữ và dạng to be phù hợp.', NULL, 6, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (50, 89, 'THEORY', 'Khung giới thiệu bản thân', 'Hello. My name is ...\nI am ... years old.\nI am from ...\nI am a/an ...\nI am happy to learn English.\nNice to meet you.', NULL, 1, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (51, 89, 'READING', 'Bài đọc mẫu', 'Hello. My name is Mai. I am twenty years old. I am from Da Nang, Vietnam. I am a student. I am happy to learn English. Nice to meet you.\nDịch: Xin chào. Tôi tên là Mai. Tôi 20 tuổi. Tôi đến từ Đà Nẵng, Việt Nam. Tôi là sinh viên. Tôi vui khi học tiếng Anh. Rất vui được gặp bạn.', NULL, 2, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (52, 89, 'DIALOGUE', 'Hội thoại làm quen', 'Tom: Hello. My name is Tom. What is your name?\nMai: My name is Mai.\nTom: Are you a student?\nMai: Yes, I am.\nTom: Nice to meet you.\nMai: Nice to meet you, too.', NULL, 3, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (53, 89, 'SPEAKING', 'Bài nói cá nhân', 'Chuẩn bị 5–7 câu gồm lời chào, tên, tuổi, quê quán, nghề nghiệp và lời kết.\nGhi âm 30–60 giây. Nói chậm, rõ và không đọc từng từ rời rạc.\nTiêu chí: đủ thông tin, đúng am/is/are, đúng a/an và phát âm dễ nghe.', NULL, 4, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (54, 89, 'VIDEO_SCRIPT', 'Kịch bản video', 'Hôm nay chúng ta kết hợp mọi kiến thức để giới thiệu bản thân.\nBắt đầu bằng Hello và My name is. Sau đó nói tuổi bằng I am ... years old, quê quán bằng I am from và nghề nghiệp bằng I am a/an.\nNghe bài mẫu của Mai, sau đó thay thông tin của Mai bằng thông tin của bạn.\nCuối video, ghi âm bài nói 5–7 câu.', NULL, 5, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (55, 89, 'SUMMARY', 'Tóm tắt', 'Một bài giới thiệu ngắn nên có lời chào, tên, tuổi, quê quán, nghề nghiệp và lời kết.', NULL, 6, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (56, 90, 'REVIEW', 'Sơ đồ ôn tập', 'Alphabet → spell your name.\nGreetings → hello, how are you, goodbye.\nPronouns → I, you, he, she, it, we, they.\nTo be → am, is, are.\nSentences → affirmative, negative, question.\nCommunication → introduce yourself.', NULL, 1, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (57, 90, 'READING', 'Bài đọc tổng hợp', 'Hello. My name is Anna. A-N-N-A. I am twenty years old. I am from London. I am a student. Tom is my friend. He is a teacher. We are happy to learn English.\nDịch: Xin chào. Tôi tên Anna. A-N-N-A. Tôi 20 tuổi. Tôi đến từ London. Tôi là sinh viên. Tom là bạn tôi. Anh ấy là giáo viên. Chúng tôi vui khi học tiếng Anh.', NULL, 2, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (58, 90, 'DIALOGUE', 'Hội thoại ôn tập', 'Tom: Hello. What is your name?\nAnna: My name is Anna.\nTom: How do you spell it?\nAnna: A-N-N-A.\nTom: Are you a student?\nAnna: Yes, I am.\nTom: Nice to meet you.\nAnna: Nice to meet you, too.', NULL, 3, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (59, 90, 'SPEAKING', 'Bài nói cuối Unit', 'Nói 5–7 câu giới thiệu bản thân trong 30–60 giây.\nSau đó trả lời: How do you spell your name? Are you a student?\nTiêu chí: nội dung 4 điểm; ngữ pháp 3 điểm; phát âm 2 điểm; độ rõ ràng 1 điểm.', NULL, 4, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (60, 90, 'VIDEO_SCRIPT', 'Kịch bản video', 'Chúc mừng bạn đã đến bài cuối của Unit 1.\nChúng ta ôn bảng chữ cái, lời chào, đại từ và ba dạng am, is, are.\nHãy sửa các câu: I is Nam; She are a teacher; They is students. Đáp án: I am Nam; She is a teacher; They are students.\nCuối cùng, hãy hoàn thành bài kiểm tra và ghi âm phần giới thiệu bản thân.', NULL, 5, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (61, 90, 'SUMMARY', 'Tóm tắt Unit 1', 'Học viên có thể đánh vần tên, chào hỏi, chọn đại từ, dùng to be và giới thiệu bản thân bằng câu đơn giản.', NULL, 6, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lesson_sections` VALUES (62, 3, 'THEORY', 'Danh từ là gì?', 'Danh từ (noun) là từ dùng để gọi tên một người, một đồ vật hoặc một nơi chốn.\nHãy nhớ công thức rất ngắn: noun = name. Danh từ cho chúng ta biết người đó là ai, đồ vật đó là gì hoặc nơi đó là đâu.\nVí dụ gần gũi: teacher gọi tên một người; book gọi tên một đồ vật; school gọi tên một nơi chốn.\nTrong bài này, chúng ta chỉ tập trung vào từng người, từng vật và từng nơi. Danh từ số nhiều sẽ được học ở Bài 2.', NULL, 1, 1, '2026-07-20 01:34:00', '2026-07-20 01:34:00');
INSERT INTO `lesson_sections` VALUES (63, 3, 'THEORY', 'Ba nhóm danh từ quen thuộc', '1. Người (person): teacher – giáo viên; student – học sinh; friend – bạn.\n2. Đồ vật (thing): book – sách; pen – bút; bag – cặp, túi; chair – ghế.\n3. Nơi chốn (place): classroom – phòng học; school – trường học; home – nhà.\nMẹo nhận biết: hỏi “Đây là người, đồ vật hay nơi chốn?”. Nếu từ đó dùng để gọi tên một trong ba nhóm trên, từ đó là danh từ.\nVí dụ trong câu: She is a teacher. Teacher là danh từ chỉ người. It is a book. Book là danh từ chỉ đồ vật.', NULL, 2, 1, '2026-07-20 01:34:00', '2026-07-20 01:34:00');
INSERT INTO `lesson_sections` VALUES (64, 3, 'PRONUNCIATION', 'Phát âm từ trọng tâm', 'noun /naʊn/: âm /aʊ/ chuyển từ a sang u.\nteacher /ˈtiː.tʃər/: nhấn âm đầu, kéo nhẹ /iː/.\nstudent /ˈstuː.dənt/: nhấn âm đầu.\nthing /θɪŋ/: đặt đầu lưỡi nhẹ giữa hai hàm răng ở âm /θ/.\nclassroom /ˈklæs.ruːm/: đọc thành hai phần class – room rồi ghép lại.\nLuyện chậm rồi nhanh dần: teacher – book – school; student – pen – classroom.', NULL, 3, 1, '2026-07-20 01:34:00', '2026-07-20 01:34:00');
INSERT INTO `lesson_sections` VALUES (65, 3, 'READING', 'Bài đọc: Trong lớp học', 'Mai is a student. Ms. Hoa is a teacher. Mai has a book, a pen and a bag. Mai is in a classroom. The classroom is at school.\n\nDịch: Mai là học sinh. Cô Hoa là giáo viên. Mai có một quyển sách, một cây bút và một chiếc cặp. Mai ở trong phòng học. Phòng học ở trường.\n\nTìm danh từ:\n- Người: Mai, student, Ms. Hoa, teacher.\n- Đồ vật: book, pen, bag.\n- Nơi chốn: classroom, school.\nLưu ý: tên riêng như Mai và Ms. Hoa cũng là danh từ vì chúng gọi tên người.', NULL, 4, 1, '2026-07-20 01:34:00', '2026-07-20 01:34:00');
INSERT INTO `lesson_sections` VALUES (66, 3, 'DIALOGUE', 'Hội thoại phân loại danh từ', 'Teacher: Say a noun for a person.\nNam: Student.\nTeacher: Good. Say a noun for a thing.\nNam: Book.\nTeacher: Great. Say a noun for a place.\nNam: Classroom.\nTeacher: Excellent! Student, book and classroom are nouns.\n\nDịch:\nGiáo viên: Hãy nói một danh từ chỉ người.\nNam: Học sinh.\nGiáo viên: Tốt. Hãy nói một danh từ chỉ đồ vật.\nNam: Quyển sách.\nGiáo viên: Tuyệt. Hãy nói một danh từ chỉ nơi chốn.\nNam: Phòng học.', NULL, 5, 1, '2026-07-20 01:34:00', '2026-07-20 01:34:00');
INSERT INTO `lesson_sections` VALUES (67, 3, 'SPEAKING', 'Luyện nói với đồ vật xung quanh', 'Bước 1: nhìn quanh phòng và chọn sáu danh từ quen thuộc.\nBước 2: nói từ và nhóm của từ theo mẫu: teacher – person; book – thing; classroom – place.\nBước 3: ghi âm 30–45 giây với ít nhất hai từ chỉ người, hai từ chỉ đồ vật và hai từ chỉ nơi chốn.\nGợi ý: student, teacher, friend, book, pen, bag, chair, classroom, school, home.\nTiêu chí: chọn đúng nhóm, phát âm rõ và không cần dùng danh từ số nhiều.', NULL, 6, 1, '2026-07-20 01:34:00', '2026-07-20 01:34:00');
INSERT INTO `lesson_sections` VALUES (68, 3, 'VIDEO_SCRIPT', 'Kịch bản video', 'Chào bạn! Hôm nay chúng ta học về noun – danh từ.\nDanh từ là từ dùng để gọi tên. Hãy nhìn vào lớp học. Teacher gọi tên một người. Book gọi tên một đồ vật. Classroom gọi tên một nơi chốn. Cả ba từ đều là danh từ.\nBây giờ hãy cùng phân loại: student – person; pen – thing; school – place.\nĐến lượt bạn. Hãy nhìn quanh phòng, chọn một người, một đồ vật và một nơi chốn rồi nói tên tiếng Anh của chúng.\nHôm nay bạn chưa cần thêm s hoặc es. Chúng ta sẽ học danh từ số nhiều ở bài tiếp theo.', NULL, 7, 1, '2026-07-20 01:34:00', '2026-07-20 01:34:00');
INSERT INTO `lesson_sections` VALUES (69, 3, 'SUMMARY', 'Tóm tắt Bài 1', 'Danh từ là từ dùng để gọi tên người, đồ vật hoặc nơi chốn.\nPerson: teacher, student. Thing: book, pen, bag. Place: classroom, school, home.\nKhi gặp một từ mới, hãy hỏi: từ này gọi tên người, đồ vật hay nơi chốn?\nBài này chỉ nhận biết danh từ đơn giản; chưa học sâu về danh từ số nhiều.', NULL, 8, 1, '2026-07-20 01:34:00', '2026-07-20 01:34:00');
INSERT INTO `lesson_sections` VALUES (70, 5, 'THEORY', 'Tính từ là gì?', 'Tính từ (adjective) là từ dùng để miêu tả người hoặc vật. Tính từ giúp chúng ta biết một người trông như thế nào, cảm thấy ra sao hoặc có tính cách thế nào.\nHãy tưởng tượng bạn chỉ nghe từ “student”. Bạn biết đó là một học sinh nhưng chưa hình dung rõ. Khi nghe thêm young, tall, friendly, bức tranh về người học sinh trở nên rõ hơn. Những từ young, tall và friendly là tính từ.\nCó thể nhớ đơn giản: danh từ là tên; tính từ là màu sắc và chi tiết cho cái tên đó.\nBài này tập trung nhận biết tính từ. Vị trí sau to be và trước danh từ sẽ được học kỹ ở Bài 2 và Bài 3.', NULL, 1, 1, '2026-07-20 02:00:00', '2026-07-20 02:00:00');
INSERT INTO `lesson_sections` VALUES (71, 5, 'THEORY', 'So sánh danh từ và tính từ', 'Danh từ (noun) gọi tên: teacher, student, friend, book.\nTính từ (adjective) miêu tả: tall, young, kind, happy.\n\nSo sánh bằng câu đơn giản:\n- Nam is a student. Student là danh từ vì gọi tên vai trò của Nam.\n- Nam is tall. Tall là tính từ vì miêu tả chiều cao của Nam.\n- Lan is a friend. Friend là danh từ vì gọi tên mối quan hệ.\n- Lan is kind. Kind là tính từ vì miêu tả tính cách của Lan.\n\nMẹo nhận biết: nếu từ trả lời “Người/vật đó là ai hoặc là gì?”, từ đó thường là danh từ. Nếu từ trả lời “Người/vật đó như thế nào?”, từ đó thường là tính từ.', NULL, 2, 1, '2026-07-20 02:00:00', '2026-07-20 02:00:00');
INSERT INTO `lesson_sections` VALUES (72, 5, 'PRONUNCIATION', 'Phát âm từ trọng tâm', 'adjective /ˈædʒ.ɪk.tɪv/: nhấn âm đầu.\ntall /tɔːl/: kéo nhẹ nguyên âm /ɔː/.\nshort /ʃɔːrt/: bắt đầu bằng âm /ʃ/ như khi nhắc giữ im lặng.\nyoung /jʌŋ/: âm cuối /ŋ/, không thêm âm gờ.\nkind /kaɪnd/: chuyển âm /aɪ/ rồi kết thúc bằng /nd/.\nfriendly /ˈfrend.li/: nhấn âm đầu.\nLuyện theo nhóm: tall – short; young – old; kind – friendly; happy – sad.', NULL, 3, 1, '2026-07-20 02:00:00', '2026-07-20 02:00:00');
INSERT INTO `lesson_sections` VALUES (73, 5, 'READING', 'Bài đọc: Người bạn của tôi', 'Lan is my friend. She is a student. She is young. She is short. She is friendly and funny. Today, she is happy.\n\nDịch: Lan là bạn của tôi. Cô ấy là học sinh. Cô ấy trẻ. Cô ấy thấp. Cô ấy thân thiện và vui tính. Hôm nay, cô ấy vui.\n\nDanh từ: Lan, friend, student. Những từ này gọi tên người hoặc vai trò.\nTính từ: young, short, friendly, funny, happy. Những từ này giúp ta hình dung Lan rõ hơn.\nQuan sát: các câu miêu tả đang dùng she is, là cấu trúc to be đã học ở Unit 1. Bài 2 sẽ giải thích kỹ vị trí này.', NULL, 4, 1, '2026-07-20 02:00:00', '2026-07-20 02:00:00');
INSERT INTO `lesson_sections` VALUES (74, 5, 'DIALOGUE', 'Hội thoại miêu tả một người bạn', 'Mai: Is Nam your friend?\nLan: Yes, he is.\nMai: Is he tall?\nLan: Yes, he is.\nMai: Is he friendly?\nLan: Yes, he is. He is kind, too.\nMai: Is he quiet?\nLan: No, he is not. He is funny.\n\nTừ gọi tên: Nam, friend.\nTừ miêu tả: tall, friendly, kind, quiet, funny.\nHội thoại ôn lại câu hỏi Is he ...? và câu trả lời Yes, he is / No, he is not từ Unit 1.', NULL, 5, 1, '2026-07-20 02:00:00', '2026-07-20 02:00:00');
INSERT INTO `lesson_sections` VALUES (75, 5, 'SPEAKING', 'Luyện nói: Hình dung một người', 'Bước 1: chọn một người quen như bạn học, giáo viên hoặc người thân.\nBước 2: chọn ba tính từ phù hợp. Gợi ý: tall, short, young, old, happy, kind, friendly, funny, quiet.\nBước 3: nói theo mẫu đã biết với to be:\n- He is ...\n- She is ...\nVí dụ: She is young. She is kind. She is friendly.\nBước 4: ghi âm 30–45 giây gồm một câu nói người đó là ai và ba câu miêu tả.\nTiêu chí: chọn đúng tính từ, dùng đúng am/is/are và phát âm rõ. Chưa cần sử dụng tính từ trước danh từ.', NULL, 6, 1, '2026-07-20 02:00:00', '2026-07-20 02:00:00');
INSERT INTO `lesson_sections` VALUES (76, 5, 'VIDEO_SCRIPT', 'Kịch bản video', 'Chào bạn! Hôm nay chúng ta học adjective – tính từ.\nHãy tưởng tượng tôi nói “Nam is a student.” Bạn biết Nam là học sinh. Nhưng Nam như thế nào? Tôi nói thêm: “Nam is tall. He is young. He is friendly.” Bây giờ hình ảnh của Nam đã rõ hơn.\nStudent là danh từ vì gọi tên một người học. Tall, young và friendly là tính từ vì miêu tả Nam.\nCùng luyện với to be: I am happy. She is kind. He is tall. They are friendly.\nHãy nhớ: noun là tên; adjective là từ miêu tả. Vị trí của tính từ sẽ được học kỹ trong hai bài tiếp theo.', NULL, 7, 1, '2026-07-20 02:00:00', '2026-07-20 02:00:00');
INSERT INTO `lesson_sections` VALUES (77, 5, 'SUMMARY', 'Tóm tắt Bài 1', 'Tính từ là từ dùng để miêu tả đặc điểm, trạng thái hoặc tính cách.\nDanh từ gọi tên: student, teacher, friend. Tính từ miêu tả: tall, young, kind, happy.\nCác ví dụ quen thuộc với to be: I am happy. He is tall. She is kind. They are friendly.\nBài này chỉ nhận biết tính từ và phân biệt với danh từ. Bài 2 sẽ học tính từ sau to be; Bài 3 sẽ học tính từ trước danh từ.', NULL, 8, 1, '2026-07-20 02:00:00', '2026-07-20 02:00:00');
INSERT INTO `lesson_sections` VALUES (78, 31, 'THEORY', 'Động từ là gì?', 'Động từ (verb) là từ thường cho biết một hành động. Khi một người đọc, học, làm việc hoặc nấu ăn, các từ read, study, work và cook gọi tên những hành động đó.\nHãy tưởng tượng một bức ảnh đứng yên và một đoạn video. Danh từ giúp gọi tên người hoặc vật trong ảnh. Tính từ giúp miêu tả họ. Động từ làm cho bức tranh chuyển động vì nó cho biết họ đang làm gì.\nVí dụ: Nam là một học sinh – student là danh từ. Nam vui – happy là tính từ. Nam học – study là động từ.\nTrong bài này, chỉ cần nhận biết động từ và nói một số câu rất ngắn. Quy tắc của thì hiện tại đơn sẽ bắt đầu ở Bài 2.', NULL, 1, 1, '2026-07-20 02:30:00', '2026-07-20 02:30:00');
INSERT INTO `lesson_sections` VALUES (79, 31, 'THEORY', 'Phân biệt danh từ, tính từ và động từ', 'Danh từ (noun) = tên: student, teacher, book, school.\nTính từ (adjective) = đặc điểm hoặc trạng thái: happy, kind, tall, young.\nĐộng từ (verb) = hành động: study, read, work, cook.\n\nBa ví dụ dễ nhớ:\n- I am a student. Student gọi tên vai trò của tôi nên là danh từ.\n- I am happy. Happy miêu tả trạng thái nên là tính từ.\n- I study. Study là hành động học nên là động từ.\n\nMẹo nhận biết: hỏi “Ai hoặc cái gì?” để tìm danh từ; hỏi “Như thế nào?” để tìm tính từ; hỏi “Làm gì?” để tìm động từ.', NULL, 2, 1, '2026-07-20 02:30:00', '2026-07-20 02:30:00');
INSERT INTO `lesson_sections` VALUES (80, 31, 'PRONUNCIATION', 'Phát âm động từ trọng tâm', 'verb /vɜːrb/: chú ý âm đầu /v/.\nwake up /weɪk ʌp/: nối nhẹ hai từ.\nget up /ɡet ʌp/: âm cuối /t/ của get nối với up.\nbrush /brʌʃ/: kết thúc bằng âm /ʃ/.\nwash /wɒʃ/: môi tròn ở âm đầu và kết thúc bằng /ʃ/.\nstudy /ˈstʌd.i/: nhấn âm đầu.\nwatch /wɒtʃ/: kết thúc bằng âm /tʃ/.\nLuyện theo cụm: wake up – get up; brush – wash; study – work; cook – watch – read.', NULL, 3, 1, '2026-07-20 02:30:00', '2026-07-20 02:30:00');
INSERT INTO `lesson_sections` VALUES (81, 31, 'READING', 'Bài đọc: Các hành động buổi sáng', 'My name is Nam. In the morning, I wake up. I get up. I brush my teeth. I wash my face. I eat breakfast. I go to school. I study and read.\n\nDịch: Tôi tên Nam. Vào buổi sáng, tôi thức dậy. Tôi ra khỏi giường. Tôi đánh răng. Tôi rửa mặt. Tôi ăn sáng. Tôi đi học. Tôi học và đọc sách.\n\nCác động từ và cụm động từ: wake up, get up, brush, wash, eat, go, study, read.\nLưu ý: wake up là tỉnh giấc; get up là rời khỏi giường. Trong bài này, hãy học các câu I wake up, I get up và I study như những mẫu câu đơn giản.', NULL, 4, 1, '2026-07-20 02:30:00', '2026-07-20 02:30:00');
INSERT INTO `lesson_sections` VALUES (82, 31, 'DIALOGUE', 'Trò chơi đoán hành động', 'Teacher: Look at me. What is the action?\nNam: Read.\nTeacher: Good. I read. Now, look again.\nNam: Cook.\nTeacher: Great. I cook. Your turn.\nNam: I study.\nTeacher: Excellent! Read, cook and study are verbs.\n\nDịch:\nGiáo viên: Hãy nhìn cô. Đây là hành động gì?\nNam: Đọc.\nGiáo viên: Tốt. Cô đọc. Bây giờ hãy nhìn lại.\nNam: Nấu ăn.\nGiáo viên: Tuyệt. Cô nấu ăn. Đến lượt em.\nNam: Em học.', NULL, 5, 1, '2026-07-20 02:30:00', '2026-07-20 02:30:00');
INSERT INTO `lesson_sections` VALUES (83, 31, 'SPEAKING', 'Luyện nói bằng hành động thực tế', 'Bước 1: chọn sáu hành động quen thuộc: wake up, get up, brush, wash, eat, study, work, cook, watch hoặc read.\nBước 2: làm động tác minh họa rồi nói động từ hoặc cụm động từ.\nBước 3: nói câu rất ngắn với I:\n- I read.\n- I study.\n- I cook.\n- I watch TV.\nBước 4: ghi âm 30–45 giây, nói ít nhất sáu hành động.\nTiêu chí: chọn đúng động từ, phát âm rõ và dùng câu đơn giản. Chưa cần thêm s/es, don’t hoặc doesn’t.', NULL, 6, 1, '2026-07-20 02:30:00', '2026-07-20 02:30:00');
INSERT INTO `lesson_sections` VALUES (84, 31, 'VIDEO_SCRIPT', 'Kịch bản video', 'Chào bạn! Hôm nay chúng ta học verb – động từ.\nHãy nhìn ba từ: student, happy và study. Student gọi tên người học nên là danh từ. Happy miêu tả trạng thái nên là tính từ. Study cho biết hành động học nên là động từ.\nBây giờ cùng làm động tác: wake up, get up, brush, wash, eat, read và cook. Mỗi từ cho biết một hành động.\nCùng nói những câu ngắn: I study. I read. I cook.\nHôm nay bạn chỉ cần nhận biết và dùng một số động từ quen thuộc. Từ bài sau, chúng ta sẽ học cách dùng chúng trong thì hiện tại đơn.', NULL, 7, 1, '2026-07-20 02:30:00', '2026-07-20 02:30:00');
INSERT INTO `lesson_sections` VALUES (85, 31, 'SUMMARY', 'Tóm tắt Bài 1', 'Động từ là từ thường cho biết một hành động.\nDanh từ gọi tên: student, book. Tính từ miêu tả: happy, kind. Động từ chỉ hành động: study, read, cook.\nCác hoạt động quen thuộc: wake up, get up, brush, wash, eat, go, study, work, cook, watch và read.\nMẫu câu rất đơn giản: I study. I read. I cook.\nBài này chưa học sâu thì hiện tại đơn; nội dung đó bắt đầu ở Bài 2.', NULL, 8, 1, '2026-07-20 02:30:00', '2026-07-20 02:30:00');
INSERT INTO `lesson_sections` VALUES (86, 41, 'THEORY', 'Giới từ là gì?', 'Giới từ (preposition) là từ nhỏ giúp cho biết vị trí hoặc mối quan hệ giữa người và đồ vật.\nHãy tưởng tượng bạn nghe hai từ book và table. Bạn biết có một quyển sách và một chiếc bàn nhưng chưa biết quyển sách ở đâu. Khi thêm on: The book is on the table, vị trí trở nên rõ ràng.\nBook và table gọi tên đồ vật nên là danh từ. On nối hai đồ vật bằng thông tin vị trí nên là giới từ.\nTrong bài này, chúng ta chỉ làm quen với ba giới từ rất cơ bản: in, on và under. Bài 2 sẽ hướng dẫn kỹ từng từ.', NULL, 1, 1, '2026-07-20 03:00:00', '2026-07-20 03:00:00');
INSERT INTO `lesson_sections` VALUES (87, 41, 'THEORY', 'Ba vị trí dễ hình dung', 'IN = ở trong, bên trong. Hãy đặt một cây bút vào túi: The pen is in the bag.\nON = ở trên và chạm vào bề mặt. Hãy đặt một quyển sách lên bàn: The book is on the table.\nUNDER = ở phía dưới. Hãy hình dung con mèo nằm dưới ghế: The cat is under the chair.\n\nMẫu câu quan sát:\nĐồ vật + is + giới từ + nơi/vật làm mốc.\nVí dụ: The book is on the table.\nHôm nay chỉ cần hiểu giới từ giúp trả lời câu hỏi “Ở đâu?”. Chưa cần học next to, behind, in front of hoặc các giới từ khác.', NULL, 2, 1, '2026-07-20 03:00:00', '2026-07-20 03:00:00');
INSERT INTO `lesson_sections` VALUES (88, 41, 'PRONUNCIATION', 'Phát âm từ trọng tâm', 'preposition /ˌprep.əˈzɪʃ.ən/: nhấn vào phần /zɪʃ/.\nposition /pəˈzɪʃ.ən/: nhấn âm thứ hai.\nin /ɪn/: âm ngắn, kết thúc bằng /n/.\non /ɒn/: mở miệng và hơi tròn môi.\nunder /ˈʌn.dər/: nhấn âm đầu.\nwhere /wer/: bắt đầu bằng âm /w/.\nLuyện theo cụm: in the bag; on the table; under the chair.', NULL, 3, 1, '2026-07-20 03:00:00', '2026-07-20 03:00:00');
INSERT INTO `lesson_sections` VALUES (89, 41, 'READING', 'Bài đọc: Đồ vật trong phòng', 'This is my room. The book is on the table. The pen is in the bag. The bag is under the table. My cat is under the chair.\n\nDịch: Đây là phòng của tôi. Quyển sách ở trên bàn. Cây bút ở trong túi. Chiếc túi ở dưới bàn. Con mèo của tôi ở dưới ghế.\n\nĐồ vật: book, table, pen, bag, cat, chair.\nGiới từ chỉ vị trí: on, in, under.\nCâu hỏi: Where is the book? Đáp án: It is on the table.', NULL, 4, 1, '2026-07-20 03:00:00', '2026-07-20 03:00:00');
INSERT INTO `lesson_sections` VALUES (90, 41, 'DIALOGUE', 'Hội thoại: Đồ vật ở đâu?', 'Mai: Where is the book?\nNam: It is on the table.\nMai: Where is the pen?\nNam: It is in the bag.\nMai: Where is the cat?\nNam: It is under the chair.\nMai: Thank you.\n\nDịch:\nMai: Quyển sách ở đâu?\nNam: Nó ở trên bàn.\nMai: Cây bút ở đâu?\nNam: Nó ở trong túi.\nMai: Con mèo ở đâu?\nNam: Nó ở dưới ghế.', NULL, 5, 1, '2026-07-20 03:00:00', '2026-07-20 03:00:00');
INSERT INTO `lesson_sections` VALUES (91, 41, 'SPEAKING', 'Luyện nói với đồ vật thật', 'Chuẩn bị một quyển sách, một cây bút, một chiếc túi hoặc một chiếc hộp.\nBước 1: đặt bút vào túi và nói: The pen is in the bag.\nBước 2: đặt sách lên bàn và nói: The book is on the table.\nBước 3: đặt túi dưới ghế và nói: The bag is under the chair.\nBước 4: thay đổi vị trí rồi hỏi và trả lời: Where is the ...? It is ...\nNhiệm vụ ghi âm: nói ít nhất sáu câu trong 30–45 giây.\nTiêu chí: chọn đúng in/on/under, gọi đúng đồ vật và phát âm rõ.', NULL, 6, 1, '2026-07-20 03:00:00', '2026-07-20 03:00:00');
INSERT INTO `lesson_sections` VALUES (92, 41, 'VIDEO_SCRIPT', 'Kịch bản video', 'Chào bạn! Hôm nay chúng ta học preposition – giới từ.\nĐây là một quyển sách và đây là một chiếc bàn. Nếu tôi chỉ nói book và table, bạn chưa biết vị trí. Khi tôi đặt sách lên bàn và nói “The book is on the table”, từ on cho biết vị trí của sách.\nBây giờ tôi đặt bút vào túi: The pen is in the bag. Tôi đặt đồ chơi dưới ghế: It is under the chair.\nIn, on và under là ba giới từ chỉ vị trí cơ bản. Hãy dùng đồ vật thật để làm theo. Bài tiếp theo sẽ giúp bạn phân biệt ba từ này kỹ hơn.', NULL, 7, 1, '2026-07-20 03:00:00', '2026-07-20 03:00:00');
INSERT INTO `lesson_sections` VALUES (93, 41, 'SUMMARY', 'Tóm tắt Bài 1', 'Giới từ chỉ vị trí giúp cho biết một người hoặc đồ vật ở đâu so với vật khác.\nIn = ở trong: The pen is in the bag.\nOn = ở trên và chạm bề mặt: The book is on the table.\nUnder = ở phía dưới: The cat is under the chair.\nHãy hỏi “Where is ...?” và trả lời bằng một trong ba vị trí trên.\nBài này chỉ giới thiệu khái niệm; Bài 2 sẽ học kỹ in, on và under.', NULL, 8, 1, '2026-07-20 03:00:00', '2026-07-20 03:00:00');
INSERT INTO `lesson_sections` VALUES (94, 51, 'THEORY', 'Danh từ đếm được là gì?', 'Danh từ đếm được (countable noun) gọi tên người hoặc vật có thể tách thành từng đơn vị và đếm trực tiếp.\nHãy đặt ba quả táo trước mặt. Bạn có thể chạm vào từng quả và đếm: one apple, two apples, three apples. Vì mỗi quả táo là một đơn vị riêng nên apple là danh từ đếm được.\nCác ví dụ gần gũi khác: banana, egg, orange, bottle, cup và bowl. Ta có thể cầm, chỉ hoặc di chuyển từng vật rồi đếm bằng số.\nBài này chỉ học những danh từ có thể đếm trực tiếp. Danh từ không đếm được sẽ được giải thích riêng ở Bài 2.', NULL, 1, 1, '2026-07-20 03:30:00', '2026-07-20 03:30:00');
INSERT INTO `lesson_sections` VALUES (95, 51, 'THEORY', 'Ôn số ít và số nhiều từ Unit 2', 'Một đơn vị dùng danh từ số ít:\n- one apple / an apple\n- one banana / a banana\n- one egg / an egg\n\nTừ hai đơn vị trở lên dùng danh từ số nhiều:\n- two apples\n- three bananas\n- four eggs\n- five oranges\n\nKhi đếm, số đứng trước cho biết số lượng. Danh từ thay đổi từ số ít sang số nhiều theo các quy tắc đã học ở Unit 2. Ở bài này, hãy ôn các dạng quen thuộc thêm s; không mở rộng sang nhiều trường hợp đặc biệt.', NULL, 2, 1, '2026-07-20 03:30:00', '2026-07-20 03:30:00');
INSERT INTO `lesson_sections` VALUES (96, 51, 'PRONUNCIATION', 'Phát âm từ và dạng số nhiều', 'countable /ˈkaʊn.tə.bəl/: nhấn âm đầu.\napple /ˈæp.əl/: nhấn âm đầu.\nbanana /bəˈnæn.ə/: nhấn âm thứ hai.\negg /eɡ/: nguyên âm ngắn.\norange /ˈɒr.ɪndʒ/: nhấn âm đầu.\nbottle /ˈbɒt.əl/ và bowl /boʊl/: chú ý hai nguyên âm khác nhau.\nLuyện theo cặp: one apple – two apples; one egg – three eggs; one cup – four cups.', NULL, 3, 1, '2026-07-20 03:30:00', '2026-07-20 03:30:00');
INSERT INTO `lesson_sections` VALUES (97, 51, 'READING', 'Bài đọc: Giỏ đồ ăn', 'This is my food basket. I have one apple, two bananas, three eggs and four oranges. I also have two bottles, three cups and two bowls. I can count each item.\n\nDịch: Đây là giỏ đồ ăn của tôi. Tôi có một quả táo, hai quả chuối, ba quả trứng và bốn quả cam. Tôi cũng có hai chai, ba cốc và hai bát. Tôi có thể đếm từng món.\n\nDanh từ số ít: apple.\nDanh từ số nhiều: bananas, eggs, oranges, bottles, cups, bowls.\nCác danh từ trong bài đều chỉ từng vật riêng có thể đếm trực tiếp.', NULL, 4, 1, '2026-07-20 03:30:00', '2026-07-20 03:30:00');
INSERT INTO `lesson_sections` VALUES (98, 51, 'DIALOGUE', 'Hội thoại chọn thực phẩm', 'Shop assistant: Apples?\nMai: Two apples, please.\nShop assistant: Bananas?\nMai: Three bananas, please.\nShop assistant: Eggs?\nMai: Four eggs, please.\nShop assistant: Oranges?\nMai: One orange, please.\n\nDịch:\nNhân viên: Táo?\nMai: Cho tôi hai quả táo.\nNhân viên: Chuối?\nMai: Cho tôi ba quả chuối.\nNhân viên: Trứng?\nMai: Cho tôi bốn quả trứng.\nNhân viên: Cam?\nMai: Cho tôi một quả cam.', NULL, 5, 1, '2026-07-20 03:30:00', '2026-07-20 03:30:00');
INSERT INTO `lesson_sections` VALUES (99, 51, 'SPEAKING', 'Luyện đếm bằng đồ vật và tranh', 'Chuẩn bị thực phẩm thật, đồ chơi hoặc tranh có táo, chuối, trứng, cam, chai, cốc và bát.\nBước 1: chọn một vật và nói dạng số ít: one apple, an egg, a cup.\nBước 2: thêm vật rồi nói dạng số nhiều: two apples, three eggs, four cups.\nBước 3: tạo ít nhất sáu cụm số lượng khác nhau.\nBước 4: ghi âm 30–45 giây, chỉ vào từng nhóm và đọc số lượng.\nTiêu chí: đếm đúng, dùng đúng số ít/số nhiều và phát âm rõ. Chưa cần dùng some, any, much hoặc many.', NULL, 6, 1, '2026-07-20 03:30:00', '2026-07-20 03:30:00');
INSERT INTO `lesson_sections` VALUES (100, 51, 'VIDEO_SCRIPT', 'Kịch bản video', 'Chào bạn! Hôm nay chúng ta học countable nouns – danh từ đếm được.\nTrên bàn có ba quả táo. Tôi có thể chỉ vào từng quả và đếm: one apple, two apples, three apples. Apple là danh từ đếm được.\nHãy làm tương tự với banana, egg và orange. Một đơn vị dùng dạng số ít: an egg. Nhiều hơn một dùng dạng số nhiều: three eggs. Đây là kiến thức bạn đã gặp ở Unit 2.\nBây giờ hãy đếm chai, cốc và bát: two bottles, three cups, four bowls.\nBài tiếp theo sẽ giới thiệu một nhóm danh từ khác không được đếm trực tiếp theo cách này.', NULL, 7, 1, '2026-07-20 03:30:00', '2026-07-20 03:30:00');
INSERT INTO `lesson_sections` VALUES (101, 51, 'SUMMARY', 'Tóm tắt Bài 1', 'Danh từ đếm được chỉ người hoặc vật có thể tách thành từng đơn vị để đếm.\nMột đơn vị: one apple, a banana, an egg.\nNhiều đơn vị: two apples, three bananas, four eggs.\nCác ví dụ khác: orange, bottle, cup, bowl, plate, sandwich và carrot.\nBài học kế thừa quy tắc số ít, số nhiều và a/an từ Unit 2. Danh từ không đếm được sẽ được học riêng ở Bài 2.', NULL, 8, 1, '2026-07-20 03:30:00', '2026-07-20 03:30:00');
INSERT INTO `lesson_sections` VALUES (102, 61, 'THEORY', 'Ôn động từ và làm quen dạng -ing', 'Động từ (verb) cho biết hành động như play, read, cook, sleep, run và swim. Khái niệm này đã được học ở Unit 4.\nKhi thêm ing, hình thức của động từ thay đổi: play → playing; read → reading; run → running. Dạng mới được gọi là verb-ing hoặc dạng -ing.\nKhông phải động từ nào cũng chỉ ghép thêm ba chữ ing. Ta cần nhìn phần cuối của động từ để chọn quy tắc phù hợp.\nBài này chỉ học cách viết dạng -ing. Bài 2 mới ghép dạng này với am, is và are để tạo hiện tại tiếp diễn.', NULL, 1, 1, '2026-07-20 04:00:00', '2026-07-20 04:00:00');
INSERT INTO `lesson_sections` VALUES (103, 61, 'THEORY', 'Bốn quy tắc thêm ing', 'QUY TẮC 1 – Phần lớn động từ: thêm ing.\nplay → playing; read → reading; cook → cooking; sleep → sleeping; sing → singing.\n\nQUY TẮC 2 – Động từ kết thúc bằng e câm: bỏ e rồi thêm ing.\nmake → making; write → writing; dance → dancing; use → using; drive → driving.\nLưu ý đơn giản: see kết thúc bằng ee nên giữ nguyên và thêm ing: seeing.\n\nQUY TẮC 3 – Động từ ngắn dạng phụ âm – nguyên âm – phụ âm: gấp đôi phụ âm cuối rồi thêm ing.\nrun → running; swim → swimming; sit → sitting.\nKhông gấp đôi w, x hoặc y: play → playing.\n\nQUY TẮC 4 – Động từ kết thúc bằng ie: đổi ie thành y rồi thêm ing.\nlie → lying; tie → tying; die → dying.\n\nBẢNG SO SÁNH BẮT BUỘC:\nĐộng từ | Cách đổi | Dạng -ing\nplay | thêm ing | playing\nmake | bỏ e, thêm ing | making\nrun | gấp đôi n, thêm ing | running.', NULL, 2, 1, '2026-07-20 04:00:00', '2026-07-20 04:00:00');
INSERT INTO `lesson_sections` VALUES (104, 61, 'PRONUNCIATION', 'Phát âm đuôi -ing', 'Đuôi -ing thường được phát âm /ɪŋ/. Âm cuối là /ŋ/, không đọc thành “inh” hoặc thêm âm gờ.\nplaying /ˈpleɪ.ɪŋ/\nmaking /ˈmeɪ.kɪŋ/\nrunning /ˈrʌn.ɪŋ/\nreading /ˈriː.dɪŋ/\nwriting /ˈraɪ.tɪŋ/\nswimming /ˈswɪm.ɪŋ/\nLuyện chậm theo hai phần rồi ghép lại: play – ing; make – ing; run – ning; swim – ming.', NULL, 3, 1, '2026-07-20 04:00:00', '2026-07-20 04:00:00');
INSERT INTO `lesson_sections` VALUES (105, 61, 'READING', 'Bảng thẻ hành động', 'Thẻ 1: play → playing. Chỉ thêm ing.\nThẻ 2: read → reading. Chỉ thêm ing.\nThẻ 3: make → making. Bỏ e rồi thêm ing.\nThẻ 4: write → writing. Bỏ e rồi thêm ing.\nThẻ 5: run → running. Gấp đôi n rồi thêm ing.\nThẻ 6: swim → swimming. Gấp đôi m rồi thêm ing.\nThẻ 7: lie → lying. Đổi ie thành y rồi thêm ing.\n\nNhiệm vụ: che phần bên phải, nhìn động từ gốc và tự viết dạng -ing. Sau đó mở đáp án để kiểm tra.', NULL, 4, 1, '2026-07-20 04:00:00', '2026-07-20 04:00:00');
INSERT INTO `lesson_sections` VALUES (106, 61, 'DIALOGUE', 'Hội thoại luyện biến đổi từ', 'Teacher: Base verb: play.\nNam: Playing.\nTeacher: Good. Base verb: make.\nNam: Making.\nTeacher: What do you remove?\nNam: The final e.\nTeacher: Great. Base verb: run.\nNam: Running.\nTeacher: What do you double?\nNam: The final n.\nTeacher: Excellent!\n\nMục tiêu của hội thoại là nói động từ gốc, dạng -ing và thao tác biến đổi; chưa tạo câu hiện tại tiếp diễn.', NULL, 5, 1, '2026-07-20 04:00:00', '2026-07-20 04:00:00');
INSERT INTO `lesson_sections` VALUES (107, 61, 'SPEAKING', 'Luyện nói và viết dạng -ing', 'Bước 1: đọc mười động từ gốc: play, read, cook, sleep, make, write, dance, run, swim, lie.\nBước 2: nói dạng -ing tương ứng.\nBước 3: giải thích ngắn quy tắc bằng tiếng Việt: thêm ing; bỏ e; gấp đôi phụ âm; đổi ie thành y.\nBước 4: viết lại mười cặp từ và ghi âm phần đọc trong 30–45 giây.\nTiêu chí: viết đúng dạng, chọn đúng quy tắc và phát âm rõ /ɪŋ/. Chưa cần đặt câu với am/is/are.', NULL, 6, 1, '2026-07-20 04:00:00', '2026-07-20 04:00:00');
INSERT INTO `lesson_sections` VALUES (108, 61, 'VIDEO_SCRIPT', 'Kịch bản video', 'Chào bạn! Hôm nay chúng ta ôn động từ và học cách tạo dạng -ing.\nĐầu tiên là play. Đây là động từ thông thường nên chỉ thêm ing: playing.\nTiếp theo là make. Make kết thúc bằng e câm, vì vậy bỏ e rồi thêm ing: making.\nCuối cùng là run. Run là động từ ngắn có dạng phụ âm – nguyên âm – phụ âm, vì vậy gấp đôi n: running.\nHãy nhìn bảng: play → playing; make → making; run → running.\nCòn một nhóm nhỏ kết thúc bằng ie: lie → lying.\nHôm nay chúng ta chỉ biến đổi từ. Bài tiếp theo sẽ dùng các dạng này với am, is và are.', NULL, 7, 1, '2026-07-20 04:00:00', '2026-07-20 04:00:00');
INSERT INTO `lesson_sections` VALUES (109, 61, 'SUMMARY', 'Tóm tắt Bài 1', 'Phần lớn động từ: thêm ing – play → playing.\nĐộng từ kết thúc bằng e câm: bỏ e rồi thêm ing – make → making.\nĐộng từ ngắn dạng phụ âm – nguyên âm – phụ âm: gấp đôi phụ âm cuối – run → running.\nĐộng từ kết thúc bằng ie: đổi ie thành y rồi thêm ing – lie → lying.\nĐuôi -ing phát âm /ɪŋ/.\nBài này chỉ học cách tạo dạng từ; hiện tại tiếp diễn với am/is/are thuộc Bài 2.', NULL, 8, 1, '2026-07-20 04:00:00', '2026-07-20 04:00:00');
INSERT INTO `lesson_sections` VALUES (110, 71, 'THEORY', 'Hiện tại và quá khứ', 'Hiện tại là thời gian bây giờ, hôm nay hoặc thời điểm đang được nói tới. Ta dùng am, is và are đã học ở Unit 1: I am happy today. She is at school now. They are busy today.\nQuá khứ là thời gian đã kết thúc như yesterday, last night hoặc last week. Khi câu vẫn dùng động từ to be, am/is đổi thành was và are đổi thành were: I was happy yesterday. She was at home last night. They were busy last week.\nHãy hình dung một đường thời gian: YESTERDAY ← TODAY. Am/is/are đứng ở phía TODAY; was/were đứng ở phía YESTERDAY.\nBài này chỉ tập trung vào dạng quá khứ của to be, chưa mở rộng sang nhiều động từ quá khứ khác.', NULL, 1, 1, '2026-07-20 04:30:00', '2026-07-20 04:30:00');
INSERT INTO `lesson_sections` VALUES (111, 71, 'THEORY', 'Bảng so sánh am/is/are và was/were', 'BẢNG CHUYỂN ĐỔI:\nChủ ngữ | Hiện tại | Quá khứ\nI | am | was\nhe / she / it | is | was\nyou / we / they | are | were\n\nTÓM TẮT BẮT BUỘC:\nam/is → was\nare → were\n\nVí dụ:\nI am tired today. → I was tired yesterday.\nHe is at home now. → He was at home last night.\nWe are happy today. → We were happy yesterday.\n\nPhủ định cơ bản: was not / wasn’t; were not / weren’t.\nCâu hỏi cơ bản: Was she at home? Were they at school?\nKhông dùng did với was/were.', NULL, 2, 1, '2026-07-20 04:30:00', '2026-07-20 04:30:00');
INSERT INTO `lesson_sections` VALUES (112, 71, 'PRONUNCIATION', 'Phát âm was và were', 'was /wɒz/ hoặc /wəz/: âm cuối thường là /z/.\nwere /wɜːr/ hoặc /wər/: chú ý âm /w/ ở đầu.\nwasn’t /ˈwɒz.ənt/: dạng rút gọn của was not.\nweren’t /wɜːrnt/: dạng rút gọn của were not.\nyesterday /ˈjes.tər.deɪ/: nhấn âm đầu.\nLuyện theo cặp: am – was; is – was; are – were; was not – wasn’t; were not – weren’t.', NULL, 3, 1, '2026-07-20 04:30:00', '2026-07-20 04:30:00');
INSERT INTO `lesson_sections` VALUES (113, 71, 'READING', 'Bài đọc: Hôm nay và hôm qua', 'Today, I am happy. Yesterday, I was tired. Today, Mai is at school. Last night, she was at home. Today, Nam and Mai are busy. Last week, they were free.\n\nDịch: Hôm nay tôi vui. Hôm qua tôi mệt. Hôm nay Mai ở trường. Tối qua cô ấy ở nhà. Hôm nay Nam và Mai bận. Tuần trước họ rảnh.\n\nHiện tại: am, is, are đi với today.\nQuá khứ: was, were đi với yesterday, last night và last week.\nBài đọc chỉ thay đổi động từ to be; chưa sử dụng các động từ quá khứ khác.', NULL, 4, 1, '2026-07-20 04:30:00', '2026-07-20 04:30:00');
INSERT INTO `lesson_sections` VALUES (114, 71, 'DIALOGUE', 'Hội thoại về ngày hôm qua', 'Mai: Were you at school yesterday?\nNam: No, I wasn’t. I was at home.\nMai: Was your sister at home, too?\nNam: Yes, she was.\nMai: Were your parents at home?\nNam: No, they weren’t.\n\nDịch:\nMai: Hôm qua bạn có ở trường không?\nNam: Không. Tôi ở nhà.\nMai: Chị/em gái của bạn cũng ở nhà phải không?\nNam: Đúng vậy.\nMai: Bố mẹ bạn có ở nhà không?\nNam: Không.', NULL, 5, 1, '2026-07-20 04:30:00', '2026-07-20 04:30:00');
INSERT INTO `lesson_sections` VALUES (115, 71, 'SPEAKING', 'Luyện nói theo dòng thời gian', 'Bước 1: vẽ hai cột TODAY và YESTERDAY.\nBước 2: chọn trạng thái hoặc địa điểm: happy, tired, busy, at home, at school.\nBước 3: nói một câu hiện tại và một câu quá khứ:\n- I am happy today. I was tired yesterday.\n- She is at school today. She was at home yesterday.\n- We are busy today. We were free yesterday.\nBước 4: ghi âm 30–45 giây với ít nhất sáu câu.\nTiêu chí: dùng đúng am/is/are ở hiện tại, was/were ở quá khứ và mốc thời gian phù hợp.', NULL, 6, 1, '2026-07-20 04:30:00', '2026-07-20 04:30:00');
INSERT INTO `lesson_sections` VALUES (116, 71, 'VIDEO_SCRIPT', 'Kịch bản video', 'Chào bạn! Ở Unit 1, bạn đã học I am, he is và they are để nói về hiện tại. Hôm nay chúng ta lùi về quá khứ.\nHãy nhìn dòng thời gian: yesterday ở bên trái và today ở bên phải. I am happy today đổi thành I was happy yesterday. She is at school today đổi thành She was at home yesterday. They are busy today đổi thành They were busy yesterday.\nHãy nhớ bảng ngắn: am/is → was; are → were. I, he, she, it dùng was. You, we, they dùng were.\nBài này chỉ học quá khứ của to be. Những động từ quá khứ khác sẽ bắt đầu từ Bài 2.', NULL, 7, 1, '2026-07-20 04:30:00', '2026-07-20 04:30:00');
INSERT INTO `lesson_sections` VALUES (117, 71, 'SUMMARY', 'Tóm tắt Bài 1', 'Hiện tại dùng am, is, are; quá khứ của to be dùng was và were.\nam/is → was: I was; he was; she was; it was.\nare → were: you were; we were; they were.\nMốc hiện tại: now, today. Mốc quá khứ: yesterday, last night, last week.\nPhủ định: was not/wasn’t; were not/weren’t. Câu hỏi đưa was/were lên trước chủ ngữ.\nBài này chưa học các động từ quá khứ có quy tắc hoặc bất quy tắc khác.', NULL, 8, 1, '2026-07-20 04:30:00', '2026-07-20 04:30:00');

-- ----------------------------
-- Table structure for lessons
-- ----------------------------
DROP TABLE IF EXISTS `lessons`;
CREATE TABLE `lessons`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `unit_id` bigint NOT NULL,
  `sort_order` int NOT NULL DEFAULT 0,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `objective` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `estimated_minutes` int NOT NULL DEFAULT 15,
  `passing_score` decimal(5, 2) NOT NULL DEFAULT 60.00,
  `video_url` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `video_file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `video_content_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `video_size` bigint NULL DEFAULT NULL,
  `lesson_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'READING',
  `level` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'BEGINNER',
  `content` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `created_by` bigint NULL DEFAULT NULL,
  `is_active` tinyint(1) NULL DEFAULT 1,
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'PUBLISHED',
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `file_content_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `file_size` bigint NULL DEFAULT NULL,
  `file_data` longblob NULL,
  `created_at` datetime NULL DEFAULT current_timestamp(),
  `updated_at` datetime NULL DEFAULT current_timestamp() ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_lessons_unit_sort`(`unit_id` ASC, `sort_order` ASC) USING BTREE,
  INDEX `fk_lessons_unit`(`unit_id` ASC) USING BTREE,
  INDEX `idx_lessons_status_active_updated`(`status` ASC, `is_active` ASC, `updated_at` ASC) USING BTREE,
  INDEX `idx_lessons_level_status_active`(`level` ASC, `status` ASC, `is_active` ASC) USING BTREE,
  INDEX `idx_lessons_created_by`(`created_by` ASC) USING BTREE,
  CONSTRAINT `fk_lessons_unit` FOREIGN KEY (`unit_id`) REFERENCES `units` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 91 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of lessons
-- ----------------------------
INSERT INTO `lessons` VALUES (3, 2, 1, 'Bài 1: Danh từ là gì? Danh từ chỉ người, vật và nơi chốn', 'Giới thiệu danh từ bằng những người, đồ vật và địa điểm quen thuộc ở trường học và trong nhà.', 'Hiểu danh từ là từ dùng để gọi tên; nhận biết và phân loại được danh từ chỉ người, đồ vật và nơi chốn; gọi tên được ít nhất sáu danh từ quen thuộc; chưa đi sâu vào danh từ số nhiều.', 55, 60.00, 'https://drive.google.com/file/d/1HPuS2aYcSaE8abqDEpydZUNw_Cx3ECEE/view', NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'ENGLISH TITLE: What Is a Noun? People, Things and Places\nTRÌNH ĐỘ: Beginner – Pre-A1/A1\n\nMỤC TIÊU BÀI HỌC:\n- Hiểu noun là từ dùng để gọi tên.\n- Nhận biết ba nhóm cơ bản: person, thing và place.\n- Phân loại được từ quen thuộc ở trường và ở nhà.\n- Nói được ít nhất sáu danh từ đơn giản.\n\nKIẾN THỨC TRỌNG TÂM:\nNoun = a word that names a person, a thing or a place.\nDanh từ là từ dùng để gọi tên người, đồ vật hoặc nơi chốn.\n\nPERSON – NGƯỜI:\nteacher, student, friend.\nVí dụ: She is a teacher. Teacher là danh từ vì từ này gọi tên một người.\n\nTHING – ĐỒ VẬT:\nbook, pen, bag, chair.\nVí dụ: It is a book. Book là danh từ vì từ này gọi tên một đồ vật.\n\nPLACE – NƠI CHỐN:\nclassroom, school, home.\nVí dụ: School is a place. School là danh từ vì từ này gọi tên một nơi.\n\nMẸO NHẬN BIẾT:\nHỏi ba câu: Đây có phải là người không? Đây có phải là đồ vật không? Đây có phải là nơi chốn không? Nếu có, từ dùng để gọi tên đó là danh từ.\n\nTÌNH HUỐNG GẦN GŨI:\nTrong lớp học có teacher, student, book, pen, bag và classroom. Ở nhà có family, table, chair và home. Những từ gọi tên người, vật hoặc nơi đều là danh từ.\n\nLƯU Ý GIỚI HẠN BÀI HỌC:\nBài này tập trung vào một người, một đồ vật hoặc một nơi. Chưa học quy tắc thêm s/es; nội dung đó thuộc Bài 2 và Bài 3.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-06-25 02:14:13', '2026-08-27 20:42:18');
INSERT INTO `lessons` VALUES (4, 2, 2, 'Đại từ bất định', '', NULL, 15, 60.00, NULL, NULL, NULL, NULL, 'READING', 'BEGINNER', 'Cấu trúc: some/any/all/both/either/neither + of + determiner/pronoun + noun\r\n\r\nGiải thích: Dùng để nói về người hoặc vật không xác định rõ; động từ chia theo danh từ hoặc đại từ phía sau.\r\n\r\nVí dụ: Most of the information was useful.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-06-25 02:14:13', '2026-07-18 21:25:24');
INSERT INTO `lessons` VALUES (5, 3, 1, 'Bài 1: Tính từ là gì?', 'Giới thiệu tính từ bằng hình dung và tình huống thực tế; phân biệt tính từ với danh từ qua ví dụ đơn giản.', 'Hiểu tính từ là từ dùng để miêu tả; phân biệt được danh từ và tính từ; nhận biết tính từ trong các câu đơn giản với to be; nói được ba câu miêu tả một người.', 55, 60.00, 'https://drive.google.com/file/d/1HN55KbkBlMh0KGOg4smGgLgwJGtI7SZi/view', NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'ENGLISH TITLE: What Is an Adjective?\nTRÌNH ĐỘ: Beginner – A1\n\nMỤC TIÊU BÀI HỌC:\n- Hiểu adjective là từ dùng để miêu tả.\n- Phân biệt chức năng của noun và adjective.\n- Nhận biết tính từ trong câu có am, is hoặc are.\n- Dùng một số tính từ quen thuộc để hình dung một người.\n\nHÌNH DUNG ĐƠN GIẢN:\nDanh từ giống như nhãn tên. Khi nói teacher, student hoặc friend, ta biết đang nói về ai. Tính từ giống như màu sắc và chi tiết được thêm vào bức tranh. Tall cho biết chiều cao; young cho biết độ tuổi; kind cho biết tính cách; happy cho biết trạng thái.\n\nSO SÁNH DANH TỪ VÀ TÍNH TỪ:\nNoun = name: teacher, student, friend, book.\nAdjective = description: tall, short, young, old, kind, happy.\nVí dụ: Nam is a student. Student là danh từ. Nam is tall. Tall là tính từ. Lan is a friend. Friend là danh từ. Lan is kind. Kind là tính từ.\n\nVÍ DỤ VỚI TO BE ĐÃ HỌC:\nI am happy.\nYou are friendly.\nHe is tall.\nShe is young.\nWe are kind.\nThey are funny.\nTrong mỗi câu, am/is/are đã quen thuộc từ Unit 1; từ cuối câu giúp miêu tả chủ ngữ.\n\nTÌNH HUỐNG THỰC TẾ:\nTrong lớp, Nam là học sinh và Nam cao: Nam is a student. He is tall. Lan là bạn của Nam và Lan thân thiện: Lan is his friend. She is friendly. Student và friend gọi tên nên là danh từ. Tall và friendly miêu tả nên là tính từ.\n\nCÂU HỎI NHẬN BIẾT:\n- Từ này gọi tên người hoặc vật? Có thể là danh từ.\n- Từ này cho biết người hoặc vật như thế nào? Có thể là tính từ.\n\nGIỚI HẠN BÀI HỌC:\nBài này chỉ giúp nhận biết tính từ và hiểu chức năng miêu tả. Bài 2 sẽ học kỹ tính từ đứng sau to be. Bài 3 sẽ học tính từ đứng trước danh từ.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-06-25 02:14:13', '2026-08-27 20:42:49');
INSERT INTO `lessons` VALUES (6, 3, 2, 'Tính từ -ing và -ed', '', NULL, 15, 60.00, NULL, NULL, NULL, NULL, 'READING', 'BEGINNER', 'Cấu trúc: -ing describes the cause; -ed describes the feeling/result\r\n\r\nGiải thích: Tính từ -ing mô tả tính chất gây cảm xúc; tính từ -ed mô tả cảm xúc của người/vật chịu tác động.\r\n\r\nVí dụ: The movie was boring, so I felt bored.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-06-25 02:14:13', '2026-07-18 21:25:24');
INSERT INTO `lessons` VALUES (7, 3, 3, 'Vị trí và thứ tự tính từ', '', NULL, 15, 60.00, NULL, NULL, NULL, NULL, 'READING', 'BEGINNER', 'Cấu trúc: opinion + size + quality + shape + age + color + origin + material + type + purpose + noun\r\n\r\nGiải thích: Khi nhiều tính từ cùng bổ nghĩa cho một danh từ, cần đặt theo thứ tự tự nhiên.\r\n\r\nVí dụ: She bought a beautiful small wooden table.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-06-25 02:14:13', '2026-07-18 21:25:24');
INSERT INTO `lessons` VALUES (16, 2, 3, 'Bài 3: Danh từ số nhiều với s và es', 'Học cách chuyển danh từ số ít sang số nhiều bằng s hoặc es.', 'Thêm đúng s hoặc es vào các danh từ quen thuộc và dùng chúng sau số đếm.', 45, 60.00, 'https://drive.google.com/file/d/1HPt-1VfB1K_0OdZ8hAjt30j_Q8NPmL8U/view', NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: singular noun + s/es = plural noun. Phần lớn danh từ thêm s; danh từ kết thúc bằng s, x, ch hoặc sh thường thêm es.\n\nGiải thích: one book nhưng two books; one box nhưng two boxes. Sau số lớn hơn một, danh từ đếm được phải ở dạng số nhiều.\n\nVí dụ: I have two books. There are three boxes. She has four watches.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-08-28 10:41:13');
INSERT INTO `lessons` VALUES (17, 2, 4, 'Bài 4: Danh từ số nhiều bất quy tắc', 'Làm quen với những danh từ số nhiều không chỉ thêm s hoặc es.', 'Nhận biết và ghi nhớ các cặp số ít – số nhiều bất quy tắc thông dụng.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: man → men; woman → women; child → children; person → people; foot → feet; tooth → teeth.\n\nGiải thích: Một số danh từ đổi hình thức hoàn toàn khi chuyển sang số nhiều, vì vậy cần học theo từng cặp.\n\nVí dụ: One child is in the room. Three children are in the room. Two people are at school.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (18, 2, 5, 'Bài 5: Mạo từ a và an', 'Sử dụng a và an trước danh từ đếm được số ít.', 'Chọn a hoặc an dựa vào âm đầu của từ đứng sau.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: a + consonant sound; an + vowel sound.\n\nGiải thích: Dùng a trước âm phụ âm và an trước âm nguyên âm. Hãy nghe âm đầu, không chỉ nhìn chữ cái đầu.\n\nVí dụ: a book, a teacher, an apple, an egg, an engineer.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (19, 2, 6, 'Bài 6: Mạo từ the', 'Làm quen với the khi người nói và người nghe biết rõ đối tượng.', 'Phân biệt cách dùng cơ bản của a/an và the.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: the + singular noun hoặc plural noun.\n\nGiải thích: A/an giới thiệu một đối tượng chưa xác định; the nói về đối tượng đã được nhắc đến hoặc đã rõ trong tình huống.\n\nVí dụ: I see a book. The book is blue. Please close the door.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (20, 2, 7, 'Bài 7: This và that', 'Chỉ một người hoặc đồ vật ở gần hay ở xa.', 'Dùng đúng this và that với danh từ số ít.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: this + singular noun; that + singular noun.\n\nGiải thích: This dùng cho một người hoặc vật ở gần; that dùng cho một người hoặc vật ở xa.\n\nVí dụ: This is my pen. That is your bag. This book is new.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (21, 2, 8, 'Bài 8: These và those', 'Chỉ nhiều người hoặc đồ vật ở gần hay ở xa.', 'Dùng đúng these và those với danh từ số nhiều.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: these + plural noun; those + plural noun.\n\nGiải thích: These là dạng số nhiều gần; those là dạng số nhiều xa. Danh từ theo sau phải ở số nhiều.\n\nVí dụ: These are my books. Those are her shoes. These apples are red.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (22, 2, 9, 'Bài 9: Tính từ sở hữu và sở hữu cách', 'Nói một đồ vật thuộc về ai bằng my, your, his, her và sở hữu cách ’s.', 'Dùng tính từ sở hữu và tên người + ’s trong câu đơn giản.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: possessive adjective + noun; person + ’s + noun.\n\nGiải thích: My, your, his, her, our và their đứng trước danh từ. Tên người thêm ’s cũng biểu thị quyền sở hữu.\n\nVí dụ: This is my book. That is Lan’s bag. His pen is blue. Their house is big.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (23, 2, 10, 'Bài 10: Ôn tập danh từ và đồ vật xung quanh', 'Kết hợp danh từ, số nhiều, mạo từ, từ chỉ định và cách nói sở hữu.', 'Nói và viết 8–10 câu giới thiệu đồ vật, số lượng và quyền sở hữu.', 45, 60.00, NULL, NULL, NULL, NULL, 'PRACTICE', 'BEGINNER', 'Cấu trúc: a/an/the + noun; this/that + singular noun; these/those + plural noun; possessive adjective + noun.\n\nGiải thích: Hãy quan sát đồ vật quanh bạn, xác định số ít hoặc số nhiều, vị trí gần hoặc xa và chủ sở hữu.\n\nVí dụ: This is my book. These are Lan’s pens. That bag is new. Those boxes are heavy.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (24, 3, 4, 'Bài 4: Tính từ miêu tả ngoại hình', 'Học các tính từ cơ bản để miêu tả chiều cao, độ tuổi, tóc và ngoại hình.', 'Miêu tả ngoại hình một người bằng các câu ngắn với to be.', 45, 60.00, NULL, NULL, NULL, NULL, 'VOCABULARY', 'BEGINNER', 'Cấu trúc: subject + am/is/are + adjective.\n\nGiải thích: Tall, short, young, old, slim và strong giúp người nghe hình dung ngoại hình. Không thêm a/an trước tính từ đứng một mình sau to be.\n\nVí dụ: Nam is tall. His sister is young. They are strong. My grandfather is old.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (25, 3, 5, 'Bài 5: Tính từ miêu tả tính cách', 'Sử dụng các tính từ quen thuộc để nói về tính cách con người.', 'Nói được ít nhất năm câu về tính cách của bản thân hoặc người khác.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: subject + am/is/are + adjective; subject + am/is/are + adjective + and/but + adjective.\n\nGiải thích: Kind, friendly, funny, quiet, helpful và hardworking dùng để miêu tả tính cách. And nối hai đặc điểm cùng hướng; but nối hai đặc điểm tương phản.\n\nVí dụ: Lan is kind and friendly. Minh is quiet but helpful. My parents are hardworking.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (26, 3, 6, 'Bài 6: Have và has để miêu tả', 'Dùng have và has để nói một người có đặc điểm hoặc bộ phận nào đó.', 'Chọn đúng have hoặc has theo chủ ngữ.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: I/you/we/they + have; he/she/it + has.\n\nGiải thích: Have/has thường đi với danh từ như hair, eyes, a beard hoặc a round face. He, she, it dùng has; các chủ ngữ còn lại dùng have.\n\nVí dụ: I have black hair. She has brown eyes. They have round faces.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (27, 3, 7, 'Bài 7: Từ vựng về gia đình', 'Gọi tên các thành viên trong gia đình và nói mối quan hệ.', 'Sử dụng đúng các từ chỉ thành viên gia đình trong câu.', 45, 60.00, NULL, NULL, NULL, NULL, 'VOCABULARY', 'BEGINNER', 'Cấu trúc: This is my + family member; subject + is my + family member.\n\nGiải thích: Father, mother, brother, sister, grandfather và grandmother là các từ gia đình cơ bản. Parents chỉ bố mẹ; grandparents chỉ ông bà.\n\nVí dụ: This is my mother. Tom is my brother. They are my grandparents.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (28, 3, 8, 'Bài 8: Miêu tả một thành viên gia đình', 'Kết hợp tên, tuổi, ngoại hình và tính cách để giới thiệu người thân.', 'Viết và nói đoạn miêu tả 6–8 câu về một thành viên gia đình.', 45, 60.00, NULL, NULL, NULL, NULL, 'SPEAKING', 'BEGINNER', 'Cấu trúc: name + is; he/she + is + adjective; he/she + has + noun.\n\nGiải thích: Bắt đầu bằng mối quan hệ và tên, sau đó lần lượt nói tuổi, ngoại hình, tính cách và một điều người đó thích.\n\nVí dụ: This is my sister, Mai. She is young and friendly. She has long black hair. She is a student.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (29, 3, 9, 'Bài 9: Đọc và nói về một người', 'Đọc đoạn miêu tả ngắn và xác định thông tin quan trọng.', 'Trả lời câu hỏi và trình bày lại thông tin về một người.', 45, 60.00, NULL, NULL, NULL, NULL, 'READING', 'BEGINNER', 'Cấu trúc: Who is he/she? What is he/she like? What does he/she look like?\n\nGiải thích: Khi đọc, tìm tên, mối quan hệ, ngoại hình và tính cách. Sau đó dùng đại từ he hoặc she để tránh lặp tên.\n\nVí dụ: Mai is my friend. She is short and friendly. She has long hair. She is very helpful.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (30, 3, 10, 'Bài 10: Ôn tập miêu tả người', 'Ôn vị trí tính từ, have/has, ngoại hình, tính cách và gia đình.', 'Thực hiện bài nói 8–12 câu miêu tả một người quen.', 45, 60.00, NULL, NULL, NULL, NULL, 'PRACTICE', 'BEGINNER', 'Cấu trúc: to be + adjective; adjective + noun; have/has + noun.\n\nGiải thích: Một bài miêu tả hoàn chỉnh nên có phần giới thiệu, ngoại hình, tính cách, mối quan hệ và câu kết.\n\nVí dụ: My father is a kind man. He is tall. He has short black hair. He is friendly and hardworking.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (31, 4, 1, 'Bài 1: Động từ là gì? Các động từ thông dụng', 'Giới thiệu động từ qua hành động thực tế và phân biệt động từ với danh từ, tính từ bằng ví dụ dễ hiểu.', 'Hiểu động từ là từ chỉ hành động; phân biệt được danh từ, tính từ và động từ; nhận biết các động từ thông dụng; nói được ít nhất sáu câu hành động rất đơn giản.', 55, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'ENGLISH TITLE: What Is a Verb? Common Verbs\nTRÌNH ĐỘ: Beginner – A1\n\nMỤC TIÊU BÀI HỌC:\n- Hiểu verb là từ thường cho biết một hành động.\n- Phân biệt noun, adjective và verb.\n- Nhận biết các động từ quen thuộc trong sinh hoạt hằng ngày.\n- Nói được một số câu hành động rất ngắn.\n\nHÌNH DUNG ĐƠN GIẢN:\nDanh từ giống như nhãn tên trong một bức ảnh. Tính từ cho biết người hoặc vật trong ảnh như thế nào. Động từ biến bức ảnh thành một đoạn video vì nó cho biết điều gì đang được thực hiện.\nVí dụ: student là người học; happy miêu tả trạng thái; study là hành động học.\n\nPHÂN BIỆT BA LOẠI TỪ:\nNoun = name: student, teacher, book, school.\nAdjective = description: happy, kind, tall, young.\nVerb = action: study, read, work, cook.\nVí dụ: I am a student. Student là danh từ. I am happy. Happy là tính từ. I study. Study là động từ.\n\nĐỘNG TỪ TRONG HOẠT ĐỘNG HẰNG NGÀY:\nwake up – thức dậy; get up – ra khỏi giường; brush – chải; wash – rửa; eat – ăn; go – đi; study – học; work – làm việc; cook – nấu ăn; watch – xem; read – đọc.\n\nCÂU RẤT ĐƠN GIẢN:\nI wake up.\nI get up.\nI eat breakfast.\nI go to school.\nI study.\nI read.\nHãy xem đây là các mẫu câu quen thuộc ở bước đầu. Bài 2 mới bắt đầu giải thích cách dùng thì hiện tại đơn.\n\nHỌC QUA HÀNH ĐỘNG:\nLàm động tác đọc sách và nói read. Làm động tác nấu ăn và nói cook. Giả vờ đánh răng và nói brush. Khi cơ thể thực hiện hành động, hãy nói động từ tương ứng.\n\nMẸO NHẬN BIẾT:\nDanh từ trả lời “Ai hoặc cái gì?”. Tính từ trả lời “Như thế nào?”. Động từ trả lời “Làm gì?”.\n\nGIỚI HẠN BÀI HỌC:\nBài này chưa giải thích sâu thì hiện tại đơn, chưa học thêm s/es và chưa học do/does. Các nội dung đó sẽ được học trong những bài tiếp theo.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:30:00');
INSERT INTO `lessons` VALUES (32, 4, 2, 'Bài 2: Hiện tại đơn với I, you, we và they', 'Dùng động từ nguyên mẫu để nói thói quen và sự thật.', 'Tạo câu hiện tại đơn đúng với I, you, we và they.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: I/you/we/they + base verb.\n\nGiải thích: Với các chủ ngữ này, động từ giữ nguyên dạng gốc trong câu khẳng định. Hiện tại đơn thường nói thói quen hoặc việc lặp lại.\n\nVí dụ: I study English. We work every day. They play football on Sunday.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (33, 4, 3, 'Bài 3: Hiện tại đơn với he, she và it', 'Thêm s hoặc es vào động từ khi chủ ngữ là ngôi thứ ba số ít.', 'Chia đúng động từ với he, she và it.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: he/she/it + verb-s/es.\n\nGiải thích: Phần lớn động từ thêm s; động từ kết thúc bằng s, x, ch, sh hoặc o thường thêm es. Have đổi thành has.\n\nVí dụ: He works at home. She watches TV. It goes fast. Lan has breakfast at seven.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (34, 4, 4, 'Bài 4: Câu phủ định với do not và does not', 'Tạo câu phủ định ở hiện tại đơn.', 'Dùng đúng don’t hoặc doesn’t và đưa động từ về dạng gốc.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: I/you/we/they + do not + base verb; he/she/it + does not + base verb.\n\nGiải thích: Sau do not hoặc does not, động từ luôn ở dạng gốc. Không thêm s vào động từ sau doesn’t.\n\nVí dụ: I don’t drink coffee. She doesn’t work on Sunday. He doesn’t watches là sai; phải nói He doesn’t watch.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (35, 4, 5, 'Bài 5: Câu hỏi với Do và Does', 'Hỏi về thói quen và hoạt động thường xuyên.', 'Tạo câu hỏi và trả lời ngắn với do/does.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: Do/Does + subject + base verb?\n\nGiải thích: Dùng Do với I, you, we, they; dùng Does với he, she, it. Động từ sau chủ ngữ giữ dạng gốc.\n\nVí dụ: Do you study English? Yes, I do. Does she work here? No, she doesn’t.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (36, 4, 6, 'Bài 6: Trạng từ tần suất', 'Nói một hoạt động xảy ra thường xuyên đến mức nào.', 'Đặt always, usually, often, sometimes và never đúng vị trí.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: subject + frequency adverb + main verb; subject + to be + frequency adverb.\n\nGiải thích: Trạng từ tần suất thường đứng trước động từ thường nhưng đứng sau am/is/are.\n\nVí dụ: I usually get up early. She often reads books. He is always busy. They are never late.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (37, 4, 7, 'Bài 7: Nói giờ và mốc thời gian', 'Hỏi giờ và nói thời điểm thực hiện hoạt động.', 'Sử dụng at với giờ và các cụm thời gian cơ bản.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: What time is it? It is + time; subject + verb + at + time.\n\nGiải thích: Dùng o’clock cho giờ đúng; half past cho giờ rưỡi. At đứng trước một giờ cụ thể.\n\nVí dụ: It is seven o’clock. I get up at six thirty. She starts work at eight.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (38, 4, 8, 'Bài 8: Hoạt động hằng ngày', 'Sắp xếp và kể lại các hoạt động trong một ngày.', 'Dùng hiện tại đơn và từ nối để trình bày lịch sinh hoạt.', 45, 60.00, NULL, NULL, NULL, NULL, 'SPEAKING', 'BEGINNER', 'Cấu trúc: First/Then/After that/Finally + subject + present simple verb.\n\nGiải thích: Dùng các từ chỉ trình tự để bài nói tự nhiên và dễ theo dõi. Kèm giờ hoặc buổi trong ngày khi cần.\n\nVí dụ: First, I get up at six. Then I have breakfast. After that, I go to work. Finally, I go to bed.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (39, 4, 9, 'Bài 9: Hỏi và trả lời về thói quen', 'Thực hành hội thoại về lịch sinh hoạt và tần suất.', 'Đặt câu hỏi phù hợp và trả lời bằng câu đầy đủ.', 45, 60.00, NULL, NULL, NULL, NULL, 'SPEAKING', 'BEGINNER', 'Cấu trúc: What time do you...? How often do you...? Do you...?\n\nGiải thích: What time hỏi thời điểm; how often hỏi tần suất; do/does tạo câu hỏi Yes/No.\n\nVí dụ: What time do you get up? I get up at six. How often do you exercise? I exercise three times a week.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (40, 4, 10, 'Bài 10: Ôn tập một ngày của tôi', 'Kết hợp hiện tại đơn, tần suất và giờ giấc.', 'Trình bày một ngày bằng 10–15 câu và trả lời câu hỏi.', 45, 60.00, NULL, NULL, NULL, NULL, 'PRACTICE', 'BEGINNER', 'Cấu trúc: present simple + time expression + frequency adverb.\n\nGiải thích: Kiểm tra chủ ngữ, dạng động từ, vị trí trạng từ và mốc thời gian trước khi hoàn thành bài nói.\n\nVí dụ: I usually get up at six. I go to work at eight. I sometimes exercise after work. I don’t work on Sunday.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (41, 5, 1, 'Bài 1: Giới từ là gì?', 'Giới thiệu giới từ chỉ vị trí bằng đồ vật thật và các tình huống gần gũi như sách trên bàn, bút trong túi và mèo dưới ghế.', 'Hiểu giới từ giúp diễn tả vị trí; nhận biết in, on và under trong câu đơn giản; hỏi và trả lời được vị trí của một số đồ vật quen thuộc.', 55, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'ENGLISH TITLE: What Is a Preposition?\nTRÌNH ĐỘ: Beginner – A1\n\nMỤC TIÊU BÀI HỌC:\n- Hiểu giới từ chỉ vị trí cho biết người hoặc đồ vật ở đâu.\n- Nhận biết ba từ làm quen: in, on và under.\n- Hiểu mối quan hệ giữa đồ vật và vật làm mốc.\n- Nói được một số câu vị trí rất đơn giản.\n\nHÌNH DUNG ĐƠN GIẢN:\nBook và table là hai danh từ gọi tên đồ vật. Tuy nhiên, hai từ này chưa cho biết quyển sách ở đâu. Khi thêm on vào câu The book is on the table, người nghe biết quyển sách nằm trên mặt bàn. On là giới từ vì nó cho biết mối quan hệ vị trí giữa book và table.\n\nBA TÌNH HUỐNG GẦN GŨI:\n1. Đặt cây bút vào túi: The pen is in the bag. In cho biết bút ở bên trong túi.\n2. Đặt quyển sách lên bàn: The book is on the table. On cho biết sách ở trên và chạm vào mặt bàn.\n3. Hình dung con mèo nằm dưới ghế: The cat is under the chair. Under cho biết mèo ở phía dưới ghế.\n\nCÂU HỎI VỊ TRÍ:\nWhere is the book? – It is on the table.\nWhere is the pen? – It is in the bag.\nWhere is the cat? – It is under the chair.\n\nMẪU CÂU QUAN SÁT:\nĐồ vật + is + giới từ + nơi hoặc vật làm mốc.\nVí dụ: The book is on the table.\nHọc viên chưa cần ghi nhớ tên các thành phần của công thức; hãy nhìn, đặt đồ vật và nói vị trí.\n\nHỌC QUA VẬT THẬT:\nDùng sách, bút, túi, hộp, bàn và ghế. Thay đổi vị trí của đồ vật rồi chọn in, on hoặc under. Mỗi lần thay đổi vị trí, hãy nói một câu tiếng Anh.\n\nGIỚI HẠN BÀI HỌC:\nBài này chỉ giới thiệu chức năng của giới từ và làm quen với in, on, under. Chưa học next to, behind, in front of, between, opposite hoặc near. Bài 2 sẽ giải thích kỹ ba giới từ cơ bản.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 03:00:00');
INSERT INTO `lessons` VALUES (42, 5, 2, 'Bài 2: Next to, between, behind và in front of', 'Mở rộng các giới từ chỉ vị trí thường gặp.', 'Miêu tả vị trí một người hoặc đồ vật so với vật khác.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: subject + is/are + preposition + noun.\n\nGiải thích: Next to là bên cạnh; between là ở giữa hai đối tượng; behind là phía sau; in front of là phía trước.\n\nVí dụ: The bank is next to the school. The chair is between the tables. The car is in front of the house.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (43, 5, 3, 'Bài 3: There is và there are', 'Nói trong một nơi có một hoặc nhiều người, vật.', 'Chọn đúng there is hoặc there are.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: There is + singular noun; There are + plural noun.\n\nGiải thích: There is dùng với một người hoặc vật; there are dùng với nhiều người hoặc vật.\n\nVí dụ: There is a bed in the room. There are two chairs in the kitchen.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (44, 5, 4, 'Bài 4: Phủ định với there is và there are', 'Nói một người hoặc vật không có trong một nơi.', 'Tạo câu phủ định đúng với there isn’t và there aren’t.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: There is not + singular noun; There are not + plural noun.\n\nGiải thích: Có thể viết tắt there is not thành there isn’t và there are not thành there aren’t.\n\nVí dụ: There isn’t a TV in my room. There aren’t any shops near my house.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (45, 5, 5, 'Bài 5: Câu hỏi với Is there và Are there', 'Hỏi trong một nơi có người hoặc vật nào đó không.', 'Đặt câu hỏi và trả lời ngắn với there is/are.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: Is there + singular noun? Are there + plural noun?\n\nGiải thích: Đưa is hoặc are lên đầu câu. Câu trả lời ngắn giữ lại there: Yes, there is; No, there aren’t.\n\nVí dụ: Is there a bathroom? Yes, there is. Are there two bedrooms? No, there aren’t.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (46, 5, 6, 'Bài 6: Phòng và đồ đạc trong nhà', 'Học từ vựng về các phòng và vật dụng quen thuộc.', 'Miêu tả một căn phòng bằng giới từ và there is/are.', 45, 60.00, NULL, NULL, NULL, NULL, 'VOCABULARY', 'BEGINNER', 'Cấu trúc: There is/are + furniture + preposition + place.\n\nGiải thích: Living room, bedroom, kitchen và bathroom là các phòng cơ bản; bed, sofa, table, chair và wardrobe là đồ đạc.\n\nVí dụ: There is a sofa in the living room. The lamp is next to the bed.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (47, 5, 7, 'Bài 7: Địa điểm trong thành phố', 'Gọi tên các địa điểm thường gặp khi đi lại.', 'Dùng từ vựng thành phố trong câu hỏi và câu miêu tả.', 45, 60.00, NULL, NULL, NULL, NULL, 'VOCABULARY', 'BEGINNER', 'Cấu trúc: The + place + is + preposition + location.\n\nGiải thích: Bank, hospital, supermarket, school, park, bus stop và post office là các địa điểm cơ bản.\n\nVí dụ: The bank is near the supermarket. The bus stop is in front of the park.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (48, 5, 8, 'Bài 8: Hỏi và chỉ đường', 'Hỏi vị trí và hướng dẫn đường đi bằng mẫu câu đơn giản.', 'Thực hiện hội thoại hỏi đường ngắn.', 45, 60.00, NULL, NULL, NULL, NULL, 'SPEAKING', 'BEGINNER', 'Cấu trúc: Where is...? Go straight. Turn left/right. It is on your left/right.\n\nGiải thích: Bắt đầu bằng hướng di chuyển, sau đó nói chỗ rẽ và vị trí cuối cùng.\n\nVí dụ: Where is the bank? Go straight, turn left, and the bank is on your right.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (49, 5, 9, 'Bài 9: Miêu tả nhà và khu vực sống', 'Kết hợp phòng, đồ đạc, vị trí và địa điểm gần nhà.', 'Viết hoặc nói đoạn miêu tả 8–10 câu.', 45, 60.00, NULL, NULL, NULL, NULL, 'WRITING', 'BEGINNER', 'Cấu trúc: My house has...; There is/are...; ... is next to/near...\n\nGiải thích: Đi từ thông tin chung về ngôi nhà đến từng phòng, sau đó nói những địa điểm ở khu vực xung quanh.\n\nVí dụ: My house is small. There are two bedrooms. There is a park near my house.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (50, 5, 10, 'Bài 10: Ôn tập nhà cửa và địa điểm', 'Ôn giới từ, there is/are, từ vựng nhà cửa và hỏi đường.', 'Miêu tả nhà và hoàn thành hội thoại hỏi đường.', 45, 60.00, NULL, NULL, NULL, NULL, 'PRACTICE', 'BEGINNER', 'Cấu trúc: there is/are + noun + place; Where is...? + direction.\n\nGiải thích: Kiểm tra số ít, số nhiều, giới từ và hướng trái/phải trước khi trả lời.\n\nVí dụ: There are two chairs in the kitchen. The post office is between the bank and the supermarket.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (51, 6, 1, 'Bài 1: Danh từ đếm được', 'Giới thiệu danh từ đếm được bằng thực phẩm và đồ vật có thể tách thành từng đơn vị để đếm trực tiếp.', 'Hiểu danh từ đếm được; kế thừa kiến thức số ít, số nhiều và a/an từ Unit 2; đếm và nói được số lượng của các thực phẩm, đồ vật quen thuộc.', 55, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'ENGLISH TITLE: Countable Nouns\nTRÌNH ĐỘ: Beginner – A1\n\nMỤC TIÊU BÀI HỌC:\n- Hiểu danh từ đếm được gọi tên người hoặc vật có thể đếm từng đơn vị.\n- Ôn lại danh từ số ít và số nhiều từ Unit 2.\n- Ôn a/an trước danh từ đếm được số ít.\n- Đếm được một số thực phẩm và vật chứa quen thuộc.\n\nHÌNH DUNG ĐƠN GIẢN:\nHãy đặt ba quả táo lên bàn. Bạn có thể chạm vào từng quả và nói one, two, three. Mỗi quả táo là một đơn vị riêng. Vì vậy apple là danh từ đếm được.\nLàm tương tự với banana, egg, orange, bottle, cup và bowl. Nếu có thể tách từng người hoặc vật và đếm bằng số, danh từ đó là countable noun.\n\nKẾ THỪA KIẾN THỨC UNIT 2:\nMột đơn vị dùng danh từ số ít:\none apple; a banana; an egg; an orange.\nTừ hai đơn vị trở lên dùng danh từ số nhiều:\ntwo apples; three bananas; four eggs; five oranges.\nBài này sử dụng lại quy tắc thêm s/es đã học; không dạy lại toàn bộ quy tắc số nhiều.\n\nTHỰC PHẨM CÓ THỂ ĐẾM TRỰC TIẾP:\napple – apples; banana – bananas; egg – eggs; orange – oranges; sandwich – sandwiches; carrot – carrots.\nHãy hình dung từng quả, từng chiếc hoặc từng phần riêng biệt.\n\nVẬT CHỨA CÓ THỂ ĐẾM:\none bottle – two bottles; one cup – three cups; one bowl – four bowls; one plate – five plates.\nBottle, cup, bowl và plate là những đồ vật riêng nên có thể đếm.\n\nMẪU NÓI ĐƠN GIẢN:\nI have one apple.\nI have two bananas.\nI have three eggs.\nI have four cups.\n\nHỌC QUA ĐỒ VẬT THẬT:\nDùng thực phẩm, đồ chơi hoặc tranh. Đặt một vật rồi nói dạng số ít. Thêm vật và chuyển sang dạng số nhiều. Đếm chậm từng đơn vị để nhìn thấy sự thay đổi của danh từ.\n\nGIỚI HẠN BÀI HỌC:\nBài này chỉ tập trung vào danh từ đếm được. Một số loại đồ ăn và thức uống không được đếm trực tiếp theo cách trên; nhóm đó sẽ được giải thích đầy đủ ở Bài 2.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 03:30:00');
INSERT INTO `lessons` VALUES (52, 6, 2, 'Bài 2: Danh từ không đếm được', 'Nhận biết thức ăn và đồ uống không đếm trực tiếp bằng số.', 'Phân biệt danh từ đếm được và không đếm được.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: uncountable noun không dùng trực tiếp với a/an hoặc số đếm.\n\nGiải thích: Water, milk, rice, bread và sugar thường được xem là một khối hoặc chất, nên cần đơn vị chứa nếu muốn đếm.\n\nVí dụ: some water, a glass of milk, two bowls of rice. Không nói two waters trong nghĩa thông thường.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (53, 6, 3, 'Bài 3: Some và any', 'Nói một lượng không xác định trong câu khẳng định, phủ định và câu hỏi.', 'Chọn đúng some hoặc any trong tình huống cơ bản.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: some thường dùng trong câu khẳng định; any thường dùng trong câu phủ định và câu hỏi.\n\nGiải thích: Some và any có thể đứng trước danh từ số nhiều hoặc danh từ không đếm được.\n\nVí dụ: I have some apples. There is some milk. I don’t have any rice. Do you have any eggs?', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (54, 6, 4, 'Bài 4: Much, many và a lot of', 'Diễn tả số lượng nhiều với các loại danh từ khác nhau.', 'Dùng many với danh từ đếm được và much với danh từ không đếm được.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: many + plural countable noun; much + uncountable noun; a lot of + cả hai loại.\n\nGiải thích: Much thường gặp trong câu hỏi và phủ định; a lot of tự nhiên trong câu khẳng định.\n\nVí dụ: many apples, much water, a lot of books, a lot of rice.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (55, 6, 5, 'Bài 5: How much và How many', 'Hỏi số lượng hoặc giá tiền.', 'Phân biệt câu hỏi How much và How many.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: How many + plural countable noun...? How much + uncountable noun...?\n\nGiải thích: How many hỏi số đơn vị; How much hỏi lượng không đếm được và cũng có thể hỏi giá.\n\nVí dụ: How many apples do you need? How much water do you drink? How much is this bag?', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (56, 6, 6, 'Bài 6: Đơn vị chứa và đơn vị đo', 'Đếm danh từ không đếm được bằng chai, cốc, bát hoặc miếng.', 'Tạo đúng cụm từ chỉ số lượng.', 45, 60.00, NULL, NULL, NULL, NULL, 'VOCABULARY', 'BEGINNER', 'Cấu trúc: number + container/unit + of + uncountable noun.\n\nGiải thích: Dùng bottle, glass, cup, bowl, kilo, piece hoặc loaf để tạo đơn vị có thể đếm.\n\nVí dụ: two bottles of water, a cup of tea, three bowls of rice, a loaf of bread.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (57, 6, 7, 'Bài 7: Would like', 'Nói mong muốn và gọi món một cách lịch sự.', 'Dùng would like với danh từ hoặc to + động từ.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: subject + would like + noun; subject + would like to + base verb.\n\nGiải thích: Would like lịch sự hơn want trong nhà hàng và cửa hàng. Dạng viết tắt là ’d like.\n\nVí dụ: I’d like some tea. She would like a sandwich. We’d like to order now.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (58, 6, 8, 'Bài 8: Hội thoại gọi món', 'Thực hành gọi món, hỏi đồ uống và xác nhận yêu cầu.', 'Thực hiện hội thoại nhà hàng từ 8–10 lượt nói.', 45, 60.00, NULL, NULL, NULL, NULL, 'SPEAKING', 'BEGINNER', 'Cấu trúc: What would you like? I’d like... Anything else? That’s all, thank you.\n\nGiải thích: Bắt đầu bằng lời chào, gọi món và đồ uống, xác nhận món bổ sung rồi kết thúc lịch sự.\n\nVí dụ: I’d like a bowl of noodles and a glass of water, please. Anything else? No, thank you.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (59, 6, 9, 'Bài 9: Hỏi giá và mua hàng', 'Hỏi giá, số lượng và hoàn thành giao dịch đơn giản.', 'Sử dụng How much và các mẫu câu mua hàng.', 45, 60.00, NULL, NULL, NULL, NULL, 'SPEAKING', 'BEGINNER', 'Cấu trúc: How much is this? How much are these? I’ll take it/them.\n\nGiải thích: Dùng is this cho một món và are these cho nhiều món. Có thể hỏi thêm kích cỡ, màu hoặc số lượng.\n\nVí dụ: How much is this shirt? It’s ten dollars. I’ll take it.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (60, 6, 10, 'Bài 10: Ôn tập đồ ăn và mua sắm', 'Ôn danh từ, số lượng, would like, gọi món và hỏi giá.', 'Thực hiện hội thoại mua hàng hoặc gọi món dài 10–14 lượt.', 45, 60.00, NULL, NULL, NULL, NULL, 'PRACTICE', 'BEGINNER', 'Cấu trúc: some/any; much/many; How much/How many; would like.\n\nGiải thích: Trước khi nói, xác định danh từ đếm được hay không đếm được và mục đích là hỏi lượng, hỏi giá hay gọi món.\n\nVí dụ: How many eggs do you need? I need six. I’d also like some milk. How much is it?', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (61, 7, 1, 'Bài 1: Cách thêm ing vào động từ', 'Ôn khái niệm động từ và học bốn quy tắc cơ bản để tạo dạng verb-ing qua các ví dụ trực quan.', 'Nhận biết động từ gốc; áp dụng đúng quy tắc thêm ing, bỏ e, gấp đôi phụ âm cuối và đổi ie thành y; viết và phát âm đúng các dạng -ing thông dụng.', 60, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'ENGLISH TITLE: Adding -ing to Verbs\nTRÌNH ĐỘ: Beginner – A1\n\nMỤC TIÊU BÀI HỌC:\n- Ôn động từ là từ chỉ hành động từ Unit 4.\n- Nhận biết động từ gốc và dạng verb-ing.\n- Áp dụng bốn quy tắc tạo dạng -ing.\n- Phát âm đúng đuôi /ɪŋ/.\n\nÔN KHÁI NIỆM ĐỘNG TỪ:\nĐộng từ cho biết hành động: play – chơi; read – đọc; cook – nấu ăn; sleep – ngủ; run – chạy; swim – bơi. Khi thêm ing, động từ có một dạng mới: playing, reading, cooking, sleeping, running, swimming.\n\nQUY TẮC 1 – THÊM ING:\nVới phần lớn động từ, giữ nguyên động từ gốc và thêm ing.\nplay → playing; read → reading; cook → cooking; sleep → sleeping; sing → singing.\n\nQUY TẮC 2 – BỎ E CÂM RỒI THÊM ING:\nmake → making; write → writing; dance → dancing; use → using; drive → driving.\nNếu động từ kết thúc bằng ee như see, giữ nguyên và thêm ing: seeing.\n\nQUY TẮC 3 – GẤP ĐÔI PHỤ ÂM CUỐI:\nVới động từ ngắn một âm tiết có dạng phụ âm – nguyên âm – phụ âm, gấp đôi phụ âm cuối rồi thêm ing.\nrun → running; swim → swimming; sit → sitting.\nKhông gấp đôi w, x hoặc y. Ví dụ: play → playing.\n\nQUY TẮC 4 – IE ĐỔI THÀNH Y:\nlie → lying; tie → tying; die → dying.\n\nBẢNG SO SÁNH:\nĐộng từ | Dấu hiệu | Thao tác | Dạng -ing\nplay | thông thường | thêm ing | playing\nmake | kết thúc e câm | bỏ e, thêm ing | making\nrun | động từ ngắn CVC | gấp đôi n, thêm ing | running\n\nLUYỆN NHANH:\nread → reading; write → writing; swim → swimming; dance → dancing; lie → lying.\nHãy nói động từ gốc, thao tác cần làm và dạng -ing.\n\nGIỚI HẠN BÀI HỌC:\nBài này chỉ dạy cách viết và phát âm dạng -ing. Chưa dạy đầy đủ cấu trúc hiện tại tiếp diễn. Bài 2 sẽ kết hợp am, is, are với verb-ing.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 04:00:00');
INSERT INTO `lessons` VALUES (62, 7, 2, 'Bài 2: Hiện tại tiếp diễn khẳng định', 'Nói một hành động đang xảy ra ngay lúc nói.', 'Tạo câu khẳng định với am/is/are và động từ-ing.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: subject + am/is/are + verb-ing.\n\nGiải thích: I dùng am; he, she, it dùng is; you, we, they dùng are. Không bỏ to be trước động từ-ing.\n\nVí dụ: I am studying. She is cooking. They are playing football.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (63, 7, 3, 'Bài 3: Hiện tại tiếp diễn phủ định', 'Nói một hành động không diễn ra ở thời điểm hiện tại.', 'Đặt not đúng vị trí trong hiện tại tiếp diễn.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: subject + am/is/are + not + verb-ing.\n\nGiải thích: Not đứng sau am/is/are. Có thể dùng isn’t và aren’t; với I dùng I’m not.\n\nVí dụ: I’m not sleeping. He isn’t working. We aren’t watching TV.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (64, 7, 4, 'Bài 4: Câu hỏi hiện tại tiếp diễn', 'Hỏi một người đang làm gì hoặc một hành động có đang diễn ra không.', 'Tạo câu hỏi và trả lời ngắn với hiện tại tiếp diễn.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: Am/Is/Are + subject + verb-ing? What + am/is/are + subject + doing?\n\nGiải thích: Đưa am/is/are lên trước chủ ngữ. Câu trả lời ngắn không lặp động từ-ing.\n\nVí dụ: Are you studying? Yes, I am. What is she doing? She is cooking.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (65, 7, 5, 'Bài 5: Hiện tại đơn và hiện tại tiếp diễn', 'Phân biệt thói quen với hành động đang xảy ra.', 'Chọn đúng thì dựa trên ý nghĩa và dấu hiệu thời gian.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: present simple cho thói quen; am/is/are + verb-ing cho hành động hiện tại.\n\nGiải thích: Every day, usually và often thường đi với hiện tại đơn; now, right now và at the moment thường đi với hiện tại tiếp diễn.\n\nVí dụ: I work every day, but I am resting now. She usually cooks, but she is eating out today.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (66, 7, 6, 'Bài 6: Can và can’t nói về khả năng', 'Nói một người có hoặc không có khả năng làm việc gì.', 'Dùng can/can’t với động từ nguyên mẫu.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: subject + can/can’t + base verb.\n\nGiải thích: Can không thay đổi theo chủ ngữ và động từ sau can luôn ở dạng gốc.\n\nVí dụ: I can swim. She can speak English. He can’t drive. They can play chess.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (67, 7, 7, 'Bài 7: Can để yêu cầu và xin phép', 'Dùng can trong các tình huống giao tiếp lịch sự cơ bản.', 'Tạo câu yêu cầu, xin phép và phản hồi phù hợp.', 45, 60.00, NULL, NULL, NULL, NULL, 'SPEAKING', 'BEGINNER', 'Cấu trúc: Can you + base verb? Can I + base verb?\n\nGiải thích: Can you dùng để nhờ người khác; Can I dùng để xin phép. Trả lời bằng Sure, Of course hoặc Sorry.\n\nVí dụ: Can you help me? Sure. Can I open the window? Of course.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (68, 7, 8, 'Bài 8: Sở thích và hoạt động giải trí', 'Nói về những hoạt động thích hoặc không thích.', 'Dùng like/love/hate với danh từ hoặc động từ-ing.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: subject + like/love/hate + noun hoặc verb-ing.\n\nGiải thích: Khi nói tên một hoạt động sau like, thường dùng dạng -ing. Với he/she/it, like đổi thành likes.\n\nVí dụ: I like reading. She loves dancing. He doesn’t like running.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (69, 7, 9, 'Bài 9: Thể thao và khả năng', 'Kết hợp từ vựng thể thao, sở thích và can/can’t.', 'Hỏi và trả lời về môn thể thao yêu thích và khả năng.', 45, 60.00, NULL, NULL, NULL, NULL, 'SPEAKING', 'BEGINNER', 'Cấu trúc: What sport do you like? Can you play...? What are you doing?\n\nGiải thích: Dùng hiện tại đơn cho sở thích, can cho khả năng và hiện tại tiếp diễn cho hoạt động đang diễn ra.\n\nVí dụ: I like badminton. I can play it well. I am playing with my friend now.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (70, 7, 10, 'Bài 10: Ôn tập hoạt động và khả năng', 'Ôn hiện tại tiếp diễn, can/can’t, sở thích và giải trí.', 'Trình bày 10–15 câu về hoạt động hiện tại, khả năng và sở thích.', 45, 60.00, NULL, NULL, NULL, NULL, 'PRACTICE', 'BEGINNER', 'Cấu trúc: am/is/are + verb-ing; can/can’t + base verb; like + verb-ing.\n\nGiải thích: Xác định rõ bạn đang nói về hiện tại, khả năng hay sở thích để chọn đúng cấu trúc.\n\nVí dụ: I am studying now. I can speak Vietnamese and English. I like listening to music after school.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (71, 8, 1, 'Bài 1: Was và were', 'Liên hệ am/is/are ở hiện tại với was/were ở quá khứ bằng dòng thời gian, bảng so sánh và tình huống quen thuộc.', 'Phân biệt hiện tại và quá khứ; chuyển đúng am/is thành was và are thành were; tạo được câu khẳng định, phủ định và câu hỏi cơ bản với was/were.', 60, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'ENGLISH TITLE: Was and Were\nTRÌNH ĐỘ: Beginner – A1\n\nMỤC TIÊU BÀI HỌC:\n- Ôn am, is và are đã học ở Unit 1.\n- Hiểu sự khác nhau giữa hiện tại và quá khứ.\n- Dùng was với I, he, she và it.\n- Dùng were với you, we và they.\n- Tạo câu phủ định và câu hỏi cơ bản chỉ với was/were.\n\nDÒNG THỜI GIAN:\nYESTERDAY / LAST NIGHT / LAST WEEK ← PAST | PRESENT → NOW / TODAY\nHiện tại dùng am, is, are. Quá khứ của to be dùng was và were.\n\nBẢNG SO SÁNH:\nChủ ngữ | Hiện tại | Quá khứ\nI | am | was\nhe / she / it | is | was\nyou / we / they | are | were\n\nQUY TẮC NGẮN BẮT BUỘC:\nam/is → was\nare → were\n\nSO SÁNH HIỆN TẠI VÀ QUÁ KHỨ:\nI am happy today. → I was tired yesterday.\nShe is at school now. → She was at home last night.\nWe are busy today. → We were free last week.\nThey are at school today. → They were at home yesterday.\n\nCÂU KHẲNG ĐỊNH:\nI was happy. He was tired. She was at home. We were busy. They were at school.\n\nCÂU PHỦ ĐỊNH CƠ BẢN:\nwas not → wasn’t; were not → weren’t.\nI wasn’t tired. They weren’t at school.\n\nCÂU HỎI CƠ BẢN:\nWas + I/he/she/it + ...?\nWere + you/we/they + ...?\nWas she at home? Yes, she was.\nWere they busy? No, they weren’t.\nKhông dùng did trong câu hỏi có was/were.\n\nGIỚI HẠN BÀI HỌC:\nBài này chỉ sử dụng quá khứ của động từ to be. Chưa đưa vào nhiều động từ quá khứ khác như visited, went, had hoặc ate; các nội dung đó thuộc Bài 2 và Bài 3.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 04:30:00');
INSERT INTO `lessons` VALUES (72, 8, 2, 'Bài 2: Quá khứ đơn với động từ có quy tắc', 'Dùng động từ thêm ed để kể việc đã xảy ra và kết thúc.', 'Tạo đúng dạng quá khứ của các động từ có quy tắc.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: subject + regular verb-ed + past time.\n\nGiải thích: Phần lớn động từ thêm ed; động từ kết thúc bằng e chỉ thêm d; một số động từ ngắn gấp đôi phụ âm cuối.\n\nVí dụ: I worked yesterday. She lived in Hanoi. They stopped at the shop.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (73, 8, 3, 'Bài 3: Động từ bất quy tắc thông dụng', 'Làm quen với những động từ quá khứ không thêm ed.', 'Ghi nhớ và sử dụng các cặp động từ bất quy tắc cơ bản.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: go → went; have → had; do → did; see → saw; eat → ate; come → came.\n\nGiải thích: Động từ bất quy tắc đổi hình thức riêng, vì vậy nên học theo cặp hiện tại – quá khứ và đặt trong câu.\n\nVí dụ: I went to school. She had breakfast. We saw a movie last night.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (74, 8, 4, 'Bài 4: Câu phủ định quá khứ đơn', 'Nói một hành động đã không xảy ra trong quá khứ.', 'Dùng didn’t và đưa động từ về dạng nguyên mẫu.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: subject + did not/didn’t + base verb.\n\nGiải thích: Did đã mang ý quá khứ, vì vậy động từ chính sau didn’t phải trở về dạng gốc.\n\nVí dụ: I didn’t work yesterday. She didn’t go to school. We didn’t see him.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (75, 8, 5, 'Bài 5: Câu hỏi với Did', 'Hỏi về một hành động đã xảy ra trong quá khứ.', 'Tạo câu hỏi và trả lời ngắn với Did.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: Did + subject + base verb? Yes, subject + did. No, subject + didn’t.\n\nGiải thích: Sau chủ ngữ, động từ vẫn ở dạng gốc vì Did đã biểu thị quá khứ.\n\nVí dụ: Did you work yesterday? Yes, I did. Did she go out? No, she didn’t.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (76, 8, 6, 'Bài 6: Từ và cụm từ chỉ thời gian quá khứ', 'Sử dụng mốc thời gian để câu quá khứ rõ nghĩa.', 'Đặt yesterday, last và ago đúng trong câu.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: yesterday; last night/week/month/year; time + ago.\n\nGiải thích: Last đứng trước đơn vị thời gian; ago đứng sau khoảng thời gian. Các cụm này thường ở cuối câu.\n\nVí dụ: I called her yesterday. We travelled last month. He left two hours ago.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (77, 8, 7, 'Bài 7: Be going to nói về kế hoạch', 'Nói dự định và kế hoạch trong tương lai gần.', 'Chọn đúng am/is/are trước going to.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: subject + am/is/are + going to + base verb.\n\nGiải thích: Be thay đổi theo chủ ngữ; động từ sau going to luôn ở dạng gốc. Phủ định đặt not sau be.\n\nVí dụ: I am going to study tonight. She is going to visit her family. They aren’t going to travel.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (78, 8, 8, 'Bài 8: Nối ý bằng and, but, because và so', 'Liên kết các câu ngắn thành đoạn nói tự nhiên.', 'Chọn liên từ phù hợp với quan hệ giữa hai ý.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: idea + and/but/because/so + idea.\n\nGiải thích: And thêm ý; but thể hiện tương phản; because đưa nguyên nhân; so đưa kết quả.\n\nVí dụ: I was tired, so I went home. I stayed home because it rained. She is young but very hardworking.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (79, 8, 9, 'Bài 9: Ôn các từ để hỏi', 'Ôn who, what, where, when, why, which và how.', 'Chọn đúng từ hỏi để lấy loại thông tin cần thiết.', 45, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'Cấu trúc: question word + auxiliary/to be + subject + ...?\n\nGiải thích: Who hỏi người; what hỏi sự vật; where hỏi nơi; when hỏi thời gian; why hỏi lý do; how hỏi cách thức.\n\nVí dụ: Where did you go? When are you going to travel? Why were you late? Who is she?', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (80, 8, 10, 'Bài 10: Giao tiếp tổng hợp cuối khóa', 'Kết hợp kiến thức toàn khóa trong một bài nói và bài viết ngắn.', 'Trình bày về bản thân, thói quen, việc đã làm và kế hoạch sắp tới.', 45, 60.00, NULL, NULL, NULL, NULL, 'PRACTICE', 'BEGINNER', 'Cấu trúc: present information + daily routine + past event + future plan.\n\nGiải thích: Chia bài thành bốn phần: giới thiệu bản thân, thói quen hiện tại, một việc trong quá khứ và kế hoạch tương lai. Dùng liên từ để nối ý.\n\nVí dụ: I am a student and I study every day. Yesterday, I visited my friend. Next weekend, I am going to visit my grandparents.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-01 23:14:02', '2026-07-20 02:51:29');
INSERT INTO `lessons` VALUES (81, 9, 1, 'Bài 1: Bảng chữ cái tiếng Anh và cách đánh vần tên', 'Làm quen với 26 chữ cái, chữ viết hoa, chữ viết thường và cách đánh vần tên.', 'Nhận biết và đọc 26 chữ cái; phân biệt chữ hoa và chữ thường; đánh vần được tên đơn giản; biết yêu cầu người khác nhắc lại.', 55, 60.00, NULL, NULL, NULL, NULL, 'READING', 'BEGINNER', 'ENGLISH TITLE: The English Alphabet and Spelling Names\nMỤC TIÊU: Đọc tên 26 chữ cái và đánh vần tên bằng từng chữ cái riêng biệt.\nBẢNG CHỮ CÁI: A /eɪ/, B /biː/, C /siː/, D /diː/, E /iː/, F /ef/, G /dʒiː/, H /eɪtʃ/, I /aɪ/, J /dʒeɪ/, K /keɪ/, L /el/, M /em/, N /en/, O /oʊ/, P /piː/, Q /kjuː/, R /ɑːr/, S /es/, T /tiː/, U /juː/, V /viː/, W /ˈdʌbəl.juː/, X /eks/, Y /waɪ/, Z /ziː/.\nCÁCH ĐÁNH VẦN: đọc từng chữ cái theo đúng thứ tự. Nam: N-A-M. Mai: M-A-I. Anna: A-N-N-A.\nLƯU Ý: tên người bắt đầu bằng chữ viết hoa. Không đọc tên chữ cái theo tiếng Việt.\nCÂU CỐ ĐỊNH: Spell your name, please. How do you spell your name? Again, please.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lessons` VALUES (82, 9, 2, 'Bài 2: Nguyên âm, phụ âm và cách đọc từ cơ bản', 'Nhận biết nguyên âm, phụ âm và luyện đọc một số từ rất ngắn.', 'Nhận biết A, E, I, O, U là nguyên âm; phân loại chữ cái còn lại là phụ âm; đọc được một số từ cơ bản.', 55, 60.00, NULL, NULL, NULL, NULL, 'READING', 'BEGINNER', 'ENGLISH TITLE: Vowels, Consonants and Basic Words\nNguyên âm: A, E, I, O, U. Các chữ cái còn lại là phụ âm.\nTên chữ cái và âm trong từ có thể khác nhau. Ví dụ: A đọc /eɪ/ khi là tên chữ, nhưng a trong cat thường là /æ/.\nTừ mẫu: cat /kæt/, pen /pen/, sit /sɪt/, dog /dɒɡ/, sun /sʌn/.\nLưu ý: không ghép âm theo cách đọc chữ cái tiếng Việt. Hãy nghe cả từ rồi đọc chậm từng âm.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lessons` VALUES (83, 9, 3, 'Bài 3: Các câu chào hỏi và tạm biệt', 'Học những câu chào hỏi, hỏi thăm và tạm biệt thông dụng.', 'Sử dụng được Hello, Hi, Good morning, How are you?, Goodbye và See you.', 55, 60.00, NULL, NULL, NULL, NULL, 'READING', 'BEGINNER', 'ENGLISH TITLE: Greetings and Goodbyes\nHello và Hi dùng để chào. Good morning dùng vào buổi sáng. Good afternoon dùng vào buổi chiều. Good evening dùng vào buổi tối khi gặp nhau.\nHow are you? là câu hỏi thăm. Có thể trả lời: I am fine, thank you. Ở bài này hãy ghi nhớ như một câu cố định.\nGoodbye, Bye và See you dùng khi tạm biệt.\nHội thoại: Hello, Mai. Hi, Nam. How are you? I am fine, thank you. Goodbye. See you.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lessons` VALUES (84, 9, 4, 'Bài 4: Đại từ nhân xưng I, you, he, she, it, we, they', 'Nhận biết và chọn đại từ nhân xưng phù hợp với người hoặc vật.', 'Sử dụng đúng I, you, he, she, it, we và they làm chủ ngữ.', 60, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'ENGLISH TITLE: Subject Pronouns\nI = tôi; you = bạn/các bạn; he = anh ấy; she = cô ấy; it = nó; we = chúng tôi/chúng ta; they = họ/chúng.\nDùng he cho một người nam, she cho một người nữ, it cho một vật hoặc con vật khi không nhấn mạnh giới tính.\nDùng we cho người nói cùng người khác; they cho nhiều người hoặc nhiều vật.\nĐại từ đứng đầu câu phải viết hoa. Riêng I luôn luôn viết hoa.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lessons` VALUES (85, 9, 5, 'Bài 5: Động từ to be am, is, are', 'Học cách kết hợp đại từ nhân xưng với am, is và are.', 'Chọn đúng am, is hoặc are theo chủ ngữ; hiểu dạng viết tắt cơ bản.', 60, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'ENGLISH TITLE: The Verb To Be: Am, Is and Are\nI đi với am. He, she, it đi với is. You, we, they đi với are.\nCông thức: Subject + am/is/are + thông tin.\nVí dụ: I am Nam. She is Mai. It is a book. We are students.\nDạng viết tắt: I\'m, you\'re, he\'s, she\'s, it\'s, we\'re, they\'re.\nLỗi thường gặp: I is, she are, they is. Cách sửa: I am, she is, they are.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lessons` VALUES (86, 9, 6, 'Bài 6: Câu khẳng định với to be', 'Tạo câu khẳng định đơn giản với am, is và are.', 'Viết và nói được câu khẳng định về tên, nghề nghiệp, trạng thái và đồ vật.', 60, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'ENGLISH TITLE: Affirmative Sentences with To Be\nCông thức: Subject + am/is/are + complement.\nTên: I am Nam. Nghề nghiệp: She is a teacher. Tính chất: He is happy. Số nhiều: We are students.\nDanh từ nghề nghiệp số ít thường cần a/an: a teacher, a doctor, an engineer.\nLỗi: She teacher. Sửa: She is a teacher. Lỗi: I am student. Sửa: I am a student.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lessons` VALUES (87, 9, 7, 'Bài 7: Câu phủ định với to be', 'Thêm not sau am, is hoặc are để tạo câu phủ định.', 'Viết và nói được câu phủ định; sử dụng đúng isn\'t và aren\'t.', 60, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'ENGLISH TITLE: Negative Sentences with To Be\nCông thức: Subject + am/is/are + not + complement.\nVí dụ: I am not a teacher. She is not tired. They are not doctors.\nDạng viết tắt: is not → isn\'t; are not → aren\'t. Với am not, thường dùng I\'m not.\nLỗi: She not a doctor. Sửa: She is not a doctor. Lỗi: I amn\'t. Sửa: I\'m not.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lessons` VALUES (88, 9, 8, 'Bài 8: Câu hỏi và câu trả lời ngắn với to be', 'Đưa am, is hoặc are lên trước chủ ngữ để tạo câu hỏi Yes/No.', 'Đặt và trả lời được câu hỏi ngắn với am, is và are.', 65, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'ENGLISH TITLE: Questions and Short Answers with To Be\nCông thức hỏi: Am/Is/Are + subject + complement?\nTrả lời: Yes, subject + am/is/are. Hoặc No, subject + am/is/are + not.\nVí dụ: Are you a student? Yes, I am. Is she a doctor? No, she isn\'t.\nKhông trả lời Yes, I\'m. Hãy dùng Yes, I am. Không trả lời Yes, she\'s. Hãy dùng Yes, she is.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lessons` VALUES (89, 9, 9, 'Bài 9: Giới thiệu tên, tuổi, quê quán và nghề nghiệp', 'Kết hợp kiến thức đã học để giới thiệu bản thân bằng 5–7 câu.', 'Giới thiệu được tên, tuổi, quê quán, quốc gia và nghề nghiệp bằng câu đơn giản.', 65, 60.00, NULL, NULL, NULL, NULL, 'READING', 'BEGINNER', 'ENGLISH TITLE: Introducing Yourself\nTên: My name is Nam. / I am Nam.\nTuổi: I am twenty years old.\nQuê quán: I am from Hanoi. / I am from Vietnam.\nNghề nghiệp: I am a student. / I am an engineer.\nKết thúc: Nice to meet you.\nBài mẫu: Hello. My name is Nam. I am twenty years old. I am from Hanoi, Vietnam. I am a student. I am happy to learn English. Nice to meet you.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-20 00:05:12', '2026-07-20 00:05:12');
INSERT INTO `lessons` VALUES (90, 9, 10, 'Bài 10: Ôn tập và kiểm tra Unit 1', 'Ôn tập bảng chữ cái, chào hỏi, đại từ, to be và giới thiệu bản thân.', 'Củng cố toàn bộ Unit 1 và hoàn thành bài kiểm tra tổng hợp.', 75, 60.00, NULL, NULL, NULL, NULL, 'GRAMMAR', 'BEGINNER', 'ENGLISH TITLE: Unit 1 Review and Test\nÔN 1: Bảng chữ cái, nguyên âm và cách đánh vần tên.\nÔN 2: Hello, Good morning, How are you?, Goodbye và See you.\nÔN 3: I, you, he, she, it, we, they.\nÔN 4: I am; he/she/it is; you/we/they are.\nÔN 5: Khẳng định, phủ định và câu hỏi với to be.\nNHIỆM VỤ CUỐI: giới thiệu bản thân bằng 5–7 câu và trả lời hai câu hỏi.', NULL, 1, 'PUBLISHED', NULL, NULL, NULL, NULL, '2026-07-20 00:05:12', '2026-07-20 00:05:12');

-- ----------------------------
-- Table structure for notifications
-- ----------------------------
DROP TABLE IF EXISTS `notifications`;
CREATE TABLE `notifications`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `message` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `is_read` tinyint(1) NULL DEFAULT 0,
  `created_at` datetime NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_notification_user`(`user_id` ASC) USING BTREE,
  INDEX `idx_notifications_user_read_created`(`user_id` ASC, `is_read` ASC, `created_at` ASC) USING BTREE,
  CONSTRAINT `fk_notification_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of notifications
-- ----------------------------

-- ----------------------------
-- Table structure for password_reset_tokens
-- ----------------------------
DROP TABLE IF EXISTS `password_reset_tokens`;
CREATE TABLE `password_reset_tokens`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `token` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `expired_at` datetime NOT NULL,
  `used` tinyint(1) NULL DEFAULT 0,
  `attempt_count` int NOT NULL DEFAULT 0,
  `created_at` datetime NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `token`(`token` ASC) USING BTREE,
  INDEX `fk_reset_user`(`user_id` ASC) USING BTREE,
  CONSTRAINT `fk_reset_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of password_reset_tokens
-- ----------------------------

-- ----------------------------
-- Table structure for roles
-- ----------------------------
DROP TABLE IF EXISTS `roles`;
CREATE TABLE `roles`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `created_at` datetime NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `name`(`name` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of roles
-- ----------------------------
INSERT INTO `roles` VALUES (1, 'ADMIN', 'Quản trị hệ thống, người dùng, nội dung học và AI', '2026-05-12 22:04:36');
INSERT INTO `roles` VALUES (2, 'USER', 'Người dùng học tiếng Anh, quản lý tài liệu cá nhân', '2026-05-12 22:04:36');

-- ----------------------------
-- Table structure for system_documents
-- ----------------------------
DROP TABLE IF EXISTS `system_documents`;
CREATE TABLE `system_documents`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `admin_id` bigint NULL DEFAULT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `original_file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `file_url` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `file_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `file_size` bigint NULL DEFAULT NULL,
  `extracted_text` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'PROCESSED',
  `learning_level` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `uploaded_at` datetime NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_system_documents_admin`(`admin_id` ASC) USING BTREE,
  CONSTRAINT `fk_system_documents_admin` FOREIGN KEY (`admin_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of system_documents
-- ----------------------------

-- ----------------------------
-- Table structure for test_questions
-- ----------------------------
DROP TABLE IF EXISTS `test_questions`;
CREATE TABLE `test_questions`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `test_id` bigint NOT NULL,
  `question_text` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `option_a` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `option_b` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `option_c` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `option_d` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `correct_option` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `explanation` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_test_questions_test`(`test_id` ASC) USING BTREE,
  INDEX `idx_test_questions_test_id_id`(`test_id` ASC, `id` ASC) USING BTREE,
  CONSTRAINT `fk_test_questions_test` FOREIGN KEY (`test_id`) REFERENCES `tests` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 21 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of test_questions
-- ----------------------------
INSERT INTO `test_questions` VALUES (1, 1, 'Hello! ___ name is Anna.', 'I', 'My', 'Me', 'Mine', 'B', 'Dùng tính từ sở hữu My trước danh từ name.');
INSERT INTO `test_questions` VALUES (2, 1, 'She ___ a student.', 'am', 'is', 'are', 'be', 'B', 'Chủ ngữ she đi với is.');
INSERT INTO `test_questions` VALUES (3, 1, 'I have ___ apple.', 'a', 'an', 'the', 'many', 'B', 'Apple bắt đầu bằng nguyên âm nên dùng an.');
INSERT INTO `test_questions` VALUES (4, 1, 'They ___ football every Sunday.', 'plays', 'play', 'playing', 'played', 'B', 'They dùng động từ nguyên mẫu ở hiện tại đơn.');
INSERT INTO `test_questions` VALUES (5, 1, 'What time ___ you get up?', 'do', 'does', 'are', 'is', 'A', 'Câu hỏi hiện tại đơn với you dùng do.');
INSERT INTO `test_questions` VALUES (6, 1, 'There ___ two books on the table.', 'is', 'are', 'am', 'be', 'B', 'Danh từ số nhiều two books dùng are.');
INSERT INTO `test_questions` VALUES (7, 1, 'I ___ to school yesterday.', 'go', 'goes', 'went', 'gone', 'C', 'Yesterday yêu cầu quá khứ đơn: went.');
INSERT INTO `test_questions` VALUES (8, 1, 'This bag is ___ than that one.', 'big', 'bigger', 'biggest', 'the bigger', 'B', 'So sánh hơn của big là bigger.');
INSERT INTO `test_questions` VALUES (9, 1, 'She is interested ___ music.', 'on', 'at', 'in', 'for', 'C', 'Cụm đúng là interested in.');
INSERT INTO `test_questions` VALUES (10, 1, 'We ___ English now.', 'learn', 'learns', 'are learning', 'learned', 'C', 'Now gợi ý hiện tại tiếp diễn.');
INSERT INTO `test_questions` VALUES (11, 1, 'He doesn\'t ___ coffee.', 'like', 'likes', 'liked', 'liking', 'A', 'Sau doesn\'t dùng động từ nguyên mẫu.');
INSERT INTO `test_questions` VALUES (12, 1, 'How ___ water do you drink every day?', 'many', 'much', 'old', 'long', 'B', 'Water là danh từ không đếm được nên dùng much.');
INSERT INTO `test_questions` VALUES (13, 1, 'I have lived here ___ 2020.', 'for', 'since', 'at', 'on', 'B', 'Mốc thời gian 2020 dùng since.');
INSERT INTO `test_questions` VALUES (14, 1, 'If it rains, we ___ at home.', 'stay', 'will stay', 'stayed', 'staying', 'B', 'Điều kiện loại 1: If + hiện tại, will + động từ.');
INSERT INTO `test_questions` VALUES (15, 1, 'The movie was very ___. I almost fell asleep.', 'bored', 'boring', 'interest', 'excite', 'B', 'Sự vật gây cảm giác dùng tính từ -ing: boring.');
INSERT INTO `test_questions` VALUES (16, 1, 'She speaks English very ___.', 'good', 'well', 'better', 'best', 'B', 'Bổ nghĩa cho động từ speaks cần trạng từ well.');
INSERT INTO `test_questions` VALUES (17, 1, 'I need to ___ my homework before dinner.', 'make', 'do', 'take', 'have', 'B', 'Cụm đúng là do homework.');
INSERT INTO `test_questions` VALUES (18, 1, 'The email ___ by my teacher yesterday.', 'sent', 'was sent', 'is send', 'send', 'B', 'Câu bị động quá khứ: was sent.');
INSERT INTO `test_questions` VALUES (19, 1, 'Could you tell me where the station ___?', 'is', 'are', 'does', 'be', 'A', 'Câu hỏi gián tiếp giữ trật tự chủ ngữ + động từ: station is.');
INSERT INTO `test_questions` VALUES (20, 1, 'I would travel more if I ___ more money.', 'have', 'had', 'will have', 'am having', 'B', 'Điều kiện loại 2 dùng if + quá khứ đơn: had.');

-- ----------------------------
-- Table structure for test_results
-- ----------------------------
DROP TABLE IF EXISTS `test_results`;
CREATE TABLE `test_results`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `test_id` bigint NOT NULL,
  `score` decimal(5, 2) NOT NULL DEFAULT 0.00,
  `completed_at` datetime NULL DEFAULT current_timestamp(),
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT 'pass hoặc fail',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_test_results_user`(`user_id` ASC) USING BTREE,
  INDEX `fk_test_results_test`(`test_id` ASC) USING BTREE,
  INDEX `idx_test_results_user_completed`(`user_id` ASC, `completed_at` ASC) USING BTREE,
  CONSTRAINT `fk_test_results_test` FOREIGN KEY (`test_id`) REFERENCES `tests` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `fk_test_results_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of test_results
-- ----------------------------

-- ----------------------------
-- Table structure for tests
-- ----------------------------
DROP TABLE IF EXISTS `tests`;
CREATE TABLE `tests`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `duration` int NOT NULL COMMENT 'Thời lượng làm bài, tính bằng phút',
  `test_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT 'placement hoặc progress',
  `pass_score` decimal(5, 2) NULL DEFAULT 0.00,
  `is_active` tinyint(1) NULL DEFAULT 1,
  `created_at` datetime NULL DEFAULT current_timestamp(),
  `updated_at` datetime NULL DEFAULT current_timestamp() ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_tests_type`(`test_type` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of tests
-- ----------------------------
INSERT INTO `tests` VALUES (1, 'EnglishAI Placement Test', 20, 'PLACEMENT', 12.00, 1, '2026-08-27 00:00:00', '2026-08-27 00:00:00');

-- ----------------------------
-- Table structure for units
-- ----------------------------
DROP TABLE IF EXISTS `units`;
CREATE TABLE `units`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `course_id` bigint NULL DEFAULT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `level` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'BEGINNER',
  `level_group_id` bigint NULL DEFAULT NULL,
  `sort_order` int NULL DEFAULT 0,
  `is_active` tinyint(1) NULL DEFAULT 1,
  `created_at` datetime NULL DEFAULT current_timestamp(),
  `updated_at` datetime NULL DEFAULT current_timestamp() ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_units_level`(`level` ASC) USING BTREE,
  INDEX `idx_units_sort_order`(`sort_order` ASC) USING BTREE,
  INDEX `fk_units_level_group`(`level_group_id` ASC) USING BTREE,
  INDEX `idx_units_course_sort`(`course_id` ASC, `sort_order` ASC) USING BTREE,
  CONSTRAINT `fk_units_course` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_units_level_group` FOREIGN KEY (`level_group_id`) REFERENCES `learning_level_groups` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 10 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of units
-- ----------------------------
INSERT INTO `units` VALUES (2, 1, 'Unit 2: Danh từ và đồ vật xung quanh (Nouns and Things Around Us)', 'Nhận biết danh từ chỉ người, đồ vật và nơi chốn; phân biệt số ít và số nhiều; dùng s/es, a/an/the, this/that/these/those, tính từ sở hữu và sở hữu cách ’s. Sản phẩm cuối Unit: chỉ vào đồ vật, gọi tên, nói số lượng và quyền sở hữu bằng 8–10 câu.', 'BEGINNER', NULL, 2, 1, '2026-06-25 02:14:13', '2026-07-20 01:34:00');
INSERT INTO `units` VALUES (3, 1, 'Unit 3: Tính từ và miêu tả người (Adjectives and Describing People)', 'Hiểu và sử dụng tính từ sau to be hoặc trước danh từ; miêu tả ngoại hình và tính cách; dùng have/has; nói về gia đình. Sản phẩm cuối Unit: miêu tả người thân hoặc bạn bè bằng 8–12 câu về tên, mối quan hệ, ngoại hình và tính cách.', 'BEGINNER', NULL, 3, 1, '2026-06-25 02:14:13', '2026-07-20 02:00:00');
INSERT INTO `units` VALUES (4, 1, 'Unit 4: Động từ và hoạt động hằng ngày (Verbs and Daily Activities)', 'Nhận biết động từ; sử dụng hiện tại đơn với các chủ ngữ; thêm s/es; tạo câu phủ định và câu hỏi với do/does; dùng trạng từ tần suất; nói giờ và lịch sinh hoạt. Sản phẩm cuối Unit: trình bày một ngày bằng 10–15 câu và trả lời câu hỏi về thói quen.', 'BEGINNER', NULL, 4, 1, '2026-06-25 02:14:13', '2026-07-20 02:30:00');
INSERT INTO `units` VALUES (5, 1, 'Unit 5: Giới từ, nhà cửa và địa điểm (Prepositions, Home and Places)', 'Sử dụng các giới từ chỉ vị trí; dùng there is/there are và dạng hỏi, phủ định; miêu tả phòng, nhà cửa; nhận biết địa điểm trong thành phố và hỏi đường. Sản phẩm cuối Unit: mô tả căn phòng hoặc ngôi nhà bằng 10–12 câu và thực hiện hội thoại hỏi đường ngắn.', 'BEGINNER', NULL, 5, 1, '2026-06-25 02:14:13', '2026-07-20 03:00:00');
INSERT INTO `units` VALUES (6, 1, 'Unit 6: Đồ ăn, số lượng và mua sắm (Food, Quantities and Shopping)', 'Phân biệt danh từ đếm được và không đếm được; dùng some/any, much/many, a lot of, How much/How many và would like; gọi món, hỏi giá và mua hàng. Sản phẩm cuối Unit: thực hiện hội thoại gọi món hoặc mua hàng dài 10–14 lượt nói.', 'BEGINNER', NULL, 6, 1, '2026-06-25 02:14:13', '2026-07-20 03:30:00');
INSERT INTO `units` VALUES (7, 1, 'Unit 7: Hoạt động đang diễn ra và khả năng (Actions in Progress and Abilities)', 'Tạo dạng verb-ing; sử dụng hiện tại tiếp diễn ở dạng khẳng định, phủ định và câu hỏi; phân biệt với hiện tại đơn; dùng can/can’t cho khả năng, yêu cầu và xin phép; nói về sở thích, thể thao và giải trí. Sản phẩm cuối Unit: trình bày hoạt động đang diễn ra, khả năng và sở thích bằng 10–15 câu.', 'BEGINNER', NULL, 7, 1, '2026-06-25 02:14:13', '2026-07-20 04:00:00');
INSERT INTO `units` VALUES (8, 1, 'Unit 8: Quá khứ, tương lai và giao tiếp tổng hợp (Past, Future and Integrated Communication)', 'Sử dụng was/were và quá khứ đơn; nhận biết động từ có quy tắc, bất quy tắc; tạo câu với did; dùng be going to cho kế hoạch; nối ý và ôn từ để hỏi. Sản phẩm cuối Unit: thực hiện bài nói 1,5–2 phút về bản thân, thói quen, việc đã làm và kế hoạch sắp tới.', 'BEGINNER', NULL, 8, 1, '2026-06-25 02:14:13', '2026-07-20 04:30:00');
INSERT INTO `units` VALUES (9, 1, 'Làm quen với tiếng Anh (Getting Started with English)', 'Học viên làm quen với bảng chữ cái, phát âm cơ bản, câu chào hỏi, đại từ nhân xưng, động từ to be và cách giới thiệu bản thân.', 'BEGINNER', NULL, 1, 1, '2026-07-20 00:05:12', '2026-07-20 00:05:12');

-- ----------------------------
-- Table structure for user_documents
-- ----------------------------
DROP TABLE IF EXISTS `user_documents`;
CREATE TABLE `user_documents`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `original_file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `file_url` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `file_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `file_size` bigint NULL DEFAULT NULL,
  `extracted_text` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'PROCESSED',
  `learning_level` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `uploaded_at` datetime NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_user_documents_user`(`user_id` ASC) USING BTREE,
  CONSTRAINT `fk_user_documents_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_documents
-- ----------------------------

-- ----------------------------
-- Table structure for user_lesson_progress
-- ----------------------------
DROP TABLE IF EXISTS `user_lesson_progress`;
CREATE TABLE `user_lesson_progress`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `lesson_id` bigint NOT NULL,
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'NOT_STARTED',
  `progress_percent` decimal(5, 2) NOT NULL DEFAULT 0.00,
  `best_score` decimal(5, 2) NOT NULL DEFAULT 0.00,
  `attempt_count` int NOT NULL DEFAULT 0,
  `last_section_id` bigint NULL DEFAULT NULL,
  `started_at` datetime NULL DEFAULT NULL,
  `completed_at` datetime NULL DEFAULT NULL,
  `last_accessed_at` datetime NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uq_user_lesson_progress`(`user_id` ASC, `lesson_id` ASC) USING BTREE,
  INDEX `idx_progress_user_status`(`user_id` ASC, `status` ASC) USING BTREE,
  INDEX `fk_progress_lesson`(`lesson_id` ASC) USING BTREE,
  INDEX `fk_progress_section`(`last_section_id` ASC) USING BTREE,
  CONSTRAINT `fk_progress_lesson` FOREIGN KEY (`lesson_id`) REFERENCES `lessons` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `fk_progress_section` FOREIGN KEY (`last_section_id`) REFERENCES `lesson_sections` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_progress_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_lesson_progress
-- ----------------------------

-- ----------------------------
-- Table structure for user_level_groups
-- ----------------------------
DROP TABLE IF EXISTS `user_level_groups`;
CREATE TABLE `user_level_groups`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `level_group_id` bigint NOT NULL,
  `placement_score` int NULL DEFAULT 0,
  `level_source` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'DIRECT_CHOICE',
  `assigned_at` datetime NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_user_level_groups_user`(`user_id` ASC) USING BTREE,
  INDEX `idx_user_level_groups_level_group`(`level_group_id` ASC) USING BTREE,
  CONSTRAINT `fk_user_level_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `fk_user_level_level_group` FOREIGN KEY (`level_group_id`) REFERENCES `learning_level_groups` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 22 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_level_groups
-- ----------------------------

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `full_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `email` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `avatar_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `provider` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'LOCAL',
  `provider_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `role_id` bigint NOT NULL,
  `status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'ACTIVE',
  `created_at` datetime NULL DEFAULT current_timestamp(),
  `updated_at` datetime NULL DEFAULT current_timestamp() ON UPDATE CURRENT_TIMESTAMP,
  `learning_level` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `level_source` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `placement_score` int NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `email`(`email` ASC) USING BTREE,
  INDEX `fk_users_role`(`role_id` ASC) USING BTREE,
  INDEX `idx_users_provider_provider_id`(`provider` ASC, `provider_id` ASC) USING BTREE,
  CONSTRAINT `fk_users_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 24 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of users
-- ----------------------------

-- ----------------------------
-- Table structure for vocabularies
-- ----------------------------
DROP TABLE IF EXISTS `vocabularies`;
CREATE TABLE `vocabularies`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `lesson_id` bigint NULL DEFAULT NULL,
  `word` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `phonetic` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `meaning_vi` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `meaning_en` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `example_sentence` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `word_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `created_at` datetime NULL DEFAULT current_timestamp(),
  `level` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'BEGINNER',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_vocabularies_lesson_id`(`lesson_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 226 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of vocabularies
-- ----------------------------
INSERT INTO `vocabularies` VALUES (62, 81, 'alphabet', '/ˈæl.fə.bet/', 'bảng chữ cái', 'a set of letters used in a language', 'The English alphabet has 26 letters.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (63, 81, 'letter', '/ˈlet.ər/', 'chữ cái', 'a written symbol in an alphabet', 'A is a letter.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (64, 81, 'name', '/neɪm/', 'tên', 'a word used to identify a person', 'Nam is a name.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (65, 81, 'spell', '/spel/', 'đánh vần', 'to say the letters of a word', 'Spell Nam: N-A-M.', 'verb', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (66, 81, 'capital letter', '/ˈkæp.ɪ.təl ˈlet.ər/', 'chữ viết hoa', 'a large form of a letter', 'N is a capital letter.', 'noun phrase', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (67, 81, 'small letter', '/smɔːl ˈlet.ər/', 'chữ viết thường', 'a small form of a letter', 'n is a small letter.', 'noun phrase', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (68, 81, 'repeat', '/rɪˈpiːt/', 'lặp lại', 'to say something again', 'Listen and repeat.', 'verb', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (69, 81, 'again', '/əˈɡen/', 'lại, một lần nữa', 'one more time', 'Again, please.', 'adverb', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (70, 82, 'vowel', '/ˈvaʊ.əl/', 'nguyên âm', 'a speech sound such as a, e, i, o or u', 'A is a vowel.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (71, 82, 'consonant', '/ˈkɒn.sə.nənt/', 'phụ âm', 'a speech sound that is not a vowel', 'B is a consonant.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (72, 82, 'sound', '/saʊnd/', 'âm thanh, âm', 'something that you hear', 'Listen to the sound.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (73, 82, 'word', '/wɜːrd/', 'từ', 'a unit of language', 'Cat is a word.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (74, 82, 'cat', '/kæt/', 'con mèo', 'a small animal', 'Cat has the vowel a.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (75, 82, 'pen', '/pen/', 'bút', 'a tool for writing', 'Pen has the vowel e.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (76, 82, 'dog', '/dɒɡ/', 'con chó', 'a common animal', 'Dog has the vowel o.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (77, 82, 'sun', '/sʌn/', 'mặt trời', 'the star that gives us light', 'Sun has the vowel u.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (78, 83, 'hello', '/həˈloʊ/', 'xin chào', 'a common greeting', 'Hello, Mai.', 'interjection', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (79, 83, 'hi', '/haɪ/', 'chào', 'an informal greeting', 'Hi, Nam.', 'interjection', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (80, 83, 'good morning', '/ɡʊd ˈmɔːr.nɪŋ/', 'chào buổi sáng', 'a morning greeting', 'Good morning, Anna.', 'phrase', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (81, 83, 'good afternoon', '/ɡʊd ˌæf.tərˈnuːn/', 'chào buổi chiều', 'an afternoon greeting', 'Good afternoon, Tom.', 'phrase', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (82, 83, 'good evening', '/ɡʊd ˈiːv.nɪŋ/', 'chào buổi tối', 'an evening greeting', 'Good evening, Mai.', 'phrase', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (83, 83, 'fine', '/faɪn/', 'khỏe, ổn', 'well or okay', 'I am fine, thank you.', 'adjective', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (84, 83, 'goodbye', '/ˌɡʊdˈbaɪ/', 'tạm biệt', 'a word used when leaving', 'Goodbye, Nam.', 'interjection', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (85, 83, 'see you', '/siː juː/', 'hẹn gặp lại', 'a friendly goodbye', 'See you, Mai.', 'phrase', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (86, 84, 'I', '/aɪ/', 'tôi', 'the person speaking', 'I means the speaker.', 'pronoun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (87, 84, 'you', '/juː/', 'bạn, các bạn', 'the person or people spoken to', 'You means the listener.', 'pronoun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (88, 84, 'he', '/hiː/', 'anh ấy', 'one male person', 'Nam: he.', 'pronoun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (89, 84, 'she', '/ʃiː/', 'cô ấy', 'one female person', 'Mai: she.', 'pronoun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (90, 84, 'it', '/ɪt/', 'nó', 'one thing or animal', 'A book: it.', 'pronoun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (91, 84, 'we', '/wiː/', 'chúng tôi, chúng ta', 'the speaker and another person', 'Mai and I: we.', 'pronoun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (92, 84, 'they', '/ðeɪ/', 'họ, chúng', 'more than one person or thing', 'Nam and Mai: they.', 'pronoun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (93, 84, 'pronoun', '/ˈproʊ.naʊn/', 'đại từ', 'a word used instead of a noun', 'He is a pronoun.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (94, 85, 'am', '/æm/', 'là, thì, ở', 'the form of be used with I', 'I am Nam.', 'verb', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (95, 85, 'is', '/ɪz/', 'là, thì, ở', 'the form of be used with he, she and it', 'She is Mai.', 'verb', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (96, 85, 'are', '/ɑːr/', 'là, thì, ở', 'the form of be used with you, we and they', 'They are students.', 'verb', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (97, 85, 'student', '/ˈstuː.dənt/', 'học sinh, sinh viên', 'a person who studies', 'I am a student.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (98, 85, 'teacher', '/ˈtiː.tʃər/', 'giáo viên', 'a person who teaches', 'She is a teacher.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (99, 85, 'book', '/bʊk/', 'quyển sách', 'pages with writing in them', 'It is a book.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (100, 85, 'happy', '/ˈhæp.i/', 'vui', 'feeling pleased', 'We are happy.', 'adjective', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (101, 85, 'friend', '/frend/', 'bạn bè', 'a person you like and know', 'He is my friend.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (102, 86, 'doctor', '/ˈdɒk.tər/', 'bác sĩ', 'a person who treats sick people', 'She is a doctor.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (103, 86, 'worker', '/ˈwɜːr.kər/', 'công nhân, người lao động', 'a person who works', 'He is a worker.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (104, 86, 'engineer', '/ˌen.dʒɪˈnɪr/', 'kỹ sư', 'a person who designs or builds things', 'He is an engineer.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (105, 86, 'kind', '/kaɪnd/', 'tốt bụng', 'friendly and helpful', 'Mai is kind.', 'adjective', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (106, 86, 'tired', '/taɪrd/', 'mệt', 'needing rest', 'I am tired.', 'adjective', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (107, 86, 'busy', '/ˈbɪz.i/', 'bận', 'having much to do', 'She is busy.', 'adjective', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (108, 86, 'a', '/ə/', 'một', 'used before one singular noun', 'He is a teacher.', 'article', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (109, 86, 'an', '/ən/', 'một', 'used before a vowel sound', 'She is an engineer.', 'article', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (110, 87, 'not', '/nɒt/', 'không', 'used to make a sentence negative', 'I am not tired.', 'adverb', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (111, 87, 'is not', '/ɪz nɒt/', 'không phải, không ở trạng thái', 'the negative form of is', 'She is not a doctor.', 'verb phrase', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (112, 87, 'isn\'t', '/ˈɪz.ənt/', 'không phải', 'the short form of is not', 'He isn\'t a student.', 'contraction', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (113, 87, 'are not', '/ɑːr nɒt/', 'không phải', 'the negative form of are', 'They are not teachers.', 'verb phrase', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (114, 87, 'aren\'t', '/ɑːrnt/', 'không phải', 'the short form of are not', 'We aren\'t doctors.', 'contraction', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (115, 87, 'young', '/jʌŋ/', 'trẻ', 'not old', 'Tom is young.', 'adjective', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (116, 87, 'old', '/oʊld/', 'già, cũ', 'not young or not new', 'The book is old.', 'adjective', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (117, 87, 'sad', '/sæd/', 'buồn', 'not happy', 'Mai is not sad.', 'adjective', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (118, 88, 'yes', '/jes/', 'có, vâng', 'a positive answer', 'Yes, I am.', 'adverb', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (119, 88, 'no', '/noʊ/', 'không', 'a negative answer', 'No, I am not.', 'adverb', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (120, 88, 'question', '/ˈkwes.tʃən/', 'câu hỏi', 'something asked for information', 'This is a question.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (121, 88, 'answer', '/ˈæn.sər/', 'câu trả lời', 'a reply to a question', 'Choose the answer.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (122, 88, 'short answer', '/ʃɔːrt ˈæn.sər/', 'câu trả lời ngắn', 'a brief answer', 'Yes, she is. This is a short answer.', 'noun phrase', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (123, 88, 'right', '/raɪt/', 'đúng', 'correct', 'Yes, that is right.', 'adjective', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (124, 88, 'wrong', '/rɒŋ/', 'sai', 'not correct', 'No, that is wrong.', 'adjective', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (125, 88, 'ready', '/ˈred.i/', 'sẵn sàng', 'prepared', 'Are you ready?', 'adjective', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (126, 89, 'years old', '/jɪrz oʊld/', 'tuổi', 'used to state age', 'I am twenty years old.', 'phrase', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (127, 89, 'from', '/frʌm/', 'đến từ', 'used to show a place of origin', 'I am from Vietnam.', 'preposition', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (128, 89, 'city', '/ˈsɪt.i/', 'thành phố', 'a large town', 'Hanoi is a city.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (129, 89, 'country', '/ˈkʌn.tri/', 'quốc gia', 'an area with its own government', 'Vietnam is a country.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (130, 89, 'Vietnam', '/ˌvjetˈnɑːm/', 'Việt Nam', 'a country in Southeast Asia', 'I am from Vietnam.', 'proper noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (131, 89, 'Hanoi', '/hæˈnɔɪ/', 'Hà Nội', 'the capital city of Vietnam', 'I am from Hanoi.', 'proper noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (132, 89, 'introduce', '/ˌɪn.trəˈduːs/', 'giới thiệu', 'to tell someone who you are', 'Introduce yourself.', 'verb', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (133, 89, 'nice to meet you', '/naɪs tə miːt juː/', 'rất vui được gặp bạn', 'a polite phrase when meeting someone', 'Nice to meet you, Tom.', 'phrase', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (134, 90, 'review', '/rɪˈvjuː/', 'ôn tập', 'to study something again', 'Review Unit 1.', 'verb', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (135, 90, 'test', '/test/', 'bài kiểm tra', 'a set of questions', 'This is a short test.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (136, 90, 'correct', '/kəˈrekt/', 'đúng', 'without an error', 'Choose the correct answer.', 'adjective', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (137, 90, 'mistake', '/mɪˈsteɪk/', 'lỗi sai', 'something that is not correct', 'Find the mistake.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (138, 90, 'choose', '/tʃuːz/', 'chọn', 'to select one thing', 'Choose A, B or C.', 'verb', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (139, 90, 'write', '/raɪt/', 'viết', 'to make words with a pen or keyboard', 'Write your name.', 'verb', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (140, 90, 'speak', '/spiːk/', 'nói', 'to say words', 'Speak clearly.', 'verb', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (141, 90, 'score', '/skɔːr/', 'điểm số', 'the number of points in a test', 'Your score is ten.', 'noun', '2026-07-20 00:05:12', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (142, 3, 'noun', '/naʊn/', 'danh từ', 'a word that names a person, thing or place', 'Teacher, book and school are nouns.', 'noun', '2026-07-20 01:34:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (143, 3, 'person', '/ˈpɜːr.sən/', 'người', 'a human being', 'A teacher is a person.', 'noun', '2026-07-20 01:34:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (144, 3, 'thing', '/θɪŋ/', 'đồ vật, sự vật', 'an object that is not a person or place', 'A book is a thing.', 'noun', '2026-07-20 01:34:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (145, 3, 'place', '/pleɪs/', 'nơi, địa điểm', 'an area or location', 'A school is a place.', 'noun', '2026-07-20 01:34:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (146, 3, 'teacher', '/ˈtiː.tʃər/', 'giáo viên', 'a person who teaches', 'She is a teacher.', 'noun', '2026-07-20 01:34:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (147, 3, 'student', '/ˈstuː.dənt/', 'học sinh, sinh viên', 'a person who studies', 'Mai is a student.', 'noun', '2026-07-20 01:34:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (148, 3, 'book', '/bʊk/', 'quyển sách', 'pages with words or pictures', 'It is a book.', 'noun', '2026-07-20 01:34:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (149, 3, 'pen', '/pen/', 'bút', 'a tool used for writing', 'It is a pen.', 'noun', '2026-07-20 01:34:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (150, 3, 'bag', '/bæɡ/', 'cặp, túi', 'a container used to carry things', 'It is a bag.', 'noun', '2026-07-20 01:34:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (151, 3, 'classroom', '/ˈklæs.ruːm/', 'phòng học', 'a room where students learn', 'The classroom is at school.', 'noun', '2026-07-20 01:34:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (152, 3, 'school', '/skuːl/', 'trường học', 'a place where people learn', 'Mai is at school.', 'noun', '2026-07-20 01:34:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (153, 3, 'home', '/hoʊm/', 'nhà, nơi ở', 'the place where a person lives', 'Nam is at home.', 'noun', '2026-07-20 01:34:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (154, 5, 'adjective', '/ˈædʒ.ɪk.tɪv/', 'tính từ', 'a word that describes a person or thing', 'Tall and kind are adjectives.', 'noun', '2026-07-20 02:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (155, 5, 'describe', '/dɪˈskraɪb/', 'miêu tả', 'to say what someone or something is like', 'Adjectives describe people and things.', 'verb', '2026-07-20 02:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (156, 5, 'tall', '/tɔːl/', 'cao', 'having greater than usual height', 'He is tall.', 'adjective', '2026-07-20 02:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (157, 5, 'short', '/ʃɔːrt/', 'thấp, ngắn', 'having less than usual height or length', 'She is short.', 'adjective', '2026-07-20 02:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (158, 5, 'young', '/jʌŋ/', 'trẻ', 'not old', 'Lan is young.', 'adjective', '2026-07-20 02:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (159, 5, 'old', '/oʊld/', 'già, lớn tuổi, cũ', 'not young or not new', 'Mr. Brown is old.', 'adjective', '2026-07-20 02:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (160, 5, 'happy', '/ˈhæp.i/', 'vui, hạnh phúc', 'feeling pleased or glad', 'I am happy.', 'adjective', '2026-07-20 02:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (161, 5, 'sad', '/sæd/', 'buồn', 'feeling unhappy', 'She is sad.', 'adjective', '2026-07-20 02:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (162, 5, 'kind', '/kaɪnd/', 'tốt bụng', 'friendly and helpful to others', 'My teacher is kind.', 'adjective', '2026-07-20 02:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (163, 5, 'friendly', '/ˈfrend.li/', 'thân thiện', 'kind and pleasant to other people', 'Nam is friendly.', 'adjective', '2026-07-20 02:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (164, 5, 'funny', '/ˈfʌn.i/', 'vui tính, hài hước', 'making people laugh', 'He is funny.', 'adjective', '2026-07-20 02:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (165, 5, 'quiet', '/ˈkwaɪ.ət/', 'ít nói, yên tĩnh', 'making little noise or not talking much', 'She is quiet.', 'adjective', '2026-07-20 02:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (166, 31, 'verb', '/vɜːrb/', 'động từ', 'a word that shows an action or state', 'Read and cook are verbs.', 'noun', '2026-07-20 02:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (167, 31, 'wake up', '/weɪk ʌp/', 'thức dậy, tỉnh giấc', 'to stop sleeping', 'I wake up in the morning.', 'phrasal verb', '2026-07-20 02:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (168, 31, 'get up', '/ɡet ʌp/', 'thức dậy và ra khỏi giường', 'to leave the bed after waking', 'I get up at home.', 'phrasal verb', '2026-07-20 02:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (169, 31, 'brush', '/brʌʃ/', 'chải, đánh', 'to clean something with a brush', 'I brush my teeth.', 'verb', '2026-07-20 02:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (170, 31, 'wash', '/wɒʃ/', 'rửa, giặt', 'to clean with water', 'I wash my face.', 'verb', '2026-07-20 02:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (171, 31, 'eat', '/iːt/', 'ăn', 'to put food in the mouth and swallow it', 'I eat breakfast.', 'verb', '2026-07-20 02:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (172, 31, 'go', '/ɡoʊ/', 'đi', 'to move or travel to a place', 'I go to school.', 'verb', '2026-07-20 02:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (173, 31, 'study', '/ˈstʌd.i/', 'học', 'to learn about a subject', 'I study English.', 'verb', '2026-07-20 02:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (174, 31, 'work', '/wɜːrk/', 'làm việc', 'to do a job', 'I work in the afternoon.', 'verb', '2026-07-20 02:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (175, 31, 'cook', '/kʊk/', 'nấu ăn', 'to prepare food using heat', 'I cook at home.', 'verb', '2026-07-20 02:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (176, 31, 'watch', '/wɒtʃ/', 'xem, quan sát', 'to look at something for a period of time', 'I watch TV.', 'verb', '2026-07-20 02:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (177, 31, 'read', '/riːd/', 'đọc', 'to look at and understand written words', 'I read a book.', 'verb', '2026-07-20 02:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (178, 41, 'preposition', '/ˌprep.əˈzɪʃ.ən/', 'giới từ', 'a word that shows a relationship such as position', 'In, on and under are prepositions.', 'noun', '2026-07-20 03:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (179, 41, 'position', '/pəˈzɪʃ.ən/', 'vị trí', 'the place where someone or something is', 'The sentence shows the position of the book.', 'noun', '2026-07-20 03:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (180, 41, 'where', '/wer/', 'ở đâu', 'used to ask about a place or position', 'Where is the book?', 'question word', '2026-07-20 03:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (181, 41, 'in', '/ɪn/', 'trong, bên trong', 'inside a place or container', 'The pen is in the bag.', 'preposition', '2026-07-20 03:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (182, 41, 'on', '/ɒn/', 'trên, ở trên', 'on a surface and touching it', 'The book is on the table.', 'preposition', '2026-07-20 03:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (183, 41, 'under', '/ˈʌn.dər/', 'dưới, ở phía dưới', 'in a lower position than something', 'The cat is under the chair.', 'preposition', '2026-07-20 03:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (184, 41, 'book', '/bʊk/', 'quyển sách', 'pages with words or pictures', 'The book is on the table.', 'noun', '2026-07-20 03:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (185, 41, 'table', '/ˈteɪ.bəl/', 'cái bàn', 'a piece of furniture with a flat top', 'The book is on the table.', 'noun', '2026-07-20 03:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (186, 41, 'cat', '/kæt/', 'con mèo', 'a small animal often kept as a pet', 'The cat is under the chair.', 'noun', '2026-07-20 03:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (187, 41, 'chair', '/tʃer/', 'cái ghế', 'a seat for one person', 'The cat is under the chair.', 'noun', '2026-07-20 03:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (188, 41, 'bag', '/bæɡ/', 'túi, cặp', 'a container used to carry things', 'The pen is in the bag.', 'noun', '2026-07-20 03:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (189, 41, 'box', '/bɒks/', 'cái hộp', 'a container with flat sides', 'The book is in the box.', 'noun', '2026-07-20 03:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (190, 51, 'countable noun', '/ˈkaʊn.tə.bəl naʊn/', 'danh từ đếm được', 'a noun for a person or thing that can be counted', 'Apple is a countable noun.', 'noun phrase', '2026-07-20 03:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (191, 51, 'count', '/kaʊnt/', 'đếm', 'to say numbers for separate people or things', 'I can count three apples.', 'verb', '2026-07-20 03:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (192, 51, 'apple', '/ˈæp.əl/', 'quả táo', 'a round fruit that can be red, green or yellow', 'I have two apples.', 'countable noun', '2026-07-20 03:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (193, 51, 'banana', '/bəˈnæn.ə/', 'quả chuối', 'a long curved yellow fruit', 'I have three bananas.', 'countable noun', '2026-07-20 03:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (194, 51, 'egg', '/eɡ/', 'quả trứng', 'an oval food produced by a bird', 'I have four eggs.', 'countable noun', '2026-07-20 03:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (195, 51, 'orange', '/ˈɒr.ɪndʒ/', 'quả cam', 'a round orange-colored fruit', 'I have five oranges.', 'countable noun', '2026-07-20 03:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (196, 51, 'bottle', '/ˈbɒt.əl/', 'chai, lọ', 'a container with a narrow top', 'There are two bottles.', 'countable noun', '2026-07-20 03:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (197, 51, 'cup', '/kʌp/', 'cốc, tách', 'a small container used for drinking', 'There are three cups.', 'countable noun', '2026-07-20 03:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (198, 51, 'bowl', '/boʊl/', 'cái bát, tô', 'a round deep container for food', 'There are two bowls.', 'countable noun', '2026-07-20 03:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (199, 51, 'plate', '/pleɪt/', 'cái đĩa', 'a flat dish used for food', 'There are four plates.', 'countable noun', '2026-07-20 03:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (200, 51, 'sandwich', '/ˈsæn.wɪtʃ/', 'bánh mì kẹp', 'food made with a filling between pieces of bread', 'I have two sandwiches.', 'countable noun', '2026-07-20 03:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (201, 51, 'carrot', '/ˈkær.ət/', 'củ cà rốt', 'a long orange vegetable', 'I have three carrots.', 'countable noun', '2026-07-20 03:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (202, 61, 'base verb', '/beɪs vɜːrb/', 'động từ nguyên mẫu, động từ gốc', 'the basic form of a verb', 'Play is a base verb.', 'noun phrase', '2026-07-20 04:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (203, 61, 'verb-ing form', '/vɜːrb ɪŋ fɔːrm/', 'dạng động từ thêm ing', 'a verb form ending in ing', 'Playing is a verb-ing form.', 'noun phrase', '2026-07-20 04:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (204, 61, 'play', '/pleɪ/', 'chơi', 'to take part in a game or activity', 'Play changes to playing.', 'verb', '2026-07-20 04:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (205, 61, 'playing', '/ˈpleɪ.ɪŋ/', 'đang chơi, dạng ing của play', 'the verb-ing form of play', 'Play plus ing is playing.', 'verb-ing form', '2026-07-20 04:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (206, 61, 'make', '/meɪk/', 'làm, tạo ra', 'to create or produce something', 'Make changes to making.', 'verb', '2026-07-20 04:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (207, 61, 'making', '/ˈmeɪ.kɪŋ/', 'đang làm, dạng ing của make', 'the verb-ing form of make', 'Remove e: make becomes making.', 'verb-ing form', '2026-07-20 04:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (208, 61, 'run', '/rʌn/', 'chạy', 'to move quickly on foot', 'Run changes to running.', 'verb', '2026-07-20 04:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (209, 61, 'running', '/ˈrʌn.ɪŋ/', 'đang chạy, dạng ing của run', 'the verb-ing form of run', 'Double n: run becomes running.', 'verb-ing form', '2026-07-20 04:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (210, 61, 'swim', '/swɪm/', 'bơi', 'to move through water', 'Swim changes to swimming.', 'verb', '2026-07-20 04:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (211, 61, 'swimming', '/ˈswɪm.ɪŋ/', 'đang bơi, dạng ing của swim', 'the verb-ing form of swim', 'Double m: swim becomes swimming.', 'verb-ing form', '2026-07-20 04:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (212, 61, 'write', '/raɪt/', 'viết', 'to make words with a pen or keyboard', 'Write changes to writing.', 'verb', '2026-07-20 04:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (213, 61, 'writing', '/ˈraɪ.tɪŋ/', 'đang viết, dạng ing của write', 'the verb-ing form of write', 'Remove e: write becomes writing.', 'verb-ing form', '2026-07-20 04:00:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (214, 71, 'was', '/wɒz/', 'đã là, đã ở', 'the past form of am and is', 'I was happy yesterday.', 'verb', '2026-07-20 04:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (215, 71, 'were', '/wɜːr/', 'đã là, đã ở', 'the past form of are', 'They were at school yesterday.', 'verb', '2026-07-20 04:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (216, 71, 'now', '/naʊ/', 'bây giờ', 'at the present time', 'She is at home now.', 'adverb', '2026-07-20 04:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (217, 71, 'today', '/təˈdeɪ/', 'hôm nay', 'on this day', 'I am busy today.', 'time word', '2026-07-20 04:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (218, 71, 'yesterday', '/ˈjes.tər.deɪ/', 'hôm qua', 'on the day before today', 'I was tired yesterday.', 'time word', '2026-07-20 04:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (219, 71, 'last night', '/læst naɪt/', 'tối qua', 'during the night before today', 'She was at home last night.', 'time phrase', '2026-07-20 04:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (220, 71, 'last week', '/læst wiːk/', 'tuần trước', 'during the week before this week', 'We were busy last week.', 'time phrase', '2026-07-20 04:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (221, 71, 'at home', '/ət hoʊm/', 'ở nhà', 'in the place where someone lives', 'Nam was at home yesterday.', 'prepositional phrase', '2026-07-20 04:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (222, 71, 'at school', '/ət skuːl/', 'ở trường', 'in or attending school', 'Mai was at school yesterday.', 'prepositional phrase', '2026-07-20 04:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (223, 71, 'happy', '/ˈhæp.i/', 'vui, hạnh phúc', 'feeling pleased or glad', 'They were happy yesterday.', 'adjective', '2026-07-20 04:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (224, 71, 'tired', '/taɪrd/', 'mệt', 'needing rest', 'I was tired last night.', 'adjective', '2026-07-20 04:30:00', 'BEGINNER');
INSERT INTO `vocabularies` VALUES (225, 71, 'busy', '/ˈbɪz.i/', 'bận', 'having a lot to do', 'We were busy last week.', 'adjective', '2026-07-20 04:30:00', 'BEGINNER');

SET FOREIGN_KEY_CHECKS = 1;
