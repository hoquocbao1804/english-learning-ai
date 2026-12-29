package com.hoquocbao.englishlearningai.dto;

import lombok.Builder;
import lombok.Getter;
import java.time.LocalDateTime;

@Getter
@Builder
public class DocumentDto {
    private Long id;
    private String title;
    private String originalFileName;
    private String fileType;
    private Long fileSize;
    private String status;
    private String type; // PERSONAL hoặc SYSTEM
    private String learningLevel;
    private LocalDateTime uploadedAt;
    private String downloadUrl;
}
