package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.LearningHistory;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.*;
import java.time.LocalDateTime;

public interface LearningHistoryRepository extends JpaRepository<LearningHistory, Long> {
    List<LearningHistory> findByUserIdOrderByLearnedAtDesc(Long userId);
    List<LearningHistory> findByUserIdAndLearnedAtBetweenOrderByLearnedAtAsc(Long userId, LocalDateTime from, LocalDateTime to);
    List<LearningHistory> findTop10ByUserIdOrderByLearnedAtDesc(Long userId);
}
