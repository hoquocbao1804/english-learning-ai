package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.ExerciseResult;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDateTime;
import java.util.List;

public interface ExerciseResultRepository extends JpaRepository<ExerciseResult, Long> {
    List<ExerciseResult> findByUserIdOrderBySubmittedAtDesc(Long userId);
    List<ExerciseResult> findByUserIdAndSubmittedAtBetweenOrderBySubmittedAtDesc(Long userId, LocalDateTime from, LocalDateTime to);
    List<ExerciseResult> findTop10ByUserIdOrderBySubmittedAtDesc(Long userId);
    List<ExerciseResult> findByUserIdAndExerciseLessonIdOrderBySubmittedAtDesc(Long userId, Long lessonId);
}
