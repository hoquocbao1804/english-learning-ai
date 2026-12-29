package com.hoquocbao.englishlearningai.service;

import com.hoquocbao.englishlearningai.dto.DashboardResponse;
import com.hoquocbao.englishlearningai.entity.ExerciseResult;
import com.hoquocbao.englishlearningai.entity.LearningHistory;
import com.hoquocbao.englishlearningai.entity.LearningStatistic;
import com.hoquocbao.englishlearningai.entity.Lesson;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.entity.UserLessonProgress;
import com.hoquocbao.englishlearningai.repository.ExerciseResultRepository;
import com.hoquocbao.englishlearningai.repository.LearningHistoryRepository;
import com.hoquocbao.englishlearningai.repository.LearningStatisticRepository;
import com.hoquocbao.englishlearningai.repository.LessonRepository;
import com.hoquocbao.englishlearningai.repository.UserLessonProgressRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.TextStyle;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class DashboardService {
    private final LearningStatisticRepository learningStatisticRepository;
    private final UserLessonProgressRepository userLessonProgressRepository;
    private final LearningHistoryRepository learningHistoryRepository;
    private final ExerciseResultRepository exerciseResultRepository;
    private final LessonRepository lessonRepository;

    @Transactional(readOnly = true)
    public DashboardResponse getDashboard(User user, String rawRange) {
        String range = normalizeRange(rawRange);
        LocalDate today = LocalDate.now();
        LocalDate fromDate = switch (range) {
            case "day" -> today;
            case "month" -> today.minusDays(29);
            default -> today.minusDays(6);
        };
        LocalDateTime from = fromDate.atStartOfDay();
        LocalDateTime to = today.atTime(LocalTime.MAX);

        List<UserLessonProgress> progressInRange = userLessonProgressRepository
                .findByUserIdAndCompletedAtBetween(user.getId(), from, to);
        long completedInRange = progressInRange.stream()
                .filter(this::isCompleted)
                .count();

        List<LearningHistory> historiesInRange = learningHistoryRepository
                .findByUserIdAndLearnedAtBetweenOrderByLearnedAtAsc(user.getId(), from, to);
        int historyMinutes = historiesInRange.stream()
                .map(LearningHistory::getDurationMinutes)
                .filter(v -> v != null && v > 0)
                .mapToInt(Integer::intValue)
                .sum();

        List<LearningStatistic> statisticsInRange = learningStatisticRepository
                .findByUserIdAndStatisticDateBetweenOrderByStatisticDateAsc(user.getId(), fromDate, today);
        int statisticMinutes = statisticsInRange.stream()
                .map(LearningStatistic::getTotalStudyMinutes)
                .filter(v -> v != null && v > 0)
                .mapToInt(Integer::intValue)
                .sum();
        int totalStudyMinutes = historyMinutes > 0 ? historyMinutes : statisticMinutes;

        List<ExerciseResult> exerciseResults = exerciseResultRepository
                .findByUserIdAndSubmittedAtBetweenOrderBySubmittedAtDesc(user.getId(), from, to);
        long exerciseCount = exerciseResults.size();
        long answered = exerciseResults.stream().filter(r -> r.getIsCorrect() != null).count();
        long correct = exerciseResults.stream().filter(r -> Boolean.TRUE.equals(r.getIsCorrect())).count();
        BigDecimal correctRate = answered == 0
                ? BigDecimal.ZERO
                : BigDecimal.valueOf(correct * 100.0 / answered).setScale(2, RoundingMode.HALF_UP);
        BigDecimal averageScore = averageScore(exerciseResults);

        List<UserLessonProgress> allProgress = userLessonProgressRepository.findByUserId(user.getId());
        long overallCompleted = allProgress.stream().filter(this::isCompleted).count();
        long overallTotal = countAvailableLessons(user.getLearningLevel());
        BigDecimal overallPercent = overallTotal == 0
                ? BigDecimal.ZERO
                : BigDecimal.valueOf(overallCompleted * 100.0 / overallTotal)
                    .min(new BigDecimal("100.00"))
                    .setScale(2, RoundingMode.HALF_UP);

        return DashboardResponse.builder()
                .range(range)
                .fromDate(fromDate)
                .toDate(today)
                .fullName(user.getFullName())
                .learningLevel(user.getLearningLevel())
                .totalLessonsCompleted(completedInRange)
                .totalStudyMinutes(totalStudyMinutes)
                .totalExercisesDone(exerciseCount)
                .correctAnswerRate(correctRate)
                .averageScore(averageScore)
                .studyStreakDays(calculateStudyStreak(user.getId(), today))
                .overallCompletedLessons(overallCompleted)
                .overallTotalLessons(overallTotal)
                .overallProgressPercent(overallPercent)
                .studyTimeLast7Days(buildLast7Days(user.getId(), today))
                .recentActivities(buildRecentActivities(user.getId()))
                .build();
    }

    private String normalizeRange(String range) {
        if (range == null || range.isBlank()) return "week";
        String normalized = range.trim().toLowerCase(Locale.ROOT);
        if (!Set.of("day", "week", "month").contains(normalized)) {
            throw new IllegalArgumentException("range chỉ nhận day, week hoặc month");
        }
        return normalized;
    }

    private boolean isCompleted(UserLessonProgress progress) {
        return progress != null
                && "COMPLETED".equalsIgnoreCase(progress.getStatus())
                && progress.getCompletedAt() != null;
    }

    private BigDecimal averageScore(List<ExerciseResult> results) {
        List<BigDecimal> scores = results.stream()
                .map(ExerciseResult::getScore)
                .filter(score -> score != null)
                .toList();
        if (scores.isEmpty()) return BigDecimal.ZERO;
        BigDecimal sum = scores.stream().reduce(BigDecimal.ZERO, BigDecimal::add);
        return sum.divide(BigDecimal.valueOf(scores.size()), 2, RoundingMode.HALF_UP);
    }

    private long countAvailableLessons(String learningLevel) {
        if (learningLevel == null || learningLevel.isBlank()) {
            return lessonRepository.countByStatusIgnoreCaseAndIsActiveTrue(Lesson.STATUS_PUBLISHED);
        }
        return lessonRepository.countByLevelIgnoreCaseAndStatusIgnoreCaseAndIsActiveTrue(
                learningLevel, Lesson.STATUS_PUBLISHED);
    }

    private List<DashboardResponse.DailyStudyPoint> buildLast7Days(Long userId, LocalDate today) {
        LocalDate start = today.minusDays(6);
        LocalDateTime from = start.atStartOfDay();
        LocalDateTime to = today.atTime(LocalTime.MAX);

        Map<LocalDate, Integer> historyMinutes = new HashMap<>();
        learningHistoryRepository.findByUserIdAndLearnedAtBetweenOrderByLearnedAtAsc(userId, from, to)
                .forEach(h -> {
                    if (h.getLearnedAt() != null) {
                        int minutes = h.getDurationMinutes() == null ? 0 : Math.max(h.getDurationMinutes(), 0);
                        historyMinutes.merge(h.getLearnedAt().toLocalDate(), minutes, Integer::sum);
                    }
                });

        Map<LocalDate, Integer> statisticMinutes = new HashMap<>();
        learningStatisticRepository.findByUserIdAndStatisticDateBetweenOrderByStatisticDateAsc(userId, start, today)
                .forEach(s -> statisticMinutes.put(
                        s.getStatisticDate(),
                        s.getTotalStudyMinutes() == null ? 0 : Math.max(s.getTotalStudyMinutes(), 0)));

        Locale vi = Locale.forLanguageTag("vi-VN");
        List<DashboardResponse.DailyStudyPoint> points = new ArrayList<>();
        for (int i = 0; i < 7; i++) {
            LocalDate date = start.plusDays(i);
            int minutes = historyMinutes.containsKey(date)
                    ? historyMinutes.get(date)
                    : statisticMinutes.getOrDefault(date, 0);
            String label = date.getDayOfWeek().getDisplayName(TextStyle.SHORT, vi);
            points.add(DashboardResponse.DailyStudyPoint.builder()
                    .date(date)
                    .label(label)
                    .minutes(minutes)
                    .build());
        }
        return points;
    }

    private int calculateStudyStreak(Long userId, LocalDate today) {
        Set<LocalDate> activeDates = new HashSet<>();

        learningHistoryRepository.findByUserIdOrderByLearnedAtDesc(userId).forEach(h -> {
            if (h.getLearnedAt() != null) activeDates.add(h.getLearnedAt().toLocalDate());
        });
        exerciseResultRepository.findByUserIdOrderBySubmittedAtDesc(userId).forEach(r -> {
            if (r.getSubmittedAt() != null) activeDates.add(r.getSubmittedAt().toLocalDate());
        });
        userLessonProgressRepository.findByUserId(userId).forEach(p -> {
            if (p.getLastAccessedAt() != null) activeDates.add(p.getLastAccessedAt().toLocalDate());
            if (p.getCompletedAt() != null) activeDates.add(p.getCompletedAt().toLocalDate());
        });
        learningStatisticRepository.findByUserIdOrderByStatisticDateDesc(userId).forEach(s -> {
            boolean hasActivity = value(s.getTotalStudyMinutes()) > 0
                    || value(s.getTotalExercisesDone()) > 0
                    || value(s.getTotalLessonsCompleted()) > 0;
            if (hasActivity && s.getStatisticDate() != null) activeDates.add(s.getStatisticDate());
        });

        LocalDate cursor;
        if (activeDates.contains(today)) cursor = today;
        else if (activeDates.contains(today.minusDays(1))) cursor = today.minusDays(1);
        else return 0;

        int streak = 0;
        while (activeDates.contains(cursor)) {
            streak++;
            cursor = cursor.minusDays(1);
        }
        return streak;
    }

    private int value(Integer value) {
        return value == null ? 0 : value;
    }

    private List<DashboardResponse.RecentActivity> buildRecentActivities(Long userId) {
        List<DashboardResponse.RecentActivity> activities = new ArrayList<>();

        learningHistoryRepository.findTop10ByUserIdOrderByLearnedAtDesc(userId).forEach(h ->
                activities.add(DashboardResponse.RecentActivity.builder()
                        .type(h.getActivityType() == null ? "LEARNING" : h.getActivityType())
                        .title(resolveHistoryTitle(h))
                        .score(h.getProgressPercent())
                        .durationMinutes(h.getDurationMinutes())
                        .occurredAt(h.getLearnedAt())
                        .build()));

        exerciseResultRepository.findTop10ByUserIdOrderBySubmittedAtDesc(userId).forEach(r ->
                activities.add(DashboardResponse.RecentActivity.builder()
                        .type("EXERCISE")
                        .title(resolveExerciseTitle(r))
                        .score(r.getScore())
                        .occurredAt(r.getSubmittedAt())
                        .build()));

        userLessonProgressRepository.findTop10ByUserIdAndStatusIgnoreCaseOrderByCompletedAtDesc(userId, "COMPLETED")
                .forEach(p -> activities.add(DashboardResponse.RecentActivity.builder()
                        .type("LESSON_COMPLETED")
                        .title(p.getLesson() != null ? p.getLesson().getTitle() : "Hoàn thành bài học")
                        .score(p.getBestScore())
                        .occurredAt(p.getCompletedAt())
                        .build()));

        return activities.stream()
                .filter(a -> a.getOccurredAt() != null)
                .sorted(Comparator.comparing(DashboardResponse.RecentActivity::getOccurredAt).reversed())
                .limit(5)
                .toList();
    }

    private String resolveHistoryTitle(LearningHistory history) {
        if (history.getLesson() != null && history.getLesson().getTitle() != null) {
            return history.getLesson().getTitle();
        }
        if (history.getDocument() != null && history.getDocument().getTitle() != null) {
            return history.getDocument().getTitle();
        }
        return history.getActivityType() == null ? "Hoạt động học tập" : history.getActivityType();
    }

    private String resolveExerciseTitle(ExerciseResult result) {
        if (result.getExercise() != null
                && result.getExercise().getLesson() != null
                && result.getExercise().getLesson().getTitle() != null) {
            return result.getExercise().getLesson().getTitle();
        }
        return "Làm bài tập";
    }
}
