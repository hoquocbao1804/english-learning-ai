package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.LearningTest;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface LearningTestRepository extends JpaRepository<LearningTest, Long> {
    Optional<LearningTest> findFirstByTestTypeIgnoreCaseAndActiveTrueOrderByIdAsc(String testType);
}
