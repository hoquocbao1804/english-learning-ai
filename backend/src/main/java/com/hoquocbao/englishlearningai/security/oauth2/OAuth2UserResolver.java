package com.hoquocbao.englishlearningai.security.oauth2;

import com.hoquocbao.englishlearningai.entity.Role;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.repository.RoleRepository;
import com.hoquocbao.englishlearningai.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.oauth2.core.OAuth2AuthenticationException;
import org.springframework.security.oauth2.core.OAuth2Error;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.Map;

/**
 * Shared logic for resolving/creating a local {@link User} from a provider's OAuth2/OIDC
 * attributes and stamping the extra "englishAiXxx" attributes that
 * {@link OAuth2AuthenticationSuccessHandler} relies on.
 *
 * Used by BOTH:
 *  - CustomOAuth2UserService (plain OAuth2 providers, e.g. Facebook)
 *  - CustomOidcUserService   (OIDC providers, e.g. Google - anything requesting the
 *                             "openid" scope goes through the OIDC path in Spring Security,
 *                             NOT the plain OAuth2UserService, even if one is configured)
 */
@Component
@RequiredArgsConstructor
public class OAuth2UserResolver {

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;

    public User resolve(String registrationId, Map<String, Object> attributes) {
        String provider = registrationId.toUpperCase();
        String providerId = stringValue(attributes.get("google".equals(registrationId) ? "sub" : "id"));
        String email = stringValue(attributes.get("email"));
        String fullName = stringValue(attributes.get("name"));

        if (email == null || email.isBlank()) {
            throw new OAuth2AuthenticationException(
                    new OAuth2Error("email_not_available"),
                    "Nhà cung cấp đăng nhập không trả về email. Vui lòng cấp quyền email hoặc dùng phương thức đăng nhập khác."
            );
        }
        if (providerId == null || providerId.isBlank()) {
            throw new OAuth2AuthenticationException(
                    new OAuth2Error("provider_id_missing"),
                    "Không lấy được mã định danh từ nhà cung cấp OAuth."
            );
        }

        email = email.trim().toLowerCase();
        final String normalizedEmail = email;
        final String resolvedName = (fullName == null || fullName.isBlank())
                ? email.substring(0, email.indexOf('@') > 0 ? email.indexOf('@') : email.length())
                : fullName.trim();

        User user = userRepository.findByEmail(normalizedEmail).orElseGet(() -> createOAuthUser(
                normalizedEmail, resolvedName, provider, providerId
        ));

        if (!"ACTIVE".equalsIgnoreCase(user.getStatus())) {
            throw new OAuth2AuthenticationException(new OAuth2Error("account_inactive"), "Tài khoản đang bị khóa hoặc không hoạt động.");
        }

        boolean changed = false;
        if ((user.getFullName() == null || user.getFullName().isBlank()) && !resolvedName.isBlank()) {
            user.setFullName(resolvedName);
            changed = true;
        }

        // Do not overwrite a LOCAL or another-provider identity merely because the email matches.
        // The unique email is the account-link key; password and existing learning data remain intact.
        if (user.getProvider() == null || user.getProvider().isBlank()) {
            user.setProvider(provider);
            user.setProviderId(providerId);
            changed = true;
        } else if (provider.equalsIgnoreCase(user.getProvider()) &&
                (user.getProviderId() == null || user.getProviderId().isBlank())) {
            user.setProviderId(providerId);
            changed = true;
        }

        if (changed) {
            user.setUpdatedAt(LocalDateTime.now());
            user = userRepository.save(user);
        }

        return user;
    }

    private User createOAuthUser(String email, String fullName, String provider, String providerId) {
        Role role = roleRepository.findByName("USER")
                .orElseThrow(() -> new OAuth2AuthenticationException(
                        new OAuth2Error("user_role_missing"), "Không tìm thấy role USER trong database."
                ));

        LocalDateTime now = LocalDateTime.now();
        return userRepository.save(User.builder()
                .fullName(fullName)
                .email(email)
                .password(null)
                .provider(provider)
                .providerId(providerId)
                .role(role)
                .learningLevel(null)
                .levelSource(null)
                .placementScore(null)
                .status("ACTIVE")
                .createdAt(now)
                .updatedAt(now)
                .build());
    }

    private String stringValue(Object value) {
        return value == null ? null : String.valueOf(value);
    }
}
