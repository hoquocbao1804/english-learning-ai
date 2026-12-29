package com.hoquocbao.englishlearningai.config;

import com.hoquocbao.englishlearningai.security.JwtAuthenticationFilter;
import com.hoquocbao.englishlearningai.security.oauth2.CustomOAuth2UserService;
import com.hoquocbao.englishlearningai.security.oauth2.CustomOidcUserService;
import com.hoquocbao.englishlearningai.security.oauth2.OAuth2AuthenticationFailureHandler;
import com.hoquocbao.englishlearningai.security.oauth2.OAuth2AuthenticationSuccessHandler;
import lombok.RequiredArgsConstructor;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.config.annotation.authentication.configuration.AuthenticationConfiguration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.cors.CorsConfiguration;

import java.util.List;

@Configuration
@RequiredArgsConstructor
public class SecurityConfig {
    private final JwtAuthenticationFilter jwtAuthenticationFilter;
    private final CustomOAuth2UserService customOAuth2UserService;
    private final CustomOidcUserService customOidcUserService;
    private final OAuth2AuthenticationSuccessHandler oauth2SuccessHandler;
    private final OAuth2AuthenticationFailureHandler oauth2FailureHandler;

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }


    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http.csrf(csrf -> csrf.disable())
                .cors(cors -> cors.configurationSource(request -> {
                    CorsConfiguration config = new CorsConfiguration();
                    config.setAllowedOrigins(List.of("*"));
                    config.setAllowedMethods(List.of("GET", "POST", "PUT", "DELETE", "OPTIONS"));
                    config.setAllowedHeaders(List.of("*"));
                    config.setExposedHeaders(List.of("Authorization"));
                    return config;
                }))
                // OAuth2 authorization-code flow needs a short-lived session for the authorization request.
                // After success, EnglishAI still issues and uses its own JWT for application APIs.
                .sessionManagement(sm -> sm.sessionCreationPolicy(SessionCreationPolicy.IF_REQUIRED))
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers(HttpMethod.GET, "/api/courses/**").permitAll()
                        .requestMatchers(HttpMethod.POST, "/api/courses/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.PUT, "/api/courses/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.DELETE, "/api/courses/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.GET, "/api/lessons/**").permitAll()
                        .requestMatchers(HttpMethod.POST, "/api/lessons/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.PUT, "/api/lessons/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.DELETE, "/api/lessons/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.GET, "/api/units/**").permitAll()
                        .requestMatchers(HttpMethod.POST, "/api/units/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.PUT, "/api/units/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.DELETE, "/api/units/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.GET, "/api/vocabularies/**").permitAll()
                        .requestMatchers(HttpMethod.POST, "/api/vocabularies/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.PUT, "/api/vocabularies/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.DELETE, "/api/vocabularies/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.GET, "/api/grammars/**").permitAll()
                        .requestMatchers(HttpMethod.POST, "/api/grammars/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.PUT, "/api/grammars/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.DELETE, "/api/grammars/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.GET, "/api/dictionary/**").permitAll()
                        .requestMatchers(HttpMethod.GET, "/api/exercises/results/me").hasAnyRole("USER", "ADMIN")
                        .requestMatchers(HttpMethod.GET, "/api/exercises/**").permitAll()
                        .requestMatchers(HttpMethod.POST, "/api/exercises/*/submit").hasAnyRole("USER", "ADMIN")
                        .requestMatchers(HttpMethod.POST, "/api/exercises").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.PUT, "/api/exercises/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.DELETE, "/api/exercises/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.GET, "/api/placement-test/questions").permitAll()
                        .requestMatchers(HttpMethod.POST, "/api/placement-test/evaluate").permitAll()
                        .requestMatchers(HttpMethod.GET, "/api/reviews/public").permitAll()
                        .requestMatchers(HttpMethod.GET, "/api/profile/avatar/**").permitAll()
                        .requestMatchers(
                                "/api/auth/login",
                                "/api/auth/register",
                                "/api/auth/forgot-password",
                                "/api/auth/verify-reset-code",
                                "/api/auth/reset-password",
                                "/api/auth/google",
                                "/api/auth/google/client-id",
                                "/api/test/**",
                                "/api/health",
                                "/oauth2/**",
                                "/login/oauth2/**"
                        ).permitAll()
                        .requestMatchers(HttpMethod.POST, "/api/documents/system/*/chat").hasAnyRole("USER", "ADMIN")
                        .requestMatchers(HttpMethod.POST, "/api/documents/system/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.PUT, "/api/documents/system/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.DELETE, "/api/documents/system/**").hasRole("ADMIN")
                        .requestMatchers("/api/documents/personal/**").hasAnyRole("USER", "ADMIN")
                        .requestMatchers(HttpMethod.GET, "/api/documents/system/**").hasAnyRole("USER", "ADMIN")
                        .requestMatchers("/api/admin/**").hasRole("ADMIN")
                        .requestMatchers("/api/users/**").hasAnyRole("USER", "ADMIN")
                        .anyRequest().authenticated()
                )
                .exceptionHandling(ex -> ex
                        .authenticationEntryPoint((request, response, authException) ->
                                response.sendError(401, "Unauthorized"))
                        .accessDeniedHandler((request, response, accessDeniedException) ->
                                response.sendError(403, "Forbidden"))
                )
                .oauth2Login(oauth -> oauth
                        .userInfoEndpoint(userInfo -> userInfo
                                .userService(customOAuth2UserService)
                                .oidcUserService(customOidcUserService)
                        )
                        .successHandler(oauth2SuccessHandler)
                        .failureHandler(oauth2FailureHandler)
                )
                .addFilterBefore(jwtAuthenticationFilter, UsernamePasswordAuthenticationFilter.class);
        return http.build();
    }
}
