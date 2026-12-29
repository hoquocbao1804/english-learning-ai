package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.service.NotificationService;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/admin/notifications")
@RequiredArgsConstructor
public class AdminNotificationController {
    private final NotificationService notificationService;

    @PostMapping
    public ApiResponse<NotificationService.NotificationView> sendToUser(@RequestBody SendNotificationRequest request) {
        if (request.getUserId() == null) throw new IllegalArgumentException("userId không được để trống");
        return ApiResponse.ok("Đã gửi thông báo", notificationService.createForUserId(
                request.getUserId(), request.getTitle(), request.getMessage()));
    }

    @PostMapping("/broadcast")
    public ApiResponse<Map<String, Integer>> broadcast(@RequestBody SendNotificationRequest request) {
        int sent = notificationService.broadcast(request.getTitle(), request.getMessage());
        return ApiResponse.ok("Đã gửi thông báo tới người dùng đang hoạt động", Map.of("sent", sent));
    }

    @Data
    public static class SendNotificationRequest {
        private Long userId;
        private String title;
        private String message;
    }
}
