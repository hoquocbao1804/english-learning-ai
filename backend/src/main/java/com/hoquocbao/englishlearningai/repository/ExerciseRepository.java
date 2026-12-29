package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.Exercise;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ExerciseRepository extends JpaRepository<Exercise, Long> {
    List<Exercise> findByLessonId(Long lessonId);
    List<Exercise> findByLessonIdAndIsActiveTrueOrderBySortOrderAscIdAsc(Long lessonId);
}
