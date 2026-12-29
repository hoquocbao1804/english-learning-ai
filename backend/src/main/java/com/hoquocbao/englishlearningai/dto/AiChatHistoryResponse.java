package com.hoquocbao.englishlearningai.dto;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class AiChatHistoryResponse {
    private Long id;
    private String sessionId;
    private String mode;
    private String question;
    private String answer;
    private Long documentId;
    private String source;
    private LocalDateTime createdAt;
}
