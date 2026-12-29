package com.hoquocbao.englishlearningai.dto;

import com.hoquocbao.englishlearningai.entity.User;
import lombok.AllArgsConstructor;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@AllArgsConstructor
public class ProfileResponse {
    private Long id;
    private String fullName;
    private String email;
    private String phone;
    private String avatarUrl;
    private String learningLevel;
    private String role;
    private LocalDateTime createdAt;

    public static ProfileResponse from(User user) {
        String roleName = user.getRole() == null ? null : user.getRole().getName();
        return new ProfileResponse(
                user.getId(), user.getFullName(), user.getEmail(), user.getPhone(),
                user.getAvatarUrl(), user.getLearningLevel(), roleName, user.getCreatedAt()
        );
    }
}
