package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.UserDocument;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface UserDocumentRepository extends JpaRepository<UserDocument, Long> {
    List<UserDocument> findByUserIdOrderByUploadedAtDesc(Long userId);
    Optional<UserDocument> findByIdAndUserId(Long id, Long userId);
}
