package com.hoquocbao.englishlearningai.entity;

import jakarta.persistence.*; import lombok.*; import java.math.BigDecimal; import java.time.LocalDateTime;
import com.hoquocbao.englishlearningai.entity.LearningDocument;
@Entity @Table(name="learning_histories") @Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class LearningHistory {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @ManyToOne @JoinColumn(name="user_id", nullable=false) private User user;
 @ManyToOne @JoinColumn(name="lesson_id") private Lesson lesson;
 @ManyToOne @JoinColumn(name="document_id") private LearningDocument document;
 @Column(name="activity_type", nullable=false) private String activityType;
 @Column(name="duration_minutes") private Integer durationMinutes;
 @Column(name="progress_percent") private BigDecimal progressPercent;
 @Column(name="learned_at") private LocalDateTime learnedAt;
 @PrePersist void prePersist(){ learnedAt=LocalDateTime.now(); if(durationMinutes==null) durationMinutes=0; if(progressPercent==null) progressPercent=BigDecimal.ZERO; }
}
