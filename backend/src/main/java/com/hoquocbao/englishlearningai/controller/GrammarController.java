package com.hoquocbao.englishlearningai.controller;
import com.hoquocbao.englishlearningai.dto.ApiResponse; import com.hoquocbao.englishlearningai.entity.*; import com.hoquocbao.englishlearningai.repository.*; import lombok.RequiredArgsConstructor; import org.springframework.web.bind.annotation.*; import java.util.*;
@RestController @RequestMapping("/api/grammars") @RequiredArgsConstructor
public class GrammarController { private final GrammarRepository repo; private final LessonRepository lessons;
 @GetMapping public ApiResponse<List<Grammar>> all(){ return ApiResponse.ok(repo.findAll()); }
 @GetMapping("/{id}") public ApiResponse<Grammar> one(@PathVariable Long id){ return ApiResponse.ok(repo.findById(id).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy ngữ pháp"))); }
 @PostMapping public ApiResponse<Grammar> create(@RequestBody Grammar x){ bind(x); return ApiResponse.ok("Tạo ngữ pháp thành công", repo.save(x)); }
 @PutMapping("/{id}") public ApiResponse<Grammar> update(@PathVariable Long id,@RequestBody Grammar in){ Grammar x=repo.findById(id).orElseThrow(); x.setTitle(in.getTitle()); x.setStructureText(in.getStructureText()); x.setExplanation(in.getExplanation()); x.setExampleSentence(in.getExampleSentence()); x.setLesson(in.getLesson()!=null&&in.getLesson().getId()!=null?lessons.findById(in.getLesson().getId()).orElse(null):null); return ApiResponse.ok(repo.save(x)); }
 @DeleteMapping("/{id}") public ApiResponse<?> delete(@PathVariable Long id){ repo.deleteById(id); return ApiResponse.ok("Xóa ngữ pháp thành công", null); }
 private void bind(Grammar x){ if(x.getLesson()!=null&&x.getLesson().getId()!=null) x.setLesson(lessons.findById(x.getLesson().getId()).orElse(null)); } }
