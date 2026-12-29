package com.hoquocbao.englishlearningai.service;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.dto.request.ForgotPasswordRequest;
import com.hoquocbao.englishlearningai.entity.PasswordResetToken;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.repository.PasswordResetTokenRepository;
import com.hoquocbao.englishlearningai.repository.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.util.Map;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

class PasswordResetServiceTest {

    private UserRepository userRepository;
    private PasswordResetTokenRepository tokenRepository;
    private PasswordEncoder passwordEncoder;
    private EmailService emailService;
    private PasswordResetService service;

    @BeforeEach
    void setUp() {
        userRepository = mock(UserRepository.class);
        tokenRepository = mock(PasswordResetTokenRepository.class);
        passwordEncoder = mock(PasswordEncoder.class);
        emailService = mock(EmailService.class);
        service = new PasswordResetService(userRepository, tokenRepository, passwordEncoder, emailService);
    }

    @Test
    void unknownEmailDoesNotRevealAccountExistence() {
        when(userRepository.findByEmail("missing@example.com")).thenReturn(Optional.empty());
        ForgotPasswordRequest request = new ForgotPasswordRequest();
        request.setEmail("missing@example.com");

        ApiResponse<Map<String, Object>> response = service.requestReset(request);

        assertTrue(response.isSuccess());
        assertTrue(response.getMessage().contains("Nếu email tồn tại"));
        verify(emailService, never()).sendPasswordResetOtp(anyString(), anyString());
    }

    @Test
    void otpIsStoredAsHashNotPlainText() {
        User user = User.builder().id(1L).email("user@example.com").build();
        when(userRepository.findByEmail("user@example.com")).thenReturn(Optional.of(user));
        when(tokenRepository.findTopByUserIdOrderByCreatedAtDesc(1L)).thenReturn(Optional.empty());
        when(tokenRepository.findAllByUserIdAndUsedFalse(1L)).thenReturn(java.util.List.of());
        when(tokenRepository.existsByToken(anyString())).thenReturn(false);
        when(emailService.sendPasswordResetOtp(eq("user@example.com"), anyString())).thenReturn(true);
        when(tokenRepository.save(any(PasswordResetToken.class))).thenAnswer(invocation -> invocation.getArgument(0));

        ForgotPasswordRequest request = new ForgotPasswordRequest();
        request.setEmail("user@example.com");
        service.requestReset(request);

        var tokenCaptor = org.mockito.ArgumentCaptor.forClass(PasswordResetToken.class);
        verify(tokenRepository).save(tokenCaptor.capture());
        PasswordResetToken stored = tokenCaptor.getValue();
        assertNotNull(stored.getToken());
        assertEquals(64, stored.getToken().length());
        assertTrue(stored.getToken().matches("[0-9a-f]{64}"));
        assertEquals(0, stored.getAttemptCount());
    }
}
