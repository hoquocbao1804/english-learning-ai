package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.dto.admin.AdminUserResponse;
import com.hoquocbao.englishlearningai.dto.admin.AdminUserUpdateRequest;
import com.hoquocbao.englishlearningai.entity.Role;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.repository.RoleRepository;
import com.hoquocbao.englishlearningai.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Locale;

@RestController
@RequestMapping("/api/admin/users")
@RequiredArgsConstructor
public class UserAdminController {
    private static final List<String> USER_STATUSES = List.of("ACTIVE", "LOCKED");
    private static final List<String> LEVELS = List.of("BEGINNER", "RECOGNITION");
    private static final List<String> ROLES = List.of("USER", "ADMIN");

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;

    @GetMapping
    public ApiResponse<List<AdminUserResponse>> all(
            @RequestParam(required = false) String q,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String role,
            @RequestParam(required = false) String learningLevel) {

        String query = normalizeText(q);
        String normalizedStatus = normalizeOptional(status);
        String normalizedRole = normalizeOptional(role);
        String normalizedLevel = normalizeOptional(learningLevel);

        List<AdminUserResponse> data = userRepository.findAll().stream()
                .filter(user -> query == null || contains(user.getFullName(), query) || contains(user.getEmail(), query))
                .filter(user -> normalizedStatus == null || normalizedStatus.equalsIgnoreCase(user.getStatus()))
                .filter(user -> normalizedRole == null || (user.getRole() != null && normalizedRole.equalsIgnoreCase(user.getRole().getName())))
                .filter(user -> normalizedLevel == null || normalizedLevel.equalsIgnoreCase(user.getLearningLevel()))
                .sorted((a, b) -> {
                    boolean aAdmin = a.getRole() != null && "ADMIN".equalsIgnoreCase(a.getRole().getName());
                    boolean bAdmin = b.getRole() != null && "ADMIN".equalsIgnoreCase(b.getRole().getName());
                    if (aAdmin != bAdmin) return aAdmin ? -1 : 1;
                    LocalDateTime da = a.getCreatedAt();
                    LocalDateTime db = b.getCreatedAt();
                    if (da == null && db == null) return Long.compare(a.getId(), b.getId());
                    if (da == null) return 1;
                    if (db == null) return -1;
                    int dateCompare = db.compareTo(da);
                    return dateCompare != 0 ? dateCompare : Long.compare(a.getId(), b.getId());
                })
                .map(AdminUserResponse::from)
                .toList();
        return ApiResponse.ok(data);
    }

    @GetMapping("/{id}")
    public ApiResponse<AdminUserResponse> one(@PathVariable Long id) {
        return ApiResponse.ok(AdminUserResponse.from(findUser(id)));
    }

    @PutMapping("/{id}")
    public ApiResponse<AdminUserResponse> update(@PathVariable Long id, @RequestBody AdminUserUpdateRequest input) {
        User user = findUser(id);

        if (input.getFullName() != null) {
            String value = input.getFullName().trim();
            if (value.isEmpty()) throw new IllegalArgumentException("Họ tên không được để trống");
            user.setFullName(value);
        }
        if (input.getPhone() != null) user.setPhone(normalizeText(input.getPhone()));
        if (input.getLearningLevel() != null) user.setLearningLevel(requireAllowed(input.getLearningLevel(), LEVELS, "learningLevel"));
        if (input.getStatus() != null) user.setStatus(requireAllowed(input.getStatus(), USER_STATUSES, "status"));
        if (input.getRole() != null) {
            String roleName = requireAllowed(input.getRole(), ROLES, "role");
            Role resolved = roleRepository.findByName(roleName)
                    .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy role " + roleName));
            user.setRole(resolved);
        }
        user.setUpdatedAt(LocalDateTime.now());
        return ApiResponse.ok("Cập nhật người dùng thành công", AdminUserResponse.from(userRepository.save(user)));
    }


    @DeleteMapping("/{id}")
    public ApiResponse<Void> delete(@PathVariable Long id) {
        User user = findUser(id);
        if (user.getRole() != null && "ADMIN".equalsIgnoreCase(user.getRole().getName())) {
            throw new IllegalArgumentException("Không xóa trực tiếp tài khoản ADMIN. Hãy đổi role hoặc khóa tài khoản trước.");
        }
        userRepository.delete(user);
        return ApiResponse.ok("Xóa tài khoản thành công", null);
    }

    private User findUser(Long id) {
        return userRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy user"));
    }

    private String requireAllowed(String value, List<String> allowed, String field) {
        String normalized = value == null ? null : value.trim().toUpperCase(Locale.ROOT);
        if (normalized == null || !allowed.contains(normalized)) {
            throw new IllegalArgumentException(field + " không hợp lệ. Giá trị hợp lệ: " + String.join(", ", allowed));
        }
        return normalized;
    }

    private String normalizeOptional(String value) {
        String text = normalizeText(value);
        return text == null || "ALL".equalsIgnoreCase(text) || "TẤT CẢ".equalsIgnoreCase(text) ? null : text.toUpperCase(Locale.ROOT);
    }

    private String normalizeText(String value) {
        if (value == null) return null;
        String text = value.trim();
        return text.isEmpty() ? null : text;
    }

    private boolean contains(String value, String query) {
        return value != null && value.toLowerCase(Locale.ROOT).contains(query.toLowerCase(Locale.ROOT));
    }
}
