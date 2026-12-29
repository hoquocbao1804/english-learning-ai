package com.hoquocbao.englishlearningai.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DashboardResponse {
    private String range;
    private LocalDate fromDate;
    private LocalDate toDate;
    private String fullName;
    private String learningLevel;

    private long totalLessonsCompleted;
    private int totalStudyMinutes;
    private long totalExercisesDone;
    private BigDecimal correctAnswerRate;
    private BigDecimal averageScore;
    private int studyStreakDays;

    private long overallCompletedLessons;
    private long overallTotalLessons;
    private BigDecimal overallProgressPercent;

    private List<DailyStudyPoint> studyTimeLast7Days;
    private List<RecentActivity> recentActivities;

    @Getter
    @Setter
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class DailyStudyPoint {
        private LocalDate date;
        private String label;
        private int minutes;
    }

    @Getter
    @Setter
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class RecentActivity {
        private String type;
        private String title;
        private BigDecimal score;
        private Integer durationMinutes;
        private LocalDateTime occurredAt;
    }
}
