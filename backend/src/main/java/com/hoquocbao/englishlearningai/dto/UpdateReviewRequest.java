package com.hoquocbao.englishlearningai.dto;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class UpdateReviewRequest {
    private Integer rating;
    private String title;
    private String comment;
    private String reviewType;
    private Long lessonId;
    private Long documentId;
}
