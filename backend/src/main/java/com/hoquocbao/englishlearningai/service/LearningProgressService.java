package com.hoquocbao.englishlearningai.service;

import com.hoquocbao.englishlearningai.dto.HistoryRequest;
import com.hoquocbao.englishlearningai.entity.Exercise;
import com.hoquocbao.englishlearningai.entity.ExerciseResult;
import com.hoquocbao.englishlearningai.entity.LearningDocument;
import com.hoquocbao.englishlearningai.entity.LearningHistory;
import com.hoquocbao.englishlearningai.entity.LearningStatistic;
import com.hoquocbao.englishlearningai.entity.Lesson;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.entity.UserLessonProgress;
import com.hoquocbao.englishlearningai.repository.ExerciseRepository;
import com.hoquocbao.englishlearningai.repository.ExerciseResultRepository;
import com.hoquocbao.englishlearningai.repository.LearningDocumentRepository;
import com.hoquocbao.englishlearningai.repository.LearningHistoryRepository;
import com.hoquocbao.englishlearningai.repository.LearningStatisticRepository;
import com.hoquocbao.englishlearningai.repository.LessonRepository;
import com.hoquocbao.englishlearningai.repository.UserLessonProgressRepository;
import com.hoquocbao.englishlearningai.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class LearningProgressService {

    private final UserRepository userRepository;
    private final LessonRepository lessonRepository;
    private final LearningDocumentRepository documentRepository;
    private final LearningHistoryRepository historyRepository;
    private final LearningStatisticRepository statisticRepository;
    private final ExerciseRepository exerciseRepository;
    private final ExerciseResultRepository exerciseResultRepository;

    // Repository mới dùng để lưu tiến độ từng bài
    private final UserLessonProgressRepository progressRepository;

    /*
     * Lưu lịch sử học tập.
     */
    public LearningHistory saveHistory(User user, HistoryRequest request) {

        if (user == null || user.getId() == null) {
            throw new IllegalArgumentException("Bạn cần đăng nhập");
        }

        Lesson lesson = request.getLessonId() == null
                ? null
                : lessonRepository.findById(request.getLessonId())
                .orElse(null);

        LearningDocument document = request.getDocumentId() == null
                ? null
                : documentRepository.findById(request.getDocumentId())
                .orElse(null);

        LearningHistory history = LearningHistory.builder()
                .user(user)
                .lesson(lesson)
                .document(document)
                .activityType(
                        Optional.ofNullable(request.getActivityType())
                                .orElse("LESSON")
                )
                .durationMinutes(
                        Optional.ofNullable(
                                request.getDurationMinutes()
                        ).orElse(0)
                )
                .progressPercent(
                        BigDecimal.valueOf(
                                Optional.ofNullable(
                                        request.getProgressPercent()
                                ).orElse(0.0)
                        )
                )
                .build();

        LearningHistory saved = historyRepository.save(history);

        addStudyMinutes(
                user,
                LocalDate.now(),
                saved.getDurationMinutes()
        );

        return saved;
    }

    /*
     * Lấy lịch sử học của người dùng.
     */
    public List<LearningHistory> histories(Long userId) {
        return historyRepository
                .findByUserIdOrderByLearnedAtDesc(userId);
    }

    /*
     * Lấy thống kê theo ngày, tuần hoặc tháng.
     */
    public List<LearningStatistic> statistics(
            Long userId,
            String range
    ) {
        LocalDate toDate = LocalDate.now();
        LocalDate fromDate;

        if ("month".equalsIgnoreCase(range)) {
            fromDate = toDate.minusDays(30);
        } else if ("week".equalsIgnoreCase(range)) {
            fromDate = toDate.minusDays(7);
        } else {
            fromDate = toDate;
        }

        return statisticRepository
                .findByUserIdAndStatisticDateBetweenOrderByStatisticDateAsc(
                        userId,
                        fromDate,
                        toDate
                );
    }

    /*
     * Lấy toàn bộ tiến độ bài học của người dùng đang đăng nhập.
     *
     * Đây là phương thức đang bị báo cannot find symbol.
     */
    public List<UserLessonProgress> lessonProgress(User user) {

        if (user == null || user.getId() == null) {
            throw new IllegalArgumentException(
                    "Không xác định được người dùng"
            );
        }

        return progressRepository.findByUserId(user.getId());
    }

    /*
     * Tạo mới hoặc cập nhật tiến độ một bài học.
     */
    public UserLessonProgress updateLessonProgress(
            User user,
            Long lessonId,
            Double progressPercent,
            Double score,
            Long lastSectionId
    ) {
        if (user == null || user.getId() == null) {
            throw new IllegalArgumentException(
                    "Bạn cần đăng nhập để lưu tiến độ"
            );
        }

        Lesson lesson = lessonRepository.findById(lessonId)
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Không tìm thấy bài học"
                        )
                );

        /*
         * Mỗi user chỉ có một bản ghi tiến độ cho mỗi bài.
         * Nếu chưa có thì tạo mới.
         */
        UserLessonProgress progress = progressRepository
                .findByUserIdAndLessonId(
                        user.getId(),
                        lessonId
                )
                .orElseGet(() ->
                        UserLessonProgress.builder()
                                .user(user)
                                .lesson(lesson)
                                .status("NOT_STARTED")
                                .progressPercent(BigDecimal.ZERO)
                                .bestScore(BigDecimal.ZERO)
                                .attemptCount(0)
                                .build()
                );

        BigDecimal oldProgress =
                progress.getProgressPercent() == null
                        ? BigDecimal.ZERO
                        : progress.getProgressPercent();

        double requestedProgress =
                progressPercent == null
                        ? oldProgress.doubleValue()
                        : progressPercent;

        /*
         * Chỉ cho phép tiến độ từ 0 đến 100.
         */
        double safeProgress = Math.max(
                0,
                Math.min(100, requestedProgress)
        );

        BigDecimal newProgress =
                BigDecimal.valueOf(safeProgress);

        /*
         * Ghi thời điểm bắt đầu khi học lần đầu.
         */
        if (progress.getStartedAt() == null) {
            progress.setStartedAt(LocalDateTime.now());
        }

        progress.setProgressPercent(newProgress);
        progress.setLastSectionId(lastSectionId);
        progress.setLastAccessedAt(LocalDateTime.now());

        if (newProgress.compareTo(
                BigDecimal.valueOf(100)
        ) >= 0) {
            progress.setStatus("COMPLETED");

            if (progress.getCompletedAt() == null) {
                progress.setCompletedAt(
                        LocalDateTime.now()
                );
            }
        } else if (newProgress.compareTo(
                BigDecimal.ZERO
        ) > 0) {
            progress.setStatus("IN_PROGRESS");
        } else {
            progress.setStatus("NOT_STARTED");
        }

        /*
         * Nếu request có điểm thì cập nhật điểm cao nhất
         * và tăng số lần làm bài.
         */
        if (score != null) {
            BigDecimal newScore =
                    BigDecimal.valueOf(score);

            BigDecimal bestScore =
                    progress.getBestScore() == null
                            ? BigDecimal.ZERO
                            : progress.getBestScore();

            if (newScore.compareTo(bestScore) > 0) {
                progress.setBestScore(newScore);
            }

            int attempts =
                    progress.getAttemptCount() == null
                            ? 0
                            : progress.getAttemptCount();

            progress.setAttemptCount(attempts + 1);
        }

        /*
         * Chỉ cộng thống kê hoàn thành khi bài chuyển
         * từ dưới 100% lên 100%.
         */
        boolean newlyCompleted =
                oldProgress.compareTo(
                        BigDecimal.valueOf(100)
                ) < 0
                        &&
                        newProgress.compareTo(
                                BigDecimal.valueOf(100)
                        ) >= 0;

        if (newlyCompleted) {
            addLessonCompleted(
                    user,
                    LocalDate.now()
            );
        }

        return progressRepository.save(progress);
    }

    /*
     * Cập nhật kết quả làm bài tập trong ngày.
     */
    public void addExerciseResult(
            User user,
            boolean correct,
            BigDecimal score
    ) {
        LearningStatistic statistic =
                getOrCreate(user, LocalDate.now());

        int previousTotal =
                number(statistic.getTotalExercisesDone());

        int newTotal = previousTotal + 1;

        statistic.setTotalExercisesDone(newTotal);

        if (correct) {
            statistic.setTotalCorrectAnswers(
                    number(
                            statistic.getTotalCorrectAnswers()
                    ) + 1
            );
        }

        BigDecimal oldAverage =
                statistic.getAverageScore() == null
                        ? BigDecimal.ZERO
                        : statistic.getAverageScore();

        BigDecimal safeScore =
                score == null
                        ? BigDecimal.ZERO
                        : score;

        BigDecimal totalScore =
                oldAverage
                        .multiply(
                                BigDecimal.valueOf(previousTotal)
                        )
                        .add(safeScore);

        statistic.setAverageScore(
                totalScore.divide(
                        BigDecimal.valueOf(newTotal),
                        2,
                        RoundingMode.HALF_UP
                )
        );

        statisticRepository.save(statistic);
    }

    /**
     * Cập nhật bestScore/attemptCount khi người dùng vừa hoàn thành đủ một nhóm
     * exercise của lesson. Một lượt chỉ được ghi nhận khi cửa sổ N kết quả gần
     * nhất chứa đủ N exercise khác nhau của lesson, nhờ đó reload hoặc bấm lại
     * một câu không làm tăng attemptCount sai.
     */
    public void updateExerciseGroupProgress(User user, Long lessonId) {
        if (user == null || user.getId() == null || lessonId == null) {
            return;
        }

        List<Exercise> activeExercises = exerciseRepository
                .findByLessonIdAndIsActiveTrueOrderBySortOrderAscIdAsc(lessonId);

        int groupSize = activeExercises.size();
        if (groupSize == 0) {
            return;
        }

        Lesson lesson = lessonRepository.findById(lessonId).orElse(null);
        if (lesson == null) {
            return;
        }

        UserLessonProgress progress = progressRepository
                .findByUserIdAndLessonId(user.getId(), lessonId)
                .orElseGet(() -> UserLessonProgress.builder()
                        .user(user)
                        .lesson(lesson)
                        .status("IN_PROGRESS")
                        .progressPercent(BigDecimal.ZERO)
                        .bestScore(BigDecimal.ZERO)
                        .attemptCount(0)
                        .startedAt(LocalDateTime.now())
                        .build());

        int completedAttempts = number(progress.getAttemptCount());
        List<ExerciseResult> lessonResults = exerciseResultRepository
                .findByUserIdAndExerciseLessonIdOrderBySubmittedAtDesc(user.getId(), lessonId);

        // Không thể hoàn thành lượt tiếp theo nếu chưa có đủ số lần submit tối thiểu.
        int minimumResultsForNextAttempt = (completedAttempts + 1) * groupSize;
        if (lessonResults.size() < minimumResultsForNextAttempt) {
            if (progress.getId() == null) {
                progressRepository.save(progress);
            }
            return;
        }

        List<ExerciseResult> latestGroup = lessonResults.subList(0, groupSize);
        Set<Long> distinctExerciseIds = new HashSet<>();
        BigDecimal totalScore = BigDecimal.ZERO;

        for (ExerciseResult result : latestGroup) {
            if (result.getExercise() != null && result.getExercise().getId() != null) {
                distinctExerciseIds.add(result.getExercise().getId());
            }
            totalScore = totalScore.add(result.getScore() == null ? BigDecimal.ZERO : result.getScore());
        }

        Set<Long> activeExerciseIds = new HashSet<>();
        for (Exercise exercise : activeExercises) {
            activeExerciseIds.add(exercise.getId());
        }

        if (distinctExerciseIds.size() != groupSize || !distinctExerciseIds.containsAll(activeExerciseIds)) {
            if (progress.getId() == null) {
                progressRepository.save(progress);
            }
            return;
        }

        BigDecimal groupScore = totalScore.divide(
                BigDecimal.valueOf(groupSize),
                2,
                RoundingMode.HALF_UP
        );

        BigDecimal oldBest = progress.getBestScore() == null
                ? BigDecimal.ZERO
                : progress.getBestScore();

        if (groupScore.compareTo(oldBest) > 0) {
            progress.setBestScore(groupScore);
        }

        progress.setAttemptCount(completedAttempts + 1);
        if (progress.getStartedAt() == null) {
            progress.setStartedAt(LocalDateTime.now());
        }
        if (progress.getStatus() == null || "NOT_STARTED".equalsIgnoreCase(progress.getStatus())) {
            progress.setStatus("IN_PROGRESS");
        }
        progress.setLastAccessedAt(LocalDateTime.now());
        progressRepository.save(progress);
    }

    /*
     * Cộng thời gian học trong ngày.
     */
    public void addStudyMinutes(
            User user,
            LocalDate date,
            Integer minutes
    ) {
        LearningStatistic statistic =
                getOrCreate(user, date);

        int safeMinutes =
                minutes == null ? 0 : minutes;

        statistic.setTotalStudyMinutes(
                number(
                        statistic.getTotalStudyMinutes()
                ) + safeMinutes
        );

        statisticRepository.save(statistic);
    }

    /*
     * Cộng số bài hoàn thành trong ngày.
     */
    public void addLessonCompleted(
            User user,
            LocalDate date
    ) {
        LearningStatistic statistic =
                getOrCreate(user, date);

        statistic.setTotalLessonsCompleted(
                number(
                        statistic.getTotalLessonsCompleted()
                ) + 1
        );

        statisticRepository.save(statistic);
    }

    /*
     * Tìm thống kê của user trong ngày.
     * Nếu chưa có thì tạo mới.
     */
    private LearningStatistic getOrCreate(
            User user,
            LocalDate date
    ) {
        return statisticRepository
                .findByUserIdAndStatisticDate(
                        user.getId(),
                        date
                )
                .orElseGet(() ->
                        statisticRepository.save(
                                LearningStatistic.builder()
                                        .user(user)
                                        .statisticDate(date)
                                        .totalLessonsCompleted(0)
                                        .totalExercisesDone(0)
                                        .totalCorrectAnswers(0)
                                        .totalStudyMinutes(0)
                                        .averageScore(BigDecimal.ZERO)
                                        .build()
                        )
                );
    }

    /*
     * Chuyển Integer null thành 0.
     */
    private int number(Integer value) {
        return value == null ? 0 : value;
    }
}