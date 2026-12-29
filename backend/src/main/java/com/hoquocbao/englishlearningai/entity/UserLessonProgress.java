package com.hoquocbao.englishlearningai.entity;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity @Table(name="user_lesson_progress", uniqueConstraints=@UniqueConstraint(columnNames={"user_id","lesson_id"}))
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class UserLessonProgress {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @com.fasterxml.jackson.annotation.JsonIgnore @ManyToOne(optional=false) @JoinColumn(name="user_id") private User user;
 @ManyToOne(optional=false) @JoinColumn(name="lesson_id") private Lesson lesson;
 private String status;
 @Column(name="progress_percent") private BigDecimal progressPercent;
 @Column(name="best_score") private BigDecimal bestScore;
 @Column(name="attempt_count") private Integer attemptCount;
 @Column(name="last_section_id") private Long lastSectionId;
 @Column(name="started_at") private LocalDateTime startedAt;
 @Column(name="completed_at") private LocalDateTime completedAt;
 @Column(name="last_accessed_at") private LocalDateTime lastAccessedAt;
 @PrePersist void create(){ if(status==null)status="NOT_STARTED"; if(progressPercent==null)progressPercent=BigDecimal.ZERO; if(bestScore==null)bestScore=BigDecimal.ZERO; if(attemptCount==null)attemptCount=0; lastAccessedAt=LocalDateTime.now(); }
 @PreUpdate void update(){ lastAccessedAt=LocalDateTime.now(); }
}
