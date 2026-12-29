package com.hoquocbao.englishlearningai.service;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.dto.request.ForgotPasswordRequest;
import com.hoquocbao.englishlearningai.dto.request.ResetPasswordRequest;
import com.hoquocbao.englishlearningai.dto.request.VerifyResetCodeRequest;
import com.hoquocbao.englishlearningai.entity.PasswordResetToken;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.repository.PasswordResetTokenRepository;
import com.hoquocbao.englishlearningai.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.HexFormat;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class PasswordResetService {

    private static final int OTP_EXPIRY_MINUTES = 10;
    private static final int OTP_RESEND_COOLDOWN_SECONDS = 60;
    private static final int MAX_VERIFY_ATTEMPTS = 5;
    private static final int MIN_PASSWORD_LENGTH = 8;
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

    private final UserRepository userRepository;
    private final PasswordResetTokenRepository tokenRepository;
    private final PasswordEncoder passwordEncoder;
    private final EmailService emailService;

    @Transactional
    public ApiResponse<Map<String, Object>> requestReset(ForgotPasswordRequest request) {
        String email = normalizeEmail(request == null ? null : request.getEmail());
        Map<String, Object> data = responseMetadata();

        // Do not disclose whether an email exists in the system.
        User user = userRepository.findByEmail(email).orElse(null);
        if (user == null) {
            return new ApiResponse<>(true,
                    "Nếu email tồn tại trong hệ thống, mã OTP đã được gửi.", data);
        }

        LocalDateTime now = LocalDateTime.now();
        tokenRepository.findTopByUserIdOrderByCreatedAtDesc(user.getId()).ifPresent(latest -> {
            if (latest.getCreatedAt() != null) {
                long elapsed = Duration.between(latest.getCreatedAt(), now).getSeconds();
                if (elapsed >= 0 && elapsed < OTP_RESEND_COOLDOWN_SECONDS) {
                    long wait = OTP_RESEND_COOLDOWN_SECONDS - elapsed;
                    throw new IllegalStateException("Vui lòng chờ " + wait + " giây trước khi gửi lại mã OTP.");
                }
            }
        });

        invalidateOldTokens(user.getId());

        String otp = generateUniqueOtp();
        String otpHash = hashOtp(otp);
        tokenRepository.save(PasswordResetToken.builder()
                .user(user)
                .token(otpHash)
                .expiredAt(now.plusMinutes(OTP_EXPIRY_MINUTES))
                .used(false)
                .attemptCount(0)
                .createdAt(now)
                .build());

        boolean emailSent = emailService.sendPasswordResetOtp(email, otp);
        if (!emailSent) {
            // Throwing here rolls back token creation as well.
            throw new IllegalStateException("Không thể gửi email OTP. Vui lòng kiểm tra cấu hình SMTP và thử lại.");
        }

        return new ApiResponse<>(true, "Mã OTP đã được gửi đến email của bạn.", data);
    }

    @Transactional(noRollbackFor = IllegalArgumentException.class)
    public ApiResponse<Map<String, Object>> verifyCode(VerifyResetCodeRequest request) {
        String email = normalizeEmail(request == null ? null : request.getEmail());
        String code = normalizeCode(request == null ? null : request.getCode());
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new IllegalArgumentException("Mã OTP không đúng hoặc đã hết hiệu lực"));

        getValidToken(user, code);
        return new ApiResponse<>(true, "Mã OTP hợp lệ", Map.of("verified", true));
    }

    @Transactional(noRollbackFor = IllegalArgumentException.class)
    public ApiResponse<Void> resetPassword(ResetPasswordRequest request) {
        String email = normalizeEmail(request == null ? null : request.getEmail());
        String code = normalizeCode(request == null ? null : request.getCode());
        String newPassword = request == null ? null : request.getNewPassword();

        if (newPassword == null || newPassword.length() < MIN_PASSWORD_LENGTH) {
            throw new IllegalArgumentException("Mật khẩu mới phải có ít nhất " + MIN_PASSWORD_LENGTH + " ký tự");
        }

        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new IllegalArgumentException("Mã OTP không đúng hoặc đã hết hiệu lực"));
        PasswordResetToken token = getValidToken(user, code);

        user.setPassword(passwordEncoder.encode(newPassword));
        user.setUpdatedAt(LocalDateTime.now());
        userRepository.save(user);

        token.setUsed(true);
        tokenRepository.save(token);
        invalidateOldTokens(user.getId());

        return new ApiResponse<>(true, "Đặt lại mật khẩu thành công", null);
    }

    private PasswordResetToken getValidToken(User user, String rawCode) {
        PasswordResetToken token = tokenRepository.findTopByUserIdAndUsedFalseOrderByCreatedAtDesc(user.getId())
                .orElseThrow(() -> new IllegalArgumentException("Mã OTP không đúng hoặc đã hết hiệu lực"));

        if (token.isExpired()) {
            token.setUsed(true);
            tokenRepository.save(token);
            throw new IllegalArgumentException("Mã OTP đã hết hạn. Vui lòng yêu cầu mã mới");
        }

        int attempts = token.getAttemptCount() == null ? 0 : token.getAttemptCount();
        if (attempts >= MAX_VERIFY_ATTEMPTS) {
            token.setUsed(true);
            tokenRepository.save(token);
            throw new IllegalArgumentException("Bạn đã nhập sai OTP quá nhiều lần. Vui lòng yêu cầu mã mới");
        }

        if (!MessageDigest.isEqual(
                token.getToken().getBytes(StandardCharsets.UTF_8),
                hashOtp(rawCode).getBytes(StandardCharsets.UTF_8))) {
            attempts++;
            token.setAttemptCount(attempts);
            if (attempts >= MAX_VERIFY_ATTEMPTS) {
                token.setUsed(true);
            }
            tokenRepository.save(token);
            int remaining = Math.max(0, MAX_VERIFY_ATTEMPTS - attempts);
            if (remaining == 0) {
                throw new IllegalArgumentException("Bạn đã nhập sai OTP 5 lần. Mã đã bị vô hiệu, vui lòng yêu cầu mã mới");
            }
            throw new IllegalArgumentException("Mã OTP không đúng. Bạn còn " + remaining + " lần thử");
        }
        return token;
    }

    private void invalidateOldTokens(Long userId) {
        List<PasswordResetToken> activeTokens = tokenRepository.findAllByUserIdAndUsedFalse(userId);
        if (activeTokens.isEmpty()) return;
        activeTokens.forEach(token -> token.setUsed(true));
        tokenRepository.saveAll(activeTokens);
    }

    private String generateUniqueOtp() {
        for (int attempt = 0; attempt < 20; attempt++) {
            String otp = String.format("%06d", SECURE_RANDOM.nextInt(1_000_000));
            if (!tokenRepository.existsByToken(hashOtp(otp))) return otp;
        }
        throw new IllegalStateException("Không thể tạo mã OTP. Vui lòng thử lại");
    }

    private String hashOtp(String otp) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            return HexFormat.of().formatHex(digest.digest(otp.getBytes(StandardCharsets.UTF_8)));
        } catch (NoSuchAlgorithmException ex) {
            throw new IllegalStateException("Không thể khởi tạo bộ băm OTP", ex);
        }
    }

    private Map<String, Object> responseMetadata() {
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("expiresInMinutes", OTP_EXPIRY_MINUTES);
        data.put("resendAfterSeconds", OTP_RESEND_COOLDOWN_SECONDS);
        data.put("maxVerifyAttempts", MAX_VERIFY_ATTEMPTS);
        return data;
    }

    private String normalizeEmail(String email) {
        if (email == null || email.isBlank()) {
            throw new IllegalArgumentException("Email không được để trống");
        }
        String normalized = email.trim().toLowerCase();
        if (!normalized.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
            throw new IllegalArgumentException("Email không hợp lệ");
        }
        return normalized;
    }

    private String normalizeCode(String code) {
        if (code == null || !code.trim().matches("\\d{6}")) {
            throw new IllegalArgumentException("Mã OTP phải gồm đúng 6 chữ số");
        }
        return code.trim();
    }
}
