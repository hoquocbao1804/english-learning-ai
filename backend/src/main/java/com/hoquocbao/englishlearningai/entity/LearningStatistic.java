package com.hoquocbao.englishlearningai.entity;

import jakarta.persistence.*; import lombok.*; import java.math.BigDecimal; import java.time.LocalDate; import java.time.LocalDateTime;
@Entity @Table(name="learning_statistics", uniqueConstraints=@UniqueConstraint(name="uq_user_statistic_date", columnNames={"user_id","statistic_date"})) @Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class LearningStatistic {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @ManyToOne @JoinColumn(name="user_id", nullable=false) private User user;
 @Column(name="statistic_date", nullable=false) private LocalDate statisticDate;
 @Column(name="total_lessons_completed") private Integer totalLessonsCompleted;
 @Column(name="total_exercises_done") private Integer totalExercisesDone;
 @Column(name="total_correct_answers") private Integer totalCorrectAnswers;
 @Column(name="total_study_minutes") private Integer totalStudyMinutes;
 @Column(name="average_score") private BigDecimal averageScore;
 @Column(name="created_at") private LocalDateTime createdAt;
 @PrePersist void prePersist(){ createdAt=LocalDateTime.now(); if(totalLessonsCompleted==null) totalLessonsCompleted=0; if(totalExercisesDone==null) totalExercisesDone=0; if(totalCorrectAnswers==null) totalCorrectAnswers=0; if(totalStudyMinutes==null) totalStudyMinutes=0; if(averageScore==null) averageScore=BigDecimal.ZERO; }
}
