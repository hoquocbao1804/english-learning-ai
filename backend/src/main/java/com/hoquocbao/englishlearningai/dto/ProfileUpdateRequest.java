package com.hoquocbao.englishlearningai.dto;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class ProfileUpdateRequest {
    private String fullName;
    private String phone;
    private String avatarUrl;
}
