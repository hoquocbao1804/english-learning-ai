package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.service.NotificationService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/notifications")
@RequiredArgsConstructor
public class NotificationController {
    private final NotificationService notificationService;

    @GetMapping
    public ApiResponse<List<NotificationService.NotificationView>> list(
            Authentication authentication,
            @RequestParam(defaultValue = "false") boolean unreadOnly) {
        return ApiResponse.ok(notificationService.list(currentUser(authentication), unreadOnly));
    }

    @GetMapping("/unread-count")
    public ApiResponse<Map<String, Long>> unreadCount(Authentication authentication) {
        return ApiResponse.ok(Map.of("count", notificationService.unreadCount(currentUser(authentication))));
    }

    @PutMapping("/{id}/read")
    public ApiResponse<NotificationService.NotificationView> markRead(Authentication authentication, @PathVariable Long id) {
        return ApiResponse.ok("Đã đánh dấu đã đọc", notificationService.markRead(currentUser(authentication), id));
    }

    @PutMapping("/read-all")
    public ApiResponse<Map<String, Integer>> markAllRead(Authentication authentication) {
        int updated = notificationService.markAllRead(currentUser(authentication));
        return ApiResponse.ok("Đã đánh dấu tất cả thông báo là đã đọc", Map.of("updated", updated));
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> delete(Authentication authentication, @PathVariable Long id) {
        notificationService.delete(currentUser(authentication), id);
        return ApiResponse.ok("Đã xóa thông báo", null);
    }

    private User currentUser(Authentication authentication) {
        if (authentication == null || !(authentication.getPrincipal() instanceof User user)) {
            throw new IllegalArgumentException("Bạn chưa đăng nhập");
        }
        return user;
    }
}
