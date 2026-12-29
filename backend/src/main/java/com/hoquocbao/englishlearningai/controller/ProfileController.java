package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.dto.ChangePasswordRequest;
import com.hoquocbao.englishlearningai.dto.LearningLevelRequest;
import com.hoquocbao.englishlearningai.dto.ProfileResponse;
import com.hoquocbao.englishlearningai.dto.ProfileUpdateRequest;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.repository.UserRepository;
import com.hoquocbao.englishlearningai.service.AuthService;
import com.hoquocbao.englishlearningai.service.AvatarService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.time.LocalDateTime;
import java.util.Map;

@RestController
@RequestMapping("/api/profile")
@RequiredArgsConstructor
public class ProfileController {
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthService authService;
    private final AvatarService avatarService;

    @GetMapping("/me")
    public ApiResponse<ProfileResponse> me(Authentication auth) {
        return ApiResponse.ok(ProfileResponse.from(current(auth)));
    }

    @PutMapping("/me")
    public ApiResponse<ProfileResponse> update(Authentication auth, @RequestBody ProfileUpdateRequest input) {
        User user = current(auth);
        if (input.getFullName() == null || input.getFullName().isBlank()) {
            throw new IllegalArgumentException("Họ tên không được để trống");
        }
        user.setFullName(input.getFullName().trim());
        user.setPhone(input.getPhone());
        // Lưu ý: avatarUrl không còn được cập nhật ở endpoint này nữa.
        // Ảnh đại diện được quản lý riêng qua POST /api/profile/avatar (AvatarService),
        // để tránh việc lưu hồ sơ (tên/SĐT) vô tình xoá mất ảnh vừa upload.
        user.setUpdatedAt(LocalDateTime.now());
        return ApiResponse.ok("Cập nhật hồ sơ thành công", ProfileResponse.from(userRepository.save(user)));
    }

    /**
     * Upload ảnh đại diện trực tiếp từ máy người dùng (thay vì dán URL).
     * Ảnh được lưu trên server và trả về đường dẫn để hiển thị ngay, đồng thời
     * cập nhật avatarUrl của user luôn (không cần gọi thêm PUT /me).
     */
    @PostMapping(value = "/avatar", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ApiResponse<ProfileResponse> uploadAvatar(Authentication auth, @RequestParam("file") MultipartFile file) throws IOException {
        User user = current(auth);
        String avatarUrl = avatarService.storeAvatar(file, user);
        user.setAvatarUrl(avatarUrl);
        user.setUpdatedAt(LocalDateTime.now());
        User saved = userRepository.save(user);
        return ApiResponse.ok("Cập nhật ảnh đại diện thành công", ProfileResponse.from(saved));
    }

    /** Phục vụ công khai ảnh đại diện đã upload, để trình duyệt hiển thị được qua <img src="...">. */
    @GetMapping("/avatar/{fileName}")
    public ResponseEntity<org.springframework.core.io.Resource> getAvatar(@PathVariable String fileName) throws IOException {
        AvatarService.LoadedAvatar avatar = avatarService.load(fileName);
        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(avatar.contentType()))
                .header(HttpHeaders.CACHE_CONTROL, "public, max-age=86400")
                .body(avatar.resource());
    }

    @PutMapping("/learning-level")
    public ApiResponse<Map<String, Object>> updateLearningLevel(Authentication auth, @RequestBody LearningLevelRequest request) {
        User user = current(auth);
        String requested = request == null ? null : request.getLearningLevel();
        if (requested == null || requested.isBlank()) {
            throw new IllegalArgumentException("learningLevel không được để trống");
        }
        String normalized = authService.normalizeLevel(requested, null);
        if (!"BEGINNER".equalsIgnoreCase(requested) && !"RECOGNITION".equalsIgnoreCase(requested)) {
            throw new IllegalArgumentException("learningLevel chỉ chấp nhận BEGINNER hoặc RECOGNITION");
        }
        authService.recordLearningLevel(user, normalized, "DIRECT_CHOICE", null);
        return ApiResponse.ok("Đã cập nhật trình độ", Map.of(
                "learningLevel", normalized,
                "completed", true
        ));
    }

    @PutMapping("/password")
    public ApiResponse<?> changePassword(Authentication auth, @RequestBody ChangePasswordRequest request) {
        User user = current(auth);
        if (user.getPassword() == null || user.getPassword().isBlank()) {
            throw new IllegalArgumentException("Tài khoản OAuth chưa có mật khẩu LOCAL");
        }
        if (!passwordEncoder.matches(request.getOldPassword(), user.getPassword())) {
            throw new IllegalArgumentException("Mật khẩu cũ không đúng");
        }
        if (request.getNewPassword() == null || request.getNewPassword().length() < 8) {
            throw new IllegalArgumentException("Mật khẩu mới phải có ít nhất 8 ký tự");
        }
        user.setPassword(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);
        return ApiResponse.ok("Đổi mật khẩu thành công", null);
    }

    private User current(Authentication auth) {
        if (auth == null || !(auth.getPrincipal() instanceof User)) {
            throw new IllegalArgumentException("Bạn chưa đăng nhập");
        }
        return (User) auth.getPrincipal();
    }
}
