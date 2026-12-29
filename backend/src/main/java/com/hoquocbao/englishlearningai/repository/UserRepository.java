package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByEmail(String email);
    boolean existsByEmail(String email);
    Optional<User> findByProviderAndProviderId(String provider, String providerId);
    long countByStatus(String status);

    long countByLearningLevel(String learningLevel);

    long countByCreatedAtAfter(java.time.LocalDateTime dateTime);
}
