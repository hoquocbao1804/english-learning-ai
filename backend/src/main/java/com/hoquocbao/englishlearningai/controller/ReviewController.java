package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.dto.CreateReviewRequest;
import com.hoquocbao.englishlearningai.dto.ReviewResponse;
import com.hoquocbao.englishlearningai.dto.UpdateReviewRequest;
import com.hoquocbao.englishlearningai.entity.CustomerReview;
import com.hoquocbao.englishlearningai.entity.ExerciseResult;
import com.hoquocbao.englishlearningai.entity.LearningDocument;
import com.hoquocbao.englishlearningai.entity.Lesson;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.entity.UserLessonProgress;
import com.hoquocbao.englishlearningai.repository.CustomerReviewRepository;
import com.hoquocbao.englishlearningai.repository.ExerciseRepository;
import com.hoquocbao.englishlearningai.repository.ExerciseResultRepository;
import com.hoquocbao.englishlearningai.repository.LearningDocumentRepository;
import com.hoquocbao.englishlearningai.repository.LessonRepository;
import com.hoquocbao.englishlearningai.repository.UserLessonProgressRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.*;

@RestController
@RequiredArgsConstructor
public class ReviewController {
    private static final List<String> REVIEW_TYPES = List.of("SYSTEM", "LESSON", "DOCUMENT");
    private static final double REQUIRED_PROGRESS = 0.80d;

    private final CustomerReviewRepository reviewRepository;
    private final LessonRepository lessonRepository;
    private final LearningDocumentRepository documentRepository;
    private final UserLessonProgressRepository progressRepository;
    private final ExerciseRepository exerciseRepository;
    private final ExerciseResultRepository exerciseResultRepository;

    @PostMapping("/api/reviews")
    public ApiResponse<ReviewResponse> create(Authentication authentication,
                                               @RequestBody CreateReviewRequest request) {
        User user = currentUser(authentication);
        validateReviewEligibility(user);
        CustomerReview review = new CustomerReview();
        review.setUser(user);
        applyUserFields(review, request.getRating(), request.getTitle(), request.getComment(),
                request.getReviewType(), request.getLessonId(), request.getDocumentId(), user);
        review.setStatus("APPROVED");
        review.setAdminReply(null);
        return ApiResponse.ok("Đăng đánh giá thành công", ReviewResponse.from(reviewRepository.save(review)));
    }

    @GetMapping("/api/reviews/me")
    public ApiResponse<List<ReviewResponse>> mine(Authentication authentication) {
        User user = currentUser(authentication);
        return ApiResponse.ok(toResponses(reviewRepository.findByUserIdOrderByCreatedAtDesc(user.getId())));
    }

    @PutMapping("/api/reviews/{id}")
    public ApiResponse<ReviewResponse> update(Authentication authentication,
                                               @PathVariable Long id,
                                               @RequestBody UpdateReviewRequest request) {
        User user = currentUser(authentication);
        validateReviewEligibility(user);
        CustomerReview review = reviewRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy đánh giá của bạn"));
        applyUserFields(review, request.getRating(), request.getTitle(), request.getComment(),
                request.getReviewType(), request.getLessonId(), request.getDocumentId(), user);
        review.setStatus("APPROVED");
        review.setAdminReply(null);
        return ApiResponse.ok("Cập nhật đánh giá thành công", ReviewResponse.from(reviewRepository.save(review)));
    }

    @DeleteMapping("/api/reviews/{id}")
    public ApiResponse<?> delete(Authentication authentication, @PathVariable Long id) {
        User user = currentUser(authentication);
        CustomerReview review = reviewRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy đánh giá của bạn"));
        reviewRepository.delete(review);
        return ApiResponse.ok("Xóa đánh giá thành công", null);
    }

    @GetMapping("/api/reviews/public")
    public ApiResponse<List<ReviewResponse>> publicReviews() {
        return ApiResponse.ok(toResponses(reviewRepository.findByStatusOrderByCreatedAtDesc("APPROVED")));
    }

    @GetMapping("/api/reviews/options/lessons")
    public ApiResponse<List<Map<String, Object>>> lessonOptions() {
        return ApiResponse.ok(lessonRepository.findByStatusIgnoreCaseAndIsActiveTrueOrderByUpdatedAtDesc(Lesson.STATUS_PUBLISHED)
                .stream().map(lesson -> option(lesson.getId(), lesson.getTitle())).toList());
    }

    @GetMapping("/api/reviews/options/documents")
    public ApiResponse<List<Map<String, Object>>> documentOptions(Authentication authentication) {
        User user = currentUser(authentication);
        Map<Long, LearningDocument> visible = new LinkedHashMap<>();
        documentRepository.findByIsSystemTrueOrderByUploadedAtDesc().forEach(document -> visible.put(document.getId(), document));
        documentRepository.findByUserIdOrderByUploadedAtDesc(user.getId()).forEach(document -> visible.put(document.getId(), document));
        return ApiResponse.ok(visible.values().stream().map(document -> option(document.getId(), document.getTitle())).toList());
    }

