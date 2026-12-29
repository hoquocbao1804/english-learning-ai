package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.entity.Dictionary;
import com.hoquocbao.englishlearningai.repository.DictionaryRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/dictionary")
@RequiredArgsConstructor
public class DictionaryController {
    private final DictionaryRepository dictionaryRepository;

    @GetMapping
    public ApiResponse<List<Dictionary>> all(@RequestParam(required = false) String q) {
        if (q != null && !q.trim().isEmpty()) {
            return ApiResponse.ok(dictionaryRepository.findByWordContainingIgnoreCase(q.trim()));
        }

        return ApiResponse.ok(dictionaryRepository.findAll());
    }

    @GetMapping("/{id}")
    public ApiResponse<Dictionary> one(@PathVariable Long id) {
        return ApiResponse.ok(
                dictionaryRepository.findById(id)
                        .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy từ trong dictionary"))
        );
    }
}