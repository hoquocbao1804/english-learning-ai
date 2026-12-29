package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ApiResponse<?>> handleValidation(MethodArgumentNotValidException e) {
        FieldError first = e.getBindingResult().getFieldErrors().stream().findFirst().orElse(null);
        String message = first == null ? "Dữ liệu không hợp lệ" : first.getDefaultMessage();
        return ResponseEntity.badRequest().body(new ApiResponse<>(false, message, null));
    }

    /**
     * Bắt lỗi vi phạm ràng buộc DB (unique/foreign key...) để tránh lộ thông báo SQL kỹ thuật
     * ra ngoài (ví dụ: trùng khoá 'uk_lessons_unit_sort' khi 2 request cùng lưu 1 lúc).
     * Các luồng chính đã tự kiểm tra trùng trước khi lưu; đây là lớp phòng vệ dự phòng.
     */
    @ExceptionHandler(DataIntegrityViolationException.class)
    public ResponseEntity<ApiResponse<?>> handleDataIntegrity(DataIntegrityViolationException e) {
        String rootMessage = e.getMostSpecificCause() != null ? e.getMostSpecificCause().getMessage() : e.getMessage();
        String message = "Dữ liệu bị trùng hoặc vi phạm ràng buộc, vui lòng kiểm tra lại và thử lại.";
        if (rootMessage != null && rootMessage.toLowerCase().contains("uk_lessons_unit_sort")) {
            message = "Thứ tự bài học này đã được dùng trong Unit, vui lòng chọn số khác rồi thử lại.";
        }
        return ResponseEntity.badRequest().body(new ApiResponse<>(false, message, null));
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ApiResponse<?>> handle(Exception e) {
        String message = e.getMessage() == null || e.getMessage().isBlank() ? "Yêu cầu không hợp lệ" : e.getMessage();
        return ResponseEntity.badRequest().body(new ApiResponse<>(false, message, null));
    }
}