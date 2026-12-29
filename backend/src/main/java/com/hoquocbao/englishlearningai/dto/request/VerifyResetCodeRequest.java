package com.hoquocbao.englishlearningai.dto.request;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class VerifyResetCodeRequest {
    private String email;
    private String code;
}
