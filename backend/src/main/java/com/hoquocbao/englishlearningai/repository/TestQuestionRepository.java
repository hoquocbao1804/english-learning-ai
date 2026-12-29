package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.TestQuestion;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface TestQuestionRepository extends JpaRepository<TestQuestion, Long> {
    List<TestQuestion> findByTestIdOrderByIdAsc(Long testId);
}
