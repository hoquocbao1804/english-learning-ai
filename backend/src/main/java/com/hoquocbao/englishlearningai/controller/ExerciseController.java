package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.dto.ExerciseFeedbackDto;
import com.hoquocbao.englishlearningai.dto.ExerciseQuestionDto;
import com.hoquocbao.englishlearningai.dto.ExerciseSubmitRequest;
import com.hoquocbao.englishlearningai.entity.Exercise;
import com.hoquocbao.englishlearningai.entity.ExerciseResult;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.repository.ExerciseRepository;
import com.hoquocbao.englishlearningai.repository.ExerciseResultRepository;
import com.hoquocbao.englishlearningai.repository.LessonRepository;
import com.hoquocbao.englishlearningai.service.LearningProgressService;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.Comparator;
import java.util.List;

@RestController
@RequestMapping("/api/exercises")
@RequiredArgsConstructor
public class ExerciseController {

    private final ExerciseRepository repo;
    private final LessonRepository lessons;
    private final ExerciseResultRepository results;
    private final LearningProgressService progress;

    /**
     * Public question API. It deliberately returns ExerciseQuestionDto instead
     * of Exercise so correctAnswer/correctOption/explanation never leak before submit.
     */
    @GetMapping
    public ApiResponse<List<ExerciseQuestionDto>> all(@RequestParam(required = false) Long lessonId) {
        List<Exercise> data = lessonId != null
                ? repo.findByLessonIdAndIsActiveTrueOrderBySortOrderAscIdAsc(lessonId)
                : repo.findAll().stream()
                    .filter(x -> !Boolean.FALSE.equals(x.getIsActive()))
                    .sorted(Comparator
                            .comparing((Exercise x) -> x.getSortOrder() == null ? 0 : x.getSortOrder())
                            .thenComparing(Exercise::getId))
                    .toList();

        return ApiResponse.ok(data.stream().map(ExerciseQuestionDto::from).toList());
    }

    @GetMapping("/{id}")
    public ApiResponse<ExerciseQuestionDto> one(@PathVariable Long id) {
        Exercise exercise = repo.findById(id)
                .filter(x -> !Boolean.FALSE.equals(x.getIsActive()))
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy bài tập"));
        return ApiResponse.ok(ExerciseQuestionDto.from(exercise));
    }

    @PostMapping
    public ApiResponse<Exercise> create(@RequestBody Exercise x) {
        bind(x);
        return ApiResponse.ok("Tạo bài tập thành công", repo.save(x));
    }

    @PutMapping("/{id}")
    public ApiResponse<Exercise> update(@PathVariable Long id, @RequestBody Exercise in) {
        Exercise x = repo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy bài tập"));

        x.setQuestion(in.getQuestion());
        x.setQuestionType(in.getQuestionType());
        x.setOptionA(in.getOptionA());
        x.setOptionB(in.getOptionB());
        x.setOptionC(in.getOptionC());
        x.setOptionD(in.getOptionD());
        x.setCorrectAnswer(in.getCorrectAnswer());
        x.setCorrectOption(in.getCorrectOption());
        x.setExplanation(in.getExplanation());
        x.setCategory(in.getCategory());
        x.setTags(in.getTags());
        x.setLevel(in.getLevel());
        x.setSortOrder(in.getSortOrder());
        x.setPoints(in.getPoints());
        x.setDifficulty(in.getDifficulty());
        x.setAudioUrl(in.getAudioUrl());
        x.setImageUrl(in.getImageUrl());
        x.setIsActive(in.getIsActive());

        if (in.getLesson() != null && in.getLesson().getId() != null) {
            x.setLesson(lessons.findById(in.getLesson().getId()).orElse(null));
        } else {
            x.setLesson(null);
        }

        return ApiResponse.ok(repo.save(x));
    }

    @DeleteMapping("/{id}")
    public ApiResponse<?> delete(@PathVariable Long id) {
        Exercise x = repo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy bài tập"));
        x.setIsActive(false);
        repo.save(x);
        return ApiResponse.ok("Đã ẩn bài tập", null);
    }

