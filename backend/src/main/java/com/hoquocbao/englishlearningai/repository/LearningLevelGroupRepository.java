package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.LearningLevelGroup;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface LearningLevelGroupRepository extends JpaRepository<LearningLevelGroup, Long> {
    Optional<LearningLevelGroup> findByCodeIgnoreCase(String code);
}
