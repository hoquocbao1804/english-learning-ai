package com.hoquocbao.englishlearningai.dto;

import lombok.*;

@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class AiSourceDto {
    private Long documentId;
    private String documentName;
    private Integer pageNumber;
    private Integer chunkIndex;
    private Double similarity;
}
