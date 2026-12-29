package com.hoquocbao.englishlearningai.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
@Slf4j
public class EmailService {

    private final JavaMailSender mailSender;

    @Value("${spring.mail.username:}")
    private String mailUsername;

    @Value("${spring.mail.password:}")
    private String mailPassword;

    /**
     * Sends the password-reset OTP only when SMTP credentials are configured.
     * Returning false means delivery did not happen; callers must not report success
     * and must never expose the OTP as a fallback.
     */
    public boolean sendPasswordResetOtp(String email, String otp) {
        if (!isSmtpConfigured()) {
            log.warn("SMTP is not configured. Skipping password reset email for: {}. " +
                    "Please set MAIL_USERNAME and MAIL_PASSWORD environment variables.", email);
            return false;
        }

        try {
            SimpleMailMessage message = new SimpleMailMessage();
            message.setTo(email);
            message.setSubject("EnglishAI - Mã xác minh đặt lại mật khẩu");
            message.setText(buildPasswordResetEmailBody(otp));
            // Gmail should send from the authenticated mailbox unless a verified
            // Send-As address has explicitly been configured.
            message.setFrom(mailUsername.trim());

            mailSender.send(message);
            log.info("Password reset OTP sent successfully to: {}", email);
            return true;
        } catch (Exception e) {
            // Do not leak credentials or OTP values in logs.
            log.error("Failed to send password reset OTP email to {}: {}. " +
                    "Check MAIL_USERNAME and MAIL_PASSWORD configuration. " +
                    "For Gmail with 2FA, use an App Password from https://myaccount.google.com/apppasswords", 
                    email, e.getMessage());
            return false;
        }
    }

    private boolean isSmtpConfigured() {
        return mailUsername != null && !mailUsername.isBlank()
                && mailPassword != null && !mailPassword.isBlank();
    }

    private String buildPasswordResetEmailBody(String otp) {
        return "Xin chào,\n\n" +
                "Bạn vừa yêu cầu đặt lại mật khẩu cho tài khoản EnglishAI.\n\n" +
                "Mã OTP của bạn là:\n\n" +
                otp + "\n\n" +
                "Mã này có hiệu lực trong 10 phút.\n\n" +
                "Nếu bạn không yêu cầu đặt lại mật khẩu, vui lòng bỏ qua email này.\n\n" +
                "EnglishAI";
    }
}
