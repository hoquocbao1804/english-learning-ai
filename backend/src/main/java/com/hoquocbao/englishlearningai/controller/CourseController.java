package com.hoquocbao.englishlearningai.controller;
import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.entity.Course;
import com.hoquocbao.englishlearningai.repository.CourseRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;
import java.util.List;
@RestController @RequestMapping("/api/courses") @RequiredArgsConstructor
public class CourseController {
 private final CourseRepository repo;
 @GetMapping public ApiResponse<List<Course>> all(){ return ApiResponse.ok(repo.findByIsActiveTrueOrderBySortOrderAscIdAsc()); }
 @PostMapping public ApiResponse<Course> create(@RequestBody Course x){ return ApiResponse.ok("Tạo khóa học thành công",repo.save(x)); }
 @PutMapping("/{id}") public ApiResponse<Course> update(@PathVariable Long id,@RequestBody Course in){ Course x=repo.findById(id).orElseThrow(); x.setTitle(in.getTitle());x.setDescription(in.getDescription());x.setLevel(in.getLevel());x.setThumbnailUrl(in.getThumbnailUrl());x.setStatus(in.getStatus());x.setSortOrder(in.getSortOrder());x.setIsActive(in.getIsActive());return ApiResponse.ok("Cập nhật khóa học thành công",repo.save(x)); }
 @DeleteMapping("/{id}") public ApiResponse<?> delete(@PathVariable Long id){ Course x=repo.findById(id).orElseThrow();x.setIsActive(false);repo.save(x);return ApiResponse.ok("Đã ẩn khóa học",null); }
}
