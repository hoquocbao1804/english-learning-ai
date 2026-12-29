package com.hoquocbao.englishlearningai.security;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.oauth2.core.OAuth2Error;
import org.springframework.security.oauth2.core.OAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2TokenValidatorResult;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtDecoders;
import org.springframework.security.oauth2.jwt.JwtValidators;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;

import java.util.List;

@Component
public class GoogleIdTokenVerifier {

    private static final String GOOGLE_ISSUER = "https://accounts.google.com";

    private final String clientId;
    private volatile JwtDecoder decoder;

    public GoogleIdTokenVerifier(@Value("${app.google.client-id:}") String clientId) {
        this.clientId = clientId == null ? "" : clientId.trim();
    }

    public GoogleProfile verify(String credential) {
        if (!StringUtils.hasText(clientId)) {
            throw new IllegalStateException("Google Client ID chưa được cấu hình. Hãy đặt biến môi trường GOOGLE_CLIENT_ID.");
        }
        if (!StringUtils.hasText(credential)) {
            throw new IllegalArgumentException("Google credential không được để trống");
        }

        Jwt jwt;
        try {
            jwt = decoder().decode(credential.trim());
        } catch (Exception ex) {
            throw new IllegalArgumentException("Google credential không hợp lệ hoặc đã hết hạn");
        }

        String email = jwt.getClaimAsString("email");
        String name = jwt.getClaimAsString("name");
        String sub = jwt.getSubject();
        String picture = jwt.getClaimAsString("picture");
        Boolean emailVerified = jwt.getClaim("email_verified");

        if (!StringUtils.hasText(email) || !StringUtils.hasText(sub)) {
            throw new IllegalArgumentException("Google token không chứa email/sub hợp lệ");
        }
        if (Boolean.FALSE.equals(emailVerified)) {
            throw new IllegalArgumentException("Email Google chưa được xác minh");
        }

        return new GoogleProfile(email.trim().toLowerCase(), name, sub, picture);
    }

    public String getClientId() {
        return clientId;
    }

    private JwtDecoder decoder() {
        JwtDecoder current = decoder;
        if (current != null) return current;

        synchronized (this) {
            if (decoder == null) {
                JwtDecoder created = JwtDecoders.fromIssuerLocation(GOOGLE_ISSUER);
                if (created instanceof org.springframework.security.oauth2.jwt.NimbusJwtDecoder nimbus) {
                    OAuth2TokenValidator<Jwt> defaults = JwtValidators.createDefaultWithIssuer(GOOGLE_ISSUER);
                    OAuth2TokenValidator<Jwt> audience = token -> {
                        List<String> audiences = token.getAudience();
                        if (audiences != null && audiences.contains(clientId)) {
                            return OAuth2TokenValidatorResult.success();
                        }
                        OAuth2Error error = new OAuth2Error("invalid_token", "Google token audience không khớp Client ID", null);
                        return OAuth2TokenValidatorResult.failure(error);
                    };
                    nimbus.setJwtValidator(new org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator<>(defaults, audience));
                }
                decoder = created;
            }
            return decoder;
        }
    }

    public record GoogleProfile(String email, String name, String sub, String picture) {}
}
