package com.hoquocbao.englishlearningai.service;

import com.hoquocbao.englishlearningai.dto.AuthResponse;
import com.hoquocbao.englishlearningai.dto.request.LoginRequest;
import com.hoquocbao.englishlearningai.dto.request.RegisterRequest;
import com.hoquocbao.englishlearningai.entity.LearningLevelGroup;
import com.hoquocbao.englishlearningai.entity.Role;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.entity.UserLevelGroup;
import com.hoquocbao.englishlearningai.repository.LearningLevelGroupRepository;
import com.hoquocbao.englishlearningai.repository.RoleRepository;
import com.hoquocbao.englishlearningai.repository.UserLevelGroupRepository;
import com.hoquocbao.englishlearningai.repository.UserRepository;
import com.hoquocbao.englishlearningai.security.GoogleIdTokenVerifier;
import com.hoquocbao.englishlearningai.security.JwtService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class AuthService {
    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final GoogleIdTokenVerifier googleIdTokenVerifier;
    private final LearningLevelGroupRepository levelGroupRepository;
    private final UserLevelGroupRepository userLevelGroupRepository;

    public AuthResponse register(RegisterRequest request) {
        if (request.getEmail() == null || request.getEmail().isBlank()) return fail("Email không được để trống");
        if (request.getPassword() == null || request.getPassword().length() < 8) return fail("Mật khẩu phải có ít nhất 8 ký tự");

        String email = request.getEmail().trim().toLowerCase();
        String fullName = request.getFullName();
        if (fullName == null || fullName.isBlank()) {
            fullName = email.substring(0, email.indexOf('@') > 0 ? email.indexOf('@') : email.length());
        }

        if (userRepository.existsByEmail(email)) return fail("Email đã được sử dụng");

        Role role = roleRepository.findByName("USER")
                .orElseThrow(() -> new RuntimeException("Không tìm thấy role USER. Hãy seed bảng roles trước khi đăng ký."));

        String levelSource = "PLACEMENT_TEST".equalsIgnoreCase(request.getLevelSource()) ? "PLACEMENT_TEST" : "DIRECT_CHOICE";
        boolean pendingPlacementTest = "PLACEMENT_TEST".equals(levelSource);
        // For placement registration, do not trust a client-side score to assign the level.
        // The authenticated /api/placement-test/complete call persists test_results first,
        // then updates users.learning_level and user_level_groups in one server-side flow.
        String level = pendingPlacementTest ? null : normalizeLevel(request.getLevel(), null);

        User user = User.builder()
                .fullName(fullName.trim())
                .email(email)
                .password(passwordEncoder.encode(request.getPassword()))
                .provider("LOCAL")
                .role(role)
                .learningLevel(level)
                .levelSource(pendingPlacementTest ? null : levelSource)
                .placementScore(null)
                .status("ACTIVE")
                .createdAt(LocalDateTime.now())
                .updatedAt(LocalDateTime.now())
                .build();

        User savedUser = userRepository.save(user);
        if (!pendingPlacementTest) {
            saveUserLevelGroup(savedUser, level, levelSource, null);
        }
        return success("Đăng ký thành công", savedUser);
    }

    public AuthResponse login(LoginRequest request) {
        if (request.getEmail() == null || request.getPassword() == null) return fail("Email và mật khẩu không được để trống");
        User user = userRepository.findByEmail(request.getEmail().trim().toLowerCase()).orElse(null);
        if (user == null) return fail("Email hoặc mật khẩu không chính xác");
        if (!"ACTIVE".equalsIgnoreCase(user.getStatus())) return fail("Tài khoản đang bị khóa hoặc không hoạt động");
        if (!isValidPassword(request.getPassword(), user)) return fail("Email hoặc mật khẩu không chính xác");
        return success("Đăng nhập thành công", user);
    }

    public AuthResponse loginWithGoogle(String credential) {
        GoogleIdTokenVerifier.GoogleProfile profile;
        try {
            profile = googleIdTokenVerifier.verify(credential);
        } catch (IllegalArgumentException | IllegalStateException ex) {
            return fail(ex.getMessage());
        }

        User user = userRepository.findByProviderAndProviderId("GOOGLE", profile.sub()).orElse(null);
        if (user == null) {
            user = userRepository.findByEmail(profile.email()).orElse(null);
        }

        if (user == null) {
            Role role = roleRepository.findByName("USER")
                    .orElseThrow(() -> new RuntimeException("Không tìm thấy role USER. Hãy seed bảng roles trước khi đăng nhập Google."));
            String displayName = profile.name();
            if (displayName == null || displayName.isBlank()) {
                int at = profile.email().indexOf('@');
                displayName = at > 0 ? profile.email().substring(0, at) : profile.email();
            }

            user = User.builder()
                    .fullName(displayName.trim())
                    .email(profile.email())
                    .password(null)
                    .avatarUrl(profile.picture())
                    .provider("GOOGLE")
                    .providerId(profile.sub())
                    .role(role)
                    .learningLevel(null)
                    .levelSource(null)
                    .placementScore(null)
                    .status("ACTIVE")
                    .createdAt(LocalDateTime.now())
                    .updatedAt(LocalDateTime.now())
                    .build();
            user = userRepository.save(user);
        } else {
            if (!"ACTIVE".equalsIgnoreCase(user.getStatus())) {
                return fail("Tài khoản đang bị khóa hoặc không hoạt động");
            }
            if ("GOOGLE".equalsIgnoreCase(user.getProvider())
                    && user.getProviderId() != null
                    && !user.getProviderId().isBlank()
                    && !user.getProviderId().equals(profile.sub())) {
                return fail("Tài khoản Google không khớp với tài khoản đã liên kết");
            }

            // The email/name/sub/picture below come only from the verified Google ID token.
            user.setProvider("GOOGLE");
            user.setProviderId(profile.sub());
            if ((user.getFullName() == null || user.getFullName().isBlank()) && profile.name() != null) {
                user.setFullName(profile.name().trim());
            }
            if (profile.picture() != null && !profile.picture().isBlank()) {
                user.setAvatarUrl(profile.picture());
            }
            user.setUpdatedAt(LocalDateTime.now());
            user = userRepository.save(user);
        }

        return success("Đăng nhập Google thành công", user);
    }

    public void recordLearningLevel(User user, String requestedLevel, String source, Integer score) {
        String level = normalizeLevel(requestedLevel, score);
        String levelSource = "PLACEMENT_TEST".equalsIgnoreCase(source) ? "PLACEMENT_TEST" : "DIRECT_CHOICE";
        user.setLearningLevel(level);
        user.setLevelSource(levelSource);
        user.setPlacementScore(score);
        user.setUpdatedAt(LocalDateTime.now());
        User saved = userRepository.save(user);
        saveUserLevelGroup(saved, level, levelSource, score);
    }

    public String normalizeLevel(String requestedLevel, Integer placementScore) {
        if (placementScore != null) return placementScore >= 12 ? "RECOGNITION" : "BEGINNER";
        if (requestedLevel == null || requestedLevel.isBlank()) return "BEGINNER";
        String level = requestedLevel.trim().toUpperCase();
        if ("RECOGNITION".equals(level) || "INTERMEDIATE".equals(level)
                || "ELEMENTARY".equals(level) || "NHAN_BIET".equals(level)) {
            return "RECOGNITION";
        }
        return "BEGINNER";
    }

    private boolean isValidPassword(String rawPassword, User user) {
        String storedPassword = user.getPassword();
        if (storedPassword == null || storedPassword.isBlank()) return false;

        boolean encoded = storedPassword.startsWith("$2a$") || storedPassword.startsWith("$2b$") || storedPassword.startsWith("$2y$");
        if (encoded) return passwordEncoder.matches(rawPassword, storedPassword);

        boolean matchedLegacyPlainText = rawPassword.equals(storedPassword);
        if (matchedLegacyPlainText) {
            user.setPassword(passwordEncoder.encode(rawPassword));
            user.setUpdatedAt(LocalDateTime.now());
            userRepository.save(user);
        }
        return matchedLegacyPlainText;
    }

    private AuthResponse success(String message, User user) {
        String level = user.getLearningLevel();
        return AuthResponse.builder()
                .success(true)
                .message(message)
                .token(jwtService.generateToken(user))
                .user(AuthResponse.UserInfo.builder()
                        .id(user.getId())
                        .fullName(user.getFullName())
                        .email(user.getEmail())
                        .role(user.getRole() != null ? user.getRole().getName() : "USER")
                        .learningLevel(level)
                        .build())
                .build();
    }

    private void saveUserLevelGroup(User user, String level, String levelSource, Integer placementScore) {
        LearningLevelGroup group = levelGroupRepository.findByCodeIgnoreCase(level)
                .orElseGet(() -> levelGroupRepository.save(LearningLevelGroup.builder()
                        .code(level)
                        .name("RECOGNITION".equals(level) ? "Cơ bản" : "Mới bắt đầu")
                        .description("Nhóm trình độ được gán bởi hệ thống EnglishAI")
                        .minScore("RECOGNITION".equals(level) ? 12 : 0)
                        .maxScore("RECOGNITION".equals(level) ? 20 : 11)
                        .createdAt(LocalDateTime.now())
                        .build()));
        UserLevelGroup assignment = userLevelGroupRepository.findByUserId(user.getId())
                .orElseGet(() -> UserLevelGroup.builder().user(user).build());
        assignment.setLevelGroup(group);
        assignment.setPlacementScore(placementScore);
        assignment.setLevelSource(levelSource);
        assignment.setAssignedAt(LocalDateTime.now());
        userLevelGroupRepository.save(assignment);
    }

    private AuthResponse fail(String message) {
        return AuthResponse.builder().success(false).message(message).build();
    }
}
