package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.placement.PlacementSubmitRequest;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.service.PlacementTestService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/placement-test")
@CrossOrigin(origins = "*")
@RequiredArgsConstructor
public class PlacementTestController {
    private final PlacementTestService placementTestService;

    @GetMapping("/questions")
    public Map<String, Object> questions() {
        return placementTestService.getActiveQuestions();
    }

    @PostMapping("/evaluate")
    public Map<String, Object> evaluate(@RequestBody PlacementSubmitRequest request) {
        return placementTestService.evaluate(request).toMap();
    }

    @PostMapping("/complete")
    public Map<String, Object> complete(Authentication authentication, @RequestBody PlacementSubmitRequest request) {
        if (authentication == null || !(authentication.getPrincipal() instanceof User user)) {
            throw new IllegalArgumentException("Bạn chưa đăng nhập");
        }
        var result = placementTestService.complete(user, request);
        Map<String, Object> response = new LinkedHashMap<>(result.toMap());
        response.put("completed", true);
        return response;
    }
}
