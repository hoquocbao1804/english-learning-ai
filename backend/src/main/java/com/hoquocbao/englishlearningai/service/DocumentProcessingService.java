package com.hoquocbao.englishlearningai.service;

import com.hoquocbao.englishlearningai.entity.*;
import com.hoquocbao.englishlearningai.repository.DocumentChunkRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import java.time.LocalDateTime;
import java.util.*;

@Service
@RequiredArgsConstructor
@Slf4j
public class DocumentProcessingService {
    private final TextPreprocessingService preprocessingService;
    private final ChunkingService chunkingService;
    private final EmbeddingService embeddingService;
    private final DocumentChunkRepository chunkRepository;

    @Transactional
    public int process(UserDocument document) {
        if (document == null || document.getId() == null || document.getUser() == null || document.getUser().getId() == null)
            throw new IllegalArgumentException("Tài liệu chưa hợp lệ để xử lý RAG.");
        String normalized = preprocessingService.normalize(document.getExtractedText());
        if (!StringUtils.hasText(normalized)) throw new IllegalArgumentException("Tài liệu không có văn bản để tạo dữ liệu AI.");

        List<String> chunks = chunkingService.chunk(normalized);
        if (chunks.isEmpty()) throw new IllegalArgumentException("Không thể chia tài liệu thành chunk.");
        chunkRepository.deleteByUserDocumentId(document.getId());
        List<List<Double>> vectors = embeddingService.embedAll(chunks);
        List<DocumentChunk> entities = new ArrayList<>();
        for (int index = 0; index < chunks.size(); index++) {
            entities.add(DocumentChunk.builder()
                    .userDocument(document)
                    .userId(document.getUser().getId())
                    .chunkIndex(index)
                    .pageNumber(null)
                    .content(chunks.get(index))
                    .embedding(embeddingService.toJson(vectors.get(index)))
                    .embeddingModel(embeddingService.modelName())
                    .createdAt(LocalDateTime.now())
                    .build());
        }
        chunkRepository.saveAll(entities);
        log.info("RAG processing completed documentId={} chunks={}", document.getId(), chunks.size());
        return chunks.size();
    }
}
