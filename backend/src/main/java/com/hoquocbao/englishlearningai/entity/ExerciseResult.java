package com.hoquocbao.englishlearningai.entity;

import jakarta.persistence.*; import lombok.*; import java.math.BigDecimal; import java.time.LocalDateTime;
@Entity @Table(name="exercise_results") @Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class ExerciseResult {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @ManyToOne @JoinColumn(name="user_id", nullable=false) private User user;
 @ManyToOne @JoinColumn(name="exercise_id", nullable=false) private Exercise exercise;
 @Column(name="user_answer", columnDefinition="TEXT") private String userAnswer;
 @Column(name="is_correct") private Boolean isCorrect;
 private BigDecimal score;
 @Column(name="submitted_at") private LocalDateTime submittedAt;
 @PrePersist void prePersist(){ submittedAt=LocalDateTime.now(); }
}
