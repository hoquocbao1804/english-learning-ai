package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/admin/dashboard")
@RequiredArgsConstructor
public class AdminDashboardController {
    private final UserRepository userRepository;
    private final LessonRepository lessonRepository;
    private final UserDocumentRepository userDocumentRepository;
    private final SystemDocumentRepository systemDocumentRepository;
    private final CustomerReviewRepository customerReviewRepository;
    private final ExerciseResultRepository exerciseResultRepository;

    @GetMapping
    public ApiResponse<Map<String, Object>> dashboard() {
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("totalUsers", userRepository.count());
        data.put("totalLessons", lessonRepository.count());
        data.put("totalDocuments", userDocumentRepository.count() + systemDocumentRepository.count());
        data.put("totalReviews", customerReviewRepository.count());
        data.put("totalExerciseResults", exerciseResultRepository.count());
        return ApiResponse.ok(data);
    }
}
