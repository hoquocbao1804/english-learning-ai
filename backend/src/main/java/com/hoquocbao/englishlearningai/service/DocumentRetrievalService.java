package com.hoquocbao.englishlearningai.service;

import com.hoquocbao.englishlearningai.entity.DocumentChunk;
import com.hoquocbao.englishlearningai.repository.DocumentChunkRepository;
import lombok.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import java.util.*;

@Service
@RequiredArgsConstructor
public class DocumentRetrievalService {
    private final DocumentChunkRepository chunkRepository;
    private final EmbeddingService embeddingService;
    @Value("${app.ai.rag.top-k:4}") private int topK;
    @Value("${app.ai.rag.similarity-threshold:0.30}") private double threshold;

    public List<RetrievedChunk> retrieve(Long userId, Long documentId, String question) {
        List<Double> q = embeddingService.embed(question);
        return chunkRepository.findByUserIdAndUserDocumentIdOrderByChunkIndexAsc(userId, documentId).stream()
                .map(chunk -> new RetrievedChunk(chunk, embeddingService.cosine(q, embeddingService.fromJson(chunk.getEmbedding()))))
                .filter(item -> item.similarity() >= threshold)
                .sorted(Comparator.comparingDouble(RetrievedChunk::similarity).reversed())
                .limit(Math.max(1, topK))
                .toList();
    }

    public record RetrievedChunk(DocumentChunk chunk, double similarity) {}
}
