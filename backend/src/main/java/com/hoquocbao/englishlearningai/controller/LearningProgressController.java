package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.dto.HistoryRequest;
import com.hoquocbao.englishlearningai.dto.ProgressUpdateRequest;
import com.hoquocbao.englishlearningai.entity.LearningHistory;
import com.hoquocbao.englishlearningai.entity.LearningStatistic;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.entity.UserLessonProgress;
import com.hoquocbao.englishlearningai.service.LearningProgressService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/learning")
@RequiredArgsConstructor
public class LearningProgressController {
    private final LearningProgressService service;

    @PostMapping("/histories")
    public ApiResponse<LearningHistory> save(@RequestBody HistoryRequest request, Authentication auth) {
        return ApiResponse.ok("Đã lưu lịch sử học", service.saveHistory(current(auth), request));
    }

    @GetMapping("/histories/{userId}")
    public ApiResponse<List<LearningHistory>> histories(@PathVariable Long userId, Authentication auth) {
        requireSelfOrAdmin(userId, auth);
        return ApiResponse.ok(service.histories(userId));
    }

    @GetMapping("/statistics/{userId}")
    public ApiResponse<List<LearningStatistic>> stats(@PathVariable Long userId,
                                                       @RequestParam(defaultValue = "week") String range,
                                                       Authentication auth) {
        requireSelfOrAdmin(userId, auth);
        return ApiResponse.ok(service.statistics(userId, range));
    }

    @GetMapping("/progress")
    public ApiResponse<List<UserLessonProgress>> progress(Authentication auth) {
        return ApiResponse.ok(service.lessonProgress(current(auth)));
    }

    @PutMapping("/lessons/{lessonId}/progress")
    public ApiResponse<UserLessonProgress> update(@PathVariable Long lessonId,
                                                   @RequestBody ProgressUpdateRequest request,
                                                   Authentication auth) {
        return ApiResponse.ok("Đã lưu tiến độ", service.updateLessonProgress(
                current(auth), lessonId, request.getProgressPercent(), request.getScore(), request.getLastSectionId()));
    }

    private void requireSelfOrAdmin(Long requestedUserId, Authentication auth) {
        User user = current(auth);
        boolean admin = user.getRole() != null && "ADMIN".equalsIgnoreCase(user.getRole().getName());
        if (!admin && !user.getId().equals(requestedUserId)) {
            throw new IllegalArgumentException("Bạn không có quyền xem dữ liệu học tập của người dùng khác");
        }
    }

    private User current(Authentication auth) {
        if (auth == null || !(auth.getPrincipal() instanceof User user)) {
            throw new IllegalArgumentException("Bạn cần đăng nhập");
        }
        return user;
    }
}
