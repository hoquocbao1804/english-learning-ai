package com.hoquocbao.englishlearningai.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "document_chunks", indexes = {
        @Index(name = "idx_document_chunks_user_doc", columnList = "user_id,user_document_id,chunk_index")
})
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class DocumentChunk {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_document_id", nullable = false)
    private UserDocument userDocument;

    @Column(name = "user_id", nullable = false)
    private Long userId;

    @Column(name = "chunk_index", nullable = false)
    private Integer chunkIndex;

    @Column(name = "page_number")
    private Integer pageNumber;

    @Lob
    @Column(name = "content", nullable = false, columnDefinition = "LONGTEXT")
    private String content;

    @Lob
    @Column(name = "embedding", nullable = false, columnDefinition = "LONGTEXT")
    private String embedding;

    @Column(name = "embedding_model", length = 100)
    private String embeddingModel;

    @Column(name = "created_at", nullable = false)
    @Builder.Default
    private LocalDateTime createdAt = LocalDateTime.now();
}