    @Transactional
    @PostMapping("/{id}/submit")
    public ExerciseFeedbackDto submit(
            @PathVariable Long id,
            @RequestBody ExerciseSubmitRequest request,
            Authentication auth
    ) {
        Exercise exercise = repo.findById(id)
                .filter(x -> !Boolean.FALSE.equals(x.getIsActive()))
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy bài tập"));
        User user = current(auth);

        String userAnswer = request == null ? null : request.getUserAnswer();
        if (normalize(userAnswer).isEmpty()) {
            throw new IllegalArgumentException("Bạn chưa chọn hoặc nhập đáp án");
        }

        boolean correct = matchesAnswer(exercise, userAnswer);
        BigDecimal score = correct ? BigDecimal.TEN : BigDecimal.ZERO;

        results.save(ExerciseResult.builder()
                .user(user)
                .exercise(exercise)
                .userAnswer(userAnswer.trim())
                .isCorrect(correct)
                .score(score)
                .build());

        // Daily statistics are updated for the authenticated user only.
        progress.addExerciseResult(user, correct, score);

        // A lesson exercise group is complete only when a full non-overlapping
        // set of its active questions has been submitted.
        if (exercise.getLesson() != null && exercise.getLesson().getId() != null) {
            progress.updateExerciseGroupProgress(user, exercise.getLesson().getId());
        }

        ExerciseFeedbackDto feedback = ExerciseFeedbackDto.builder()
                .correct(correct)
                .correctAnswer(displayCorrectAnswer(exercise))
                .explanation(exercise.getExplanation())
                .score(score)
                .build();

        return feedback;
    }

    @GetMapping("/results/me")
    public ApiResponse<List<ExerciseResult>> myResults(Authentication auth) {
        return ApiResponse.ok(results.findByUserIdOrderBySubmittedAtDesc(current(auth).getId()));
    }

    private User current(Authentication auth) {
        if (auth == null || !(auth.getPrincipal() instanceof User user)) {
            throw new IllegalArgumentException("Bạn cần đăng nhập");
        }
        return user;
    }

    private void bind(Exercise x) {
        if (x.getLesson() != null && x.getLesson().getId() != null) {
            x.setLesson(lessons.findById(x.getLesson().getId()).orElse(null));
        }
    }

    /** Supports both DB styles: correct_option=A/B/C/D and correct_answer=text. */
    private boolean matchesAnswer(Exercise exercise, String userAnswer) {
        String answer = normalize(userAnswer);
        String correctOption = normalize(exercise.getCorrectOption());
        String correctAnswer = normalize(exercise.getCorrectAnswer());

        if (!correctOption.isEmpty() && answer.equals(correctOption)) {
            return true;
        }
        if (!correctAnswer.isEmpty() && answer.equals(correctAnswer)) {
            return true;
        }

        // If the client submits option text instead of A/B/C/D, accept the text
        // belonging to correct_option as well.
        String correctOptionText = normalize(optionText(exercise, exercise.getCorrectOption()));
        return !correctOptionText.isEmpty() && answer.equals(correctOptionText);
    }

    private String displayCorrectAnswer(Exercise exercise) {
        if (exercise.getCorrectAnswer() != null && !exercise.getCorrectAnswer().isBlank()) {
            return exercise.getCorrectAnswer();
        }
        String optionText = optionText(exercise, exercise.getCorrectOption());
        if (optionText != null && !optionText.isBlank()) {
            return optionText;
        }
        return exercise.getCorrectOption();
    }

    private String optionText(Exercise exercise, String option) {
        if (option == null) return null;
        return switch (option.trim().toUpperCase()) {
            case "A" -> exercise.getOptionA();
            case "B" -> exercise.getOptionB();
            case "C" -> exercise.getOptionC();
            case "D" -> exercise.getOptionD();
            default -> null;
        };
    }

    private String normalize(String value) {
        return value == null ? "" : value.trim().toLowerCase();
    }
}
