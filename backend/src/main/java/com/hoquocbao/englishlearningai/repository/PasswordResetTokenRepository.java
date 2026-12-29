package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.PasswordResetToken;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface PasswordResetTokenRepository extends JpaRepository<PasswordResetToken, Long> {
    List<PasswordResetToken> findAllByUserIdAndUsedFalse(Long userId);
    Optional<PasswordResetToken> findTopByUserIdAndUsedFalseOrderByCreatedAtDesc(Long userId);
    Optional<PasswordResetToken> findTopByUserIdOrderByCreatedAtDesc(Long userId);
    boolean existsByToken(String token);
}
