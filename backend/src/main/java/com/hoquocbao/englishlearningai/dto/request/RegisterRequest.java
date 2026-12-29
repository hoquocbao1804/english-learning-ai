package com.hoquocbao.englishlearningai.dto.request;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public class RegisterRequest {

    @NotBlank(message = "Username không được để trống")
    private String username;

    @NotBlank(message = "Email không được để trống")
    @Email(message = "Email không hợp lệ")
    private String email;

    @NotBlank(message = "Password không được để trống")
    @Size(min = 8, message = "Password phải có ít nhất 8 ký tự")
    private String password;

    private String fullName;

    // BEGINNER = Mới bắt đầu, RECOGNITION = Cơ bản
    private String level;

    // DIRECT_CHOICE = người dùng tự chọn, PLACEMENT_TEST = hệ thống chấm bài test
    private String levelSource;

    private Integer placementScore;

    public RegisterRequest() {
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getFullName() {
        return fullName;
    }

    public void setFullName(String fullName) {
        this.fullName = fullName;
    }

    public String getLevel() {
        return level;
    }

    public void setLevel(String level) {
        this.level = level;
    }

    public String getLevelSource() {
        return levelSource;
    }

    public void setLevelSource(String levelSource) {
        this.levelSource = levelSource;
    }

    public Integer getPlacementScore() {
        return placementScore;
    }

    public void setPlacementScore(Integer placementScore) {
        this.placementScore = placementScore;
    }
}
