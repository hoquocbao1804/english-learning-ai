package com.hoquocbao.englishlearningai.dto;
import lombok.*;
@Getter @Setter public class HistoryRequest { private Long lessonId; private Long documentId; private String activityType; private Integer durationMinutes; private Double progressPercent; }
