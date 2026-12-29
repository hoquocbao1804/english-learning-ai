package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.CustomerReview;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.EntityGraph;
import java.util.*;

public interface CustomerReviewRepository extends JpaRepository<CustomerReview, Long> {
    @EntityGraph(attributePaths = {"user", "lesson", "document"})
    List<CustomerReview> findByStatusOrderByCreatedAtDesc(String status);
    @EntityGraph(attributePaths = {"user", "lesson", "document"})
    List<CustomerReview> findByUserIdOrderByCreatedAtDesc(Long userId);
    @EntityGraph(attributePaths = {"user", "lesson", "document"})
    Optional<CustomerReview> findByIdAndUserId(Long id, Long userId);
    long countByStatus(String status);
}
