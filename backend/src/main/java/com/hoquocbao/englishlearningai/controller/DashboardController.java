package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.dto.DashboardResponse;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.service.DashboardService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/dashboard")
@RequiredArgsConstructor
public class DashboardController {
    private final DashboardService dashboardService;

    @GetMapping("/me")
    public ApiResponse<DashboardResponse> me(
            Authentication authentication,
            @RequestParam(defaultValue = "week") String range) {
        return ApiResponse.ok(dashboardService.getDashboard(currentUser(authentication), range));
    }

    private User currentUser(Authentication authentication) {
        if (authentication == null || !(authentication.getPrincipal() instanceof User user)) {
            throw new IllegalArgumentException("Bạn cần đăng nhập");
        }
        return user;
    }
}
