package com.hoquocbao.englishlearningai.dto;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class AiChatRequest {
    private String message;
    private String mode;
    private Long documentId;
    private String sessionId;
}
