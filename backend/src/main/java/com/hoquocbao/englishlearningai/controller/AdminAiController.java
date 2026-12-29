package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.repository.AiChatHistoryRepository;
import com.hoquocbao.englishlearningai.repository.DocumentChunkRepository;
import com.hoquocbao.englishlearningai.repository.SystemDocumentRepository;
import com.hoquocbao.englishlearningai.repository.UserDocumentRepository;
import com.hoquocbao.englishlearningai.service.AdminAiSettingsService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;
import java.time.LocalDate;
import java.util.*;

@RestController
@RequestMapping("/api/admin/ai")
@RequiredArgsConstructor
public class AdminAiController {
    private final AdminAiSettingsService settings;
    private final AiChatHistoryRepository aiChatHistoryRepository;
    private final SystemDocumentRepository systemDocumentRepository;
    private final UserDocumentRepository userDocumentRepository;
    private final DocumentChunkRepository documentChunkRepository;

    @GetMapping
    public ApiResponse<Map<String,Object>> status() {
        Map<String,Object> out = new LinkedHashMap<>();
        out.put("activeModel", settings.activeModel());
        out.put("models", List.of(
                Map.of("name", settings.activeModel(), "status", "ACTIVE", "selected", true),
                Map.of("name", "qwen2.5:3b", "status", "AVAILABLE", "selected", "qwen2.5:3b".equals(settings.activeModel()))
        ));
        out.put("behaviors", settings.behaviors());
        out.put("queriesToday", aiChatHistoryRepository.countByCreatedAtAfter(LocalDate.now().atStartOfDay()));
        out.put("processedDocuments", systemDocumentRepository.count() + userDocumentRepository.count());
        out.put("vectorChunks", documentChunkRepository.count());
        return ApiResponse.ok(out);
    }

    @PutMapping("/model")
    public ApiResponse<Map<String,Object>> model(@RequestBody Map<String,Object> body) {
        settings.setActiveModel(String.valueOf(body.getOrDefault("model", "")));
        return status();
    }

    @PutMapping("/behavior")
    public ApiResponse<Map<String,Object>> behavior(@RequestBody Map<String,Object> body) {
        String key = String.valueOf(body.getOrDefault("key", ""));
        boolean enabled = Boolean.parseBoolean(String.valueOf(body.getOrDefault("enabled", false)));
        settings.setBehavior(key, enabled);
        return status();
    }
}
