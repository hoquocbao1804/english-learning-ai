package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.UserLevelGroup;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface UserLevelGroupRepository extends JpaRepository<UserLevelGroup, Long> {
    List<UserLevelGroup> findByLevelGroupCodeIgnoreCase(String code);
    Optional<UserLevelGroup> findByUserId(Long userId);
}
