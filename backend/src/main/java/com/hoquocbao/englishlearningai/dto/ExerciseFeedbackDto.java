package com.hoquocbao.englishlearningai.dto;

import lombok.Builder;
import lombok.Getter;

import java.math.BigDecimal;

@Getter
@Builder
public class ExerciseFeedbackDto {
    private boolean correct;
    private String correctAnswer;
    private String explanation;
    private BigDecimal score;
}
