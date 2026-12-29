package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.AiChatRequest;
import com.hoquocbao.englishlearningai.dto.AiChatResponse;
import com.hoquocbao.englishlearningai.dto.AiChatHistoryResponse;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.service.AiLearningService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.Instant;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api")
@RequiredArgsConstructor
public class ApiController {
    private final AiLearningService aiLearningService;

    @GetMapping("/health")
    public Map<String, Object> health() {
        return Map.of(
                "success", true,
                "ok", true,
                "service", "EnglishAI Backend",
                "message", "Backend is running",
                "time", Instant.now().toString()
        );
    }

    @PostMapping("/chat")
    public AiChatResponse chat(@RequestBody AiChatRequest request, Authentication authentication) {
        return aiLearningService.chat(currentUser(authentication), request);
    }

    @GetMapping("/chat/history")
    public List<AiChatHistoryResponse> chatHistory(@RequestParam(required = false) String sessionId,
                                                   Authentication authentication) {
        User user = currentUser(authentication);
        return sessionId == null
                ? aiLearningService.recentHistory(user)
                : aiLearningService.historyBySession(user, sessionId);
    }

    private User currentUser(Authentication authentication) {
        if (authentication == null || !(authentication.getPrincipal() instanceof User user)) {
            throw new IllegalArgumentException("Bạn cần đăng nhập.");
        }
        return user;
    }
}
