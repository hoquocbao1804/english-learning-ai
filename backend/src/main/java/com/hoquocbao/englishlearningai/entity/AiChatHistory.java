package com.hoquocbao.englishlearningai.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "ai_chat_histories")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class AiChatHistory {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_document_id")
    private UserDocument userDocument;

    @Column(name = "session_id", length = 64)
    private String sessionId;

    @Lob
    @Column(nullable = false)
    private String question;

    @Lob
    @Column(nullable = false)
    private String answer;

    @Column(name = "model_name", length = 100)
    private String modelName;

    @Column(name = "created_at")
    private LocalDateTime createdAt;
}
