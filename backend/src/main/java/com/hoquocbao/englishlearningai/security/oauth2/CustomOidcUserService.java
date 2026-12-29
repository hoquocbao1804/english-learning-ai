package com.hoquocbao.englishlearningai.security.oauth2;

import lombok.RequiredArgsConstructor;
import org.springframework.security.oauth2.client.oidc.userinfo.OidcUserRequest;
import org.springframework.security.oauth2.client.oidc.userinfo.OidcUserService;
import org.springframework.security.oauth2.core.OAuth2AuthenticationException;
import org.springframework.security.oauth2.core.oidc.user.OidcUser;
import org.springframework.stereotype.Service;

/**
 * Handles OIDC providers - anything whose registered scope includes "openid" (e.g. Google).
 *
 * Spring Security ALWAYS routes these through an OidcUserService, so a plain
 * OAuth2UserService registered via userInfoEndpoint().userService(...) is silently
 * skipped for Google, even though one is configured. Without this class, a first-time
 * Google login never creates the local User row, and the success handler can't find
 * anyone to issue a JWT for -> 401 Whitelabel error page.
 *
 * We still return the standard OidcUser as-is (its attributes come straight from the
 * ID token / UserInfo endpoint and can't be freely extended). The success handler reads
 * the local user by the standard "email" claim, which both Google and Facebook expose.
 */
@Service
@RequiredArgsConstructor
public class CustomOidcUserService extends OidcUserService {

    private final OAuth2UserResolver userResolver;

    @Override
    public OidcUser loadUser(OidcUserRequest userRequest) throws OAuth2AuthenticationException {
        OidcUser oidcUser = super.loadUser(userRequest);
        String registrationId = userRequest.getClientRegistration().getRegistrationId().toLowerCase();

        // Side effect: find-or-create the local User row and keep it in sync.
        userResolver.resolve(registrationId, oidcUser.getAttributes());

        return oidcUser;
    }
}
