package com.hoquocbao.englishlearningai.dto.admin;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class AdminUserUpdateRequest {
    private String fullName;
    private String phone;
    private String role;
    private String learningLevel;
    private String status;
}
