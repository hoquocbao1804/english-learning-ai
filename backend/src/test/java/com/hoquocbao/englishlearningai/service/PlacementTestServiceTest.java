package com.hoquocbao.englishlearningai.service;

import com.hoquocbao.englishlearningai.dto.placement.PlacementSubmitRequest;
import com.hoquocbao.englishlearningai.entity.LearningTest;
import com.hoquocbao.englishlearningai.entity.TestQuestion;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.repository.LearningTestRepository;
import com.hoquocbao.englishlearningai.repository.TestQuestionRepository;
import com.hoquocbao.englishlearningai.repository.TestResultRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class PlacementTestServiceTest {
    @Mock LearningTestRepository testRepository;
    @Mock TestQuestionRepository questionRepository;
    @Mock TestResultRepository resultRepository;
    @Mock AuthService authService;
    @Mock NotificationService notificationService;

    private PlacementTestService service;
    private LearningTest test;

    @BeforeEach
    void setUp() {
        service = new PlacementTestService(testRepository, questionRepository, resultRepository, authService, notificationService);
        test = LearningTest.builder()
                .id(1L)
                .title("Placement")
                .duration(20)
                .testType("PLACEMENT")
                .passScore(BigDecimal.ONE)
                .active(true)
                .build();
        when(testRepository.findFirstByTestTypeIgnoreCaseAndActiveTrueOrderByIdAsc("PLACEMENT"))
                .thenReturn(Optional.of(test));
    }

    @Test
    void evaluateLoadsQuestionsFromDatabaseAndAcceptsAnswerText() {
        when(questionRepository.findByTestIdOrderByIdAsc(1L)).thenReturn(List.of(question(10L, "B", "My")));
        PlacementSubmitRequest request = new PlacementSubmitRequest();
        request.setAnswers(Map.of(10, "My"));

        var result = service.evaluate(request);

        assertEquals(1, result.score());
        assertEquals("RECOGNITION", result.level());
        verify(questionRepository).findByTestIdOrderByIdAsc(1L);
    }

    @Test
    void completePersistsTestResultThenUpdatesLearningLevel() {
        when(questionRepository.findByTestIdOrderByIdAsc(1L)).thenReturn(List.of(question(10L, "B", "My")));
        PlacementSubmitRequest request = new PlacementSubmitRequest();
        request.setAnswers(Map.of(10, "B"));
        User user = User.builder().id(7L).fullName("Test User").email("test@example.com").build();

        var result = service.complete(user, request);

        assertEquals("RECOGNITION", result.level());
        ArgumentCaptor<com.hoquocbao.englishlearningai.entity.TestResult> saved = ArgumentCaptor.forClass(com.hoquocbao.englishlearningai.entity.TestResult.class);
        verify(resultRepository).save(saved.capture());
        assertEquals(BigDecimal.ONE, saved.getValue().getScore());
        assertEquals("PASS", saved.getValue().getStatus());
        verify(authService).recordLearningLevel(user, "RECOGNITION", "PLACEMENT_TEST", 1);
        verify(notificationService).createForUser(eq(user), any(String.class), any(String.class));
    }

    private TestQuestion question(Long id, String correctOption, String correctText) {
        return TestQuestion.builder()
                .id(id)
                .test(test)
                .questionText("Question")
                .optionA("I")
                .optionB(correctText)
                .optionC("Me")
                .optionD("Mine")
                .correctOption(correctOption)
                .build();
    }
}
