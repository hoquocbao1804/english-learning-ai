package com.hoquocbao.englishlearningai.dto;

import com.hoquocbao.englishlearningai.entity.Exercise;
import lombok.Builder;
import lombok.Getter;

import java.math.BigDecimal;

@Getter
@Builder
public class ExerciseQuestionDto {
    private Long id;
    private Long lessonId;
    private String question;
    private String questionType;
    private String optionA;
    private String optionB;
    private String optionC;
    private String optionD;
    private String category;
    private String level;
    private Integer sortOrder;
    private BigDecimal points;
    private String difficulty;
    private String audioUrl;
    private String imageUrl;

    public static ExerciseQuestionDto from(Exercise e) {
        return ExerciseQuestionDto.builder()
                .id(e.getId())
                .lessonId(e.getLesson() == null ? null : e.getLesson().getId())
                .question(e.getQuestion())
                .questionType(e.getQuestionType())
                .optionA(e.getOptionA())
                .optionB(e.getOptionB())
                .optionC(e.getOptionC())
                .optionD(e.getOptionD())
                .category(e.getCategory())
                .level(e.getLevel())
                .sortOrder(e.getSortOrder())
                .points(e.getPoints())
                .difficulty(e.getDifficulty())
                .audioUrl(e.getAudioUrl())
                .imageUrl(e.getImageUrl())
                .build();
    }
}
