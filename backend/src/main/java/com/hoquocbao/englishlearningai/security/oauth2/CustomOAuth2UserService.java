package com.hoquocbao.englishlearningai.security.oauth2;

import lombok.RequiredArgsConstructor;
import org.springframework.security.oauth2.client.userinfo.DefaultOAuth2UserService;
import org.springframework.security.oauth2.client.userinfo.OAuth2UserRequest;
import org.springframework.security.oauth2.core.OAuth2AuthenticationException;
import org.springframework.security.oauth2.core.user.OAuth2User;
import org.springframework.stereotype.Service;

/**
 * Handles plain OAuth2 providers that do NOT request the "openid" scope (e.g. Facebook).
 * IMPORTANT: providers that request "openid" (e.g. Google) do NOT go through this class at
 * all - Spring Security routes them through the OIDC pipeline instead.
 * See {@link CustomOidcUserService}.
 */
@Service
@RequiredArgsConstructor
public class CustomOAuth2UserService extends DefaultOAuth2UserService {

    private final OAuth2UserResolver userResolver;

    @Override
    public OAuth2User loadUser(OAuth2UserRequest userRequest) throws OAuth2AuthenticationException {
        OAuth2User oauthUser = super.loadUser(userRequest);
        String registrationId = userRequest.getClientRegistration().getRegistrationId().toLowerCase();

        // Side effect: find-or-create the local User row and keep it in sync.
        userResolver.resolve(registrationId, oauthUser.getAttributes());

        return oauthUser;
    }
}
