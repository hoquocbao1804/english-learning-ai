package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.AiChatHistory;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface AiChatHistoryRepository extends JpaRepository<AiChatHistory, Long> {
    long countByCreatedAtAfter(java.time.LocalDateTime dateTime);

    List<AiChatHistory> findTop100ByUserIdOrderByCreatedAtDesc(Long userId);

    List<AiChatHistory> findByUserIdAndSessionIdOrderByCreatedAtAsc(Long userId, String sessionId);
}
