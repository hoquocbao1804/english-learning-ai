package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.entity.Exercise;
import com.hoquocbao.englishlearningai.repository.ExerciseRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Comparator;
import java.util.List;

@RestController
@RequestMapping("/api/admin/exercises")
@RequiredArgsConstructor
public class AdminExerciseController {
    private final ExerciseRepository exerciseRepository;

    @GetMapping
    public ApiResponse<List<Exercise>> all(@RequestParam(required = false) Long lessonId) {
        List<Exercise> data = exerciseRepository.findAll().stream()
                .filter(x -> lessonId == null || (x.getLesson() != null && lessonId.equals(x.getLesson().getId())))
                .sorted(Comparator.comparing((Exercise x) -> x.getSortOrder() == null ? 0 : x.getSortOrder())
                        .thenComparing(Exercise::getId))
                .toList();
        return ApiResponse.ok(data);
    }
}
