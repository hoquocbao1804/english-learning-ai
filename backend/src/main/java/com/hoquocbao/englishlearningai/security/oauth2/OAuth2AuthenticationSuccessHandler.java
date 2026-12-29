package com.hoquocbao.englishlearningai.security.oauth2;

import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.repository.UserRepository;
import com.hoquocbao.englishlearningai.security.JwtService;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.Authentication;
import org.springframework.security.oauth2.core.user.OAuth2User;
import org.springframework.security.web.authentication.AuthenticationSuccessHandler;
import org.springframework.stereotype.Component;
import org.springframework.web.util.UriComponentsBuilder;

import java.io.IOException;
import java.nio.charset.StandardCharsets;

@Component
@RequiredArgsConstructor
public class OAuth2AuthenticationSuccessHandler implements AuthenticationSuccessHandler {

    private final UserRepository userRepository;
    private final JwtService jwtService;

    @Value("${app.frontend.oauth-callback-url:http://localhost:5173/oauth-callback.html}")
    private String callbackUrl;

    @Override
    public void onAuthenticationSuccess(HttpServletRequest request, HttpServletResponse response, Authentication authentication)
            throws IOException, ServletException {
        if (!(authentication.getPrincipal() instanceof OAuth2User oauthUser)) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "OAuth principal không hợp lệ");
            return;
        }

        String email = oauthUser.getAttribute("email");
        String normalizedEmail = email == null ? null : email.trim().toLowerCase();
        User user = normalizedEmail == null ? null : userRepository.findByEmail(normalizedEmail).orElse(null);
        if (user == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Không tìm thấy tài khoản sau OAuth login");
            return;
        }

        String token = jwtService.generateToken(user);
        boolean onboardingRequired = user.getLearningLevel() == null || user.getLearningLevel().isBlank();

        // Put sensitive JWT in the URL fragment. Browsers do not send fragments to the web server.
        String fragment = UriComponentsBuilder.newInstance()
                .queryParam("token", token)
                .queryParam("userId", user.getId())
                .queryParam("fullName", user.getFullName())
                .queryParam("email", user.getEmail())
                .queryParam("role", user.getRole() != null ? user.getRole().getName() : "USER")
                .queryParam("learningLevel", user.getLearningLevel() == null ? "" : user.getLearningLevel())
                .queryParam("onboardingRequired", onboardingRequired)
                .build()
                .encode(StandardCharsets.UTF_8)
                .toUriString();

        response.sendRedirect(callbackUrl + "#" + fragment.substring(1));
    }
}
