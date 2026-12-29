package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.LearningDocument;
import com.hoquocbao.englishlearningai.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface LearningDocumentRepository extends JpaRepository<LearningDocument, Long> {
    List<LearningDocument> findByUser(User user);
    List<LearningDocument> findByUserId(Long userId);
    List<LearningDocument> findByIsSystemTrueOrderByUploadedAtDesc();
    List<LearningDocument> findByIsSystemTrueAndLevelIgnoreCaseOrderByUploadedAtDesc(String level);
    List<LearningDocument> findByUserIdOrderByUploadedAtDesc(Long userId);
    Optional<LearningDocument> findByIdAndUserId(Long id, Long userId);
}
