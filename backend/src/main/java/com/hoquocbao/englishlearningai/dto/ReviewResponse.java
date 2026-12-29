package com.hoquocbao.englishlearningai.dto;

import com.hoquocbao.englishlearningai.entity.CustomerReview;
import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class ReviewResponse {
    private Long id;
    private Long userId;
    private String userFullName;
    private Long lessonId;
    private String lessonTitle;
    private Long documentId;
    private String documentTitle;
    private Integer rating;
    private String title;
    private String comment;
    private String reviewType;
    private String status;
    private String adminReply;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public static ReviewResponse from(CustomerReview review) {
        return ReviewResponse.builder()
                .id(review.getId())
                .userId(review.getUser() == null ? null : review.getUser().getId())
                .userFullName(review.getUser() == null ? null : review.getUser().getFullName())
                .lessonId(review.getLesson() == null ? null : review.getLesson().getId())
                .lessonTitle(review.getLesson() == null ? null : review.getLesson().getTitle())
                .documentId(review.getDocument() == null ? null : review.getDocument().getId())
                .documentTitle(review.getDocument() == null ? null : review.getDocument().getTitle())
                .rating(review.getRating())
                .title(review.getTitle())
                .comment(review.getComment())
                .reviewType(review.getReviewType())
                .status(review.getStatus())
                .adminReply(review.getAdminReply())
                .createdAt(review.getCreatedAt())
                .updatedAt(review.getUpdatedAt())
                .build();
    }
}