    private void validateReviewEligibility(User user) {
        List<Lesson> publishedLessons = lessonRepository.findByStatusIgnoreCaseAndIsActiveTrueOrderByUpdatedAtDesc(Lesson.STATUS_PUBLISHED);
        Set<Long> publishedLessonIds = new HashSet<>();
        publishedLessons.forEach(lesson -> publishedLessonIds.add(lesson.getId()));
        long completedLessons = progressRepository.findByUserId(user.getId()).stream()
                .filter(p -> p.getLesson() != null && publishedLessonIds.contains(p.getLesson().getId()))
                .filter(this::isLessonCompleted)
                .map(UserLessonProgress::getLesson)
                .map(Lesson::getId)
                .distinct().count();

        long totalExercises = exerciseRepository.findAll().stream()
                .filter(e -> !Boolean.FALSE.equals(e.getIsActive()))
                .filter(e -> e.getLesson() != null && publishedLessonIds.contains(e.getLesson().getId()))
                .count();
        long attemptedExercises = exerciseResultRepository.findByUserIdOrderBySubmittedAtDesc(user.getId()).stream()
                .map(ExerciseResult::getExercise)
                .filter(Objects::nonNull)
                .filter(e -> !Boolean.FALSE.equals(e.getIsActive()))
                .filter(e -> e.getLesson() != null && publishedLessonIds.contains(e.getLesson().getId()))
                .map(e -> e.getId()).distinct().count();

        double lessonRate = publishedLessons.isEmpty() ? 0d : (double) completedLessons / publishedLessons.size();
        double exerciseRate = totalExercises == 0 ? 0d : (double) attemptedExercises / totalExercises;
        if (lessonRate <= REQUIRED_PROGRESS || exerciseRate <= REQUIRED_PROGRESS) {
            throw new IllegalArgumentException(String.format(Locale.ROOT,
                    "Bạn chỉ được đánh giá sau khi hoàn thành trên 80%% bài học và bài tập. Hiện tại: bài học %.0f%%, bài tập %.0f%%.",
                    lessonRate * 100d, exerciseRate * 100d));
        }
    }

    private boolean isLessonCompleted(UserLessonProgress progress) {
        if ("COMPLETED".equalsIgnoreCase(progress.getStatus())) return true;
        BigDecimal percent = progress.getProgressPercent();
        return percent != null && percent.compareTo(new BigDecimal("100")) >= 0;
    }

    private void applyUserFields(CustomerReview review, Integer rating, String title, String comment,
                                 String reviewType, Long lessonId, Long documentId, User user) {
        validateRating(rating);
        String type = normalizeType(reviewType);
        String normalizedTitle = trimToNull(title);
        if (normalizedTitle != null && normalizedTitle.length() > 255) throw new IllegalArgumentException("Tiêu đề tối đa 255 ký tự");
        review.setRating(rating); review.setTitle(normalizedTitle); review.setComment(trimToNull(comment)); review.setReviewType(type);
        review.setLesson(null); review.setDocument(null);
        if ("LESSON".equals(type)) {
            if (lessonId == null) throw new IllegalArgumentException("LESSON bắt buộc có lessonId");
            review.setLesson(lessonRepository.findById(lessonId).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy bài học")));
        } else if ("DOCUMENT".equals(type)) {
            if (documentId == null) throw new IllegalArgumentException("DOCUMENT bắt buộc có documentId");
            LearningDocument document = documentRepository.findById(documentId).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy tài liệu"));
            boolean isSystem = Boolean.TRUE.equals(document.getIsSystem());
            boolean isOwner = document.getUser() != null && user.getId().equals(document.getUser().getId());
            if (!isSystem && !isOwner) throw new IllegalArgumentException("Bạn không có quyền đánh giá tài liệu này");
            review.setDocument(document);
        }
    }

    private User currentUser(Authentication authentication) {
        if (authentication == null || !(authentication.getPrincipal() instanceof User)) throw new IllegalArgumentException("Bạn chưa đăng nhập");
        return (User) authentication.getPrincipal();
    }
    private void validateRating(Integer rating) { if (rating == null || rating < 1 || rating > 5) throw new IllegalArgumentException("Rating phải từ 1 đến 5"); }
    private String normalizeType(String value) {
        String type = value == null ? "" : value.trim().toUpperCase(Locale.ROOT);
        if (!REVIEW_TYPES.contains(type)) throw new IllegalArgumentException("reviewType chỉ chấp nhận SYSTEM, LESSON hoặc DOCUMENT");
        return type;
    }
    private String trimToNull(String value) { return value == null || value.trim().isEmpty() ? null : value.trim(); }
    private List<ReviewResponse> toResponses(List<CustomerReview> reviews) { return reviews.stream().map(ReviewResponse::from).toList(); }
    private Map<String, Object> option(Long id, String title) { Map<String,Object> m=new LinkedHashMap<>();m.put("id",id);m.put("title",title==null?"Không có tiêu đề":title);return m; }
}
