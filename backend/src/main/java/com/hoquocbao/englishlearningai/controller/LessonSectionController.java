package com.hoquocbao.englishlearningai.controller;
import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.entity.*;
import com.hoquocbao.englishlearningai.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;
import java.util.List;
@RestController @RequestMapping("/api/lessons/{lessonId}/sections") @RequiredArgsConstructor
public class LessonSectionController {
 private final LessonSectionRepository repo; private final LessonRepository lessons;
 @GetMapping public ApiResponse<List<LessonSection>> all(@PathVariable Long lessonId){ return ApiResponse.ok(repo.findByLessonIdOrderBySortOrderAscIdAsc(lessonId)); }
 @PostMapping public ApiResponse<LessonSection> create(@PathVariable Long lessonId,@RequestBody LessonSection x){ x.setLesson(lessons.findById(lessonId).orElseThrow()); return ApiResponse.ok("Đã thêm phần nội dung",repo.save(x)); }
 @PutMapping("/{id}") public ApiResponse<LessonSection> update(@PathVariable Long lessonId,@PathVariable Long id,@RequestBody LessonSection in){ LessonSection x=repo.findById(id).orElseThrow(); if(!x.getLesson().getId().equals(lessonId))throw new IllegalArgumentException("Section không thuộc bài học");x.setSectionType(in.getSectionType());x.setTitle(in.getTitle());x.setContent(in.getContent());x.setMediaUrl(in.getMediaUrl());x.setSortOrder(in.getSortOrder());x.setIsRequired(in.getIsRequired());return ApiResponse.ok("Đã cập nhật phần nội dung",repo.save(x)); }
 @DeleteMapping("/{id}") public ApiResponse<?> delete(@PathVariable Long lessonId,@PathVariable Long id){ LessonSection x=repo.findById(id).orElseThrow();if(!x.getLesson().getId().equals(lessonId))throw new IllegalArgumentException("Section không thuộc bài học");repo.delete(x);return ApiResponse.ok("Đã xóa phần nội dung",null); }
}
