package com.hoquocbao.englishlearningai.controller;
import com.hoquocbao.englishlearningai.dto.ApiResponse; import com.hoquocbao.englishlearningai.entity.*; import com.hoquocbao.englishlearningai.repository.*; import lombok.RequiredArgsConstructor; import org.springframework.web.bind.annotation.*; import java.util.*;
@RestController @RequestMapping("/api/vocabularies") @RequiredArgsConstructor
public class VocabularyController { private final VocabularyRepository repo; private final LessonRepository lessons;
 @GetMapping
 public ApiResponse<List<Vocabulary>> all(@RequestParam(required = false) Long lessonId) {
  if (lessonId != null) {
   return ApiResponse.ok(repo.findByLessonId(lessonId));
  }

  return ApiResponse.ok(repo.findAll());
 }
 @GetMapping("/{id}") public ApiResponse<Vocabulary> one(@PathVariable Long id){ return ApiResponse.ok(repo.findById(id).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy từ vựng"))); }
 @PostMapping public ApiResponse<Vocabulary> create(@RequestBody Vocabulary x){ bind(x); return ApiResponse.ok("Tạo từ vựng thành công", repo.save(x)); }
 @PutMapping("/{id}") public ApiResponse<Vocabulary> update(@PathVariable Long id,@RequestBody Vocabulary in){ Vocabulary x=repo.findById(id).orElseThrow(); x.setWord(in.getWord()); x.setPhonetic(in.getPhonetic()); x.setMeaningVi(in.getMeaningVi()); x.setMeaningEn(in.getMeaningEn()); x.setExampleSentence(in.getExampleSentence()); x.setWordType(in.getWordType()); x.setLevel(in.getLevel()); x.setLesson(in.getLesson()!=null&&in.getLesson().getId()!=null?lessons.findById(in.getLesson().getId()).orElse(null):null); return ApiResponse.ok(repo.save(x)); }
 @DeleteMapping("/{id}") public ApiResponse<?> delete(@PathVariable Long id){ repo.deleteById(id); return ApiResponse.ok("Xóa từ vựng thành công", null); }
 private void bind(Vocabulary x){ if(x.getLesson()!=null&&x.getLesson().getId()!=null) x.setLesson(lessons.findById(x.getLesson().getId()).orElse(null)); } }
