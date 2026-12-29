package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.AuthResponse;
import com.hoquocbao.englishlearningai.dto.request.ForgotPasswordRequest;
import com.hoquocbao.englishlearningai.dto.request.GoogleLoginRequest;
import com.hoquocbao.englishlearningai.dto.request.LoginRequest;
import com.hoquocbao.englishlearningai.dto.request.RegisterRequest;
import com.hoquocbao.englishlearningai.dto.request.ResetPasswordRequest;
import com.hoquocbao.englishlearningai.dto.request.VerifyResetCodeRequest;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.service.AuthService;
import com.hoquocbao.englishlearningai.service.PasswordResetService;
import com.hoquocbao.englishlearningai.security.GoogleIdTokenVerifier;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class AuthController {

    private final AuthService authService;
    private final PasswordResetService passwordResetService;
    private final GoogleIdTokenVerifier googleIdTokenVerifier;

    @PostMapping("/register")
    public AuthResponse register(@Valid @RequestBody RegisterRequest request) {
        return authService.register(request);
    }

    @PostMapping("/login")
    public AuthResponse login(@RequestBody LoginRequest request) {
        return authService.login(request);
    }

    @PostMapping("/google")
    public AuthResponse google(@RequestBody GoogleLoginRequest request) {
        return authService.loginWithGoogle(request == null ? null : request.getCredential());
    }

    @GetMapping("/google/client-id")
    public Map<String, String> googleClientId() {
        return Map.of("clientId", googleIdTokenVerifier.getClientId());
    }


    @PostMapping("/forgot-password")
    public Object forgotPassword(@RequestBody ForgotPasswordRequest request) {
        return passwordResetService.requestReset(request);
    }

    @PostMapping("/verify-reset-code")
    public Object verifyResetCode(@RequestBody VerifyResetCodeRequest request) {
        return passwordResetService.verifyCode(request);
    }

    @PostMapping("/reset-password")
    public Object resetPassword(@RequestBody ResetPasswordRequest request) {
        return passwordResetService.resetPassword(request);
    }

    @GetMapping("/onboarding-status")
    public Map<String, Object> onboardingStatus(Authentication authentication) {
        if (authentication == null || !(authentication.getPrincipal() instanceof User user)) {
            throw new IllegalArgumentException("Bạn chưa đăng nhập");
        }
        String level = user.getLearningLevel();
        return Map.of(
                "completed", level != null && !level.isBlank(),
                "learningLevel", level == null ? "" : level
        );
    }
}
