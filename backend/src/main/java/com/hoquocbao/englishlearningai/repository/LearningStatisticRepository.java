package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.LearningStatistic;
import org.springframework.data.jpa.repository.JpaRepository;
import java.time.LocalDate; import java.util.*;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;


public interface LearningStatisticRepository extends JpaRepository<LearningStatistic, Long> {
    Optional<LearningStatistic> findByUserIdAndStatisticDate(Long userId, LocalDate statisticDate);
    List<LearningStatistic> findByUserIdAndStatisticDateBetweenOrderByStatisticDateAsc(Long userId, LocalDate from, LocalDate to);
    List<LearningStatistic> findByUserIdOrderByStatisticDateDesc(Long userId);

    long countByStatisticDateGreaterThanEqual(LocalDate date);

    @Query("SELECT COALESCE(SUM(l.totalStudyMinutes), 0) FROM LearningStatistic l WHERE l.statisticDate >= :date")
    Integer sumStudyMinutesFrom(@Param("date") LocalDate date);

    @Query("SELECT COALESCE(SUM(l.totalLessonsCompleted), 0) FROM LearningStatistic l WHERE l.statisticDate >= :date")
    Integer sumCompletedLessonsFrom(@Param("date") LocalDate date);

    @Query("""
    SELECT new map(
        FUNCTION('DATE_FORMAT', l.statisticDate, '%d/%m') as label,
        COALESCE(SUM(l.totalExercisesDone), 0) as value
    )
    FROM LearningStatistic l
    WHERE l.statisticDate BETWEEN :fromDate AND :toDate
    GROUP BY l.statisticDate
    ORDER BY l.statisticDate
""")
    List<Map<String, Object>> getWeeklySessions(
            @Param("fromDate") LocalDate fromDate,
            @Param("toDate") LocalDate toDate
    );


}
