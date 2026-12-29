package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.UserLessonProgress;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;
import java.time.LocalDateTime;

public interface UserLessonProgressRepository
        extends JpaRepository<UserLessonProgress, Long> {

 Optional<UserLessonProgress> findByUserIdAndLessonId(
         Long userId,
         Long lessonId
 );

 List<UserLessonProgress> findByUserId(Long userId);

 List<UserLessonProgress> findByUserIdAndCompletedAtBetween(Long userId, LocalDateTime from, LocalDateTime to);

 List<UserLessonProgress> findTop10ByUserIdAndStatusIgnoreCaseOrderByCompletedAtDesc(Long userId, String status);
}