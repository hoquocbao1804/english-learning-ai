package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.DocumentChunk;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface DocumentChunkRepository extends JpaRepository<DocumentChunk, Long> {
    List<DocumentChunk> findByUserIdAndUserDocumentIdOrderByChunkIndexAsc(Long userId, Long userDocumentId);
    void deleteByUserDocumentId(Long userDocumentId);
}
