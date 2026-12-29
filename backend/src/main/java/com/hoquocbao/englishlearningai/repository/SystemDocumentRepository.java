package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.SystemDocument;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface SystemDocumentRepository extends JpaRepository<SystemDocument, Long> {
    List<SystemDocument> findAllByOrderByUploadedAtDesc();
    List<SystemDocument> findByLevelIgnoreCaseOrderByUploadedAtDesc(String level);
}
