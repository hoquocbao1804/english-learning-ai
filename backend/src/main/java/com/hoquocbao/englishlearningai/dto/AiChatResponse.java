package com.hoquocbao.englishlearningai.dto;

import lombok.Builder;
import lombok.Getter;
import java.time.LocalDateTime;
import java.util.List;

@Getter
@Builder
public class AiChatResponse {
    private boolean success;
    private boolean ok;
    private String mode;
    private String answer;
    private Long documentId;
    private String source;
    private boolean foundInDocument;
    private List<String> evidence;
    private List<AiSourceDto> sources;
    private LocalDateTime createdAt;
}
