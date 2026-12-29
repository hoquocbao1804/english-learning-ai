package com.hoquocbao.englishlearningai.service;

import com.hoquocbao.englishlearningai.dto.placement.PlacementQuestionDto;
import com.hoquocbao.englishlearningai.dto.placement.PlacementSubmitRequest;
import com.hoquocbao.englishlearningai.entity.LearningTest;
import com.hoquocbao.englishlearningai.entity.TestQuestion;
import com.hoquocbao.englishlearningai.entity.TestResult;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.repository.LearningTestRepository;
import com.hoquocbao.englishlearningai.repository.TestQuestionRepository;
import com.hoquocbao.englishlearningai.repository.TestResultRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class PlacementTestService {
    private static final String PLACEMENT_TYPE = "PLACEMENT";

    private final LearningTestRepository testRepository;
    private final TestQuestionRepository questionRepository;
    private final TestResultRepository resultRepository;
    private final AuthService authService;
    private final NotificationService notificationService;

    @Transactional(readOnly = true)
    public Map<String, Object> getActiveQuestions() {
        LearningTest test = requireActivePlacementTest();
        List<TestQuestion> questions = requireQuestions(test);
        List<PlacementQuestionDto> dto = questions.stream()
                .map(q -> new PlacementQuestionDto(q.getId(), q.getQuestionText(), q.options()))
                .toList();

        Map<String, Object> response = new LinkedHashMap<>();
        response.put("success", true);
        response.put("testId", test.getId());
        response.put("title", test.getTitle());
        response.put("duration", test.getDuration());
        response.put("questions", dto);
        response.put("total", dto.size());
        response.put("rule", "Đúng từ 12/20 trở lên = RECOGNITION, dưới 12/20 = BEGINNER");
        return response;
    }

    @Transactional(readOnly = true)
    public PlacementEvaluation evaluate(PlacementSubmitRequest request) {
        LearningTest test = requireActivePlacementTest();
        List<TestQuestion> questions = requireQuestions(test);
        Map<Integer, String> answers = request != null && request.getAnswers() != null
                ? request.getAnswers()
                : Map.of();

        int score = 0;
        for (TestQuestion question : questions) {
            String submitted = answers.get(Math.toIntExact(question.getId()));
            if (isCorrect(question, submitted)) score++;
        }

        int passScore = test.getPassScore() == null ? 12 : test.getPassScore().intValue();
        String level = score >= passScore ? "RECOGNITION" : "BEGINNER";
        String label = "RECOGNITION".equals(level) ? "Cơ bản" : "Mới bắt đầu";
        return new PlacementEvaluation(test, score, questions.size(), passScore, level, label);
    }

    @Transactional
    public PlacementEvaluation complete(User user, PlacementSubmitRequest request) {
        if (user == null || user.getId() == null) {
            throw new IllegalArgumentException("Bạn chưa đăng nhập");
        }

        PlacementEvaluation evaluation = evaluate(request);
        String status = evaluation.score() >= evaluation.passScore() ? "PASS" : "FAIL";

        resultRepository.save(TestResult.builder()
                .user(user)
                .test(evaluation.test())
                .score(BigDecimal.valueOf(evaluation.score()))
                .status(status)
                .completedAt(LocalDateTime.now())
                .build());

        authService.recordLearningLevel(user, evaluation.level(), "PLACEMENT_TEST", evaluation.score());
        notificationService.createForUser(
                user,
                "Đã hoàn thành kiểm tra đầu vào",
                "Kết quả: " + evaluation.score() + "/" + evaluation.total()
                        + ". Trình độ được xếp: " + evaluation.label() + "."
        );
        return evaluation;
    }

    private LearningTest requireActivePlacementTest() {
        return testRepository.findFirstByTestTypeIgnoreCaseAndActiveTrueOrderByIdAsc(PLACEMENT_TYPE)
                .orElseThrow(() -> new IllegalStateException("Chưa cấu hình bài kiểm tra đầu vào đang hoạt động trong bảng tests."));
    }

    private List<TestQuestion> requireQuestions(LearningTest test) {
        List<TestQuestion> questions = questionRepository.findByTestIdOrderByIdAsc(test.getId());
        if (questions.isEmpty()) {
            throw new IllegalStateException("Bài kiểm tra đầu vào chưa có câu hỏi trong bảng test_questions.");
        }
        return questions;
    }

    private boolean isCorrect(TestQuestion question, String submitted) {
        if (submitted == null || submitted.isBlank()) return false;
        String normalized = submitted.trim();
        String correctKey = question.getCorrectOption() == null ? "" : question.getCorrectOption().trim().toUpperCase();
        String correctText = switch (correctKey) {
            case "A" -> question.getOptionA();
            case "B" -> question.getOptionB();
            case "C" -> question.getOptionC();
            case "D" -> question.getOptionD();
            default -> null;
        };
        return correctKey.equalsIgnoreCase(normalized)
                || (correctText != null && correctText.equalsIgnoreCase(normalized));
    }

    public record PlacementEvaluation(
            LearningTest test,
            int score,
            int total,
            int passScore,
            String level,
            String label
    ) {
        public Map<String, Object> toMap() {
            Map<String, Object> result = new LinkedHashMap<>();
            result.put("success", true);
            result.put("testId", test.getId());
            result.put("score", score);
            result.put("total", total);
            result.put("passScore", passScore);
            result.put("level", level);
            result.put("label", label);
            return result;
        }
    }
}
