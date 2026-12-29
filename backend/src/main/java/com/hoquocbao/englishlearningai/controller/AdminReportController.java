package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.entity.LearningHistory;
import com.hoquocbao.englishlearningai.entity.UserLessonProgress;
import com.hoquocbao.englishlearningai.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;
import java.time.*;
import java.time.temporal.ChronoUnit;
import java.util.*;

@RestController
@RequestMapping("/api/admin/reports")
@RequiredArgsConstructor
public class AdminReportController {
    private final LearningHistoryRepository historyRepository;
    private final UserLessonProgressRepository progressRepository;
    private final UserRepository userRepository;
    private final LessonRepository lessonRepository;

    @GetMapping
    public ApiResponse<Map<String,Object>> report(@RequestParam(defaultValue="month") String range) {
        LocalDate today = LocalDate.now();
        LocalDate from = switch (range.toLowerCase(Locale.ROOT)) {
            case "day" -> today;
            case "week" -> today.minusDays(6);
            default -> today.withDayOfMonth(1);
        };
        LocalDateTime fromDt = from.atStartOfDay();
        List<LearningHistory> histories = historyRepository.findAll().stream().filter(h -> h.getLearnedAt()!=null && !h.getLearnedAt().isBefore(fromDt)).toList();
        List<UserLessonProgress> progress = progressRepository.findAll();
        long totalPublished = lessonRepository.findByStatusIgnoreCaseAndIsActiveTrueOrderByUpdatedAtDesc("PUBLISHED").size();
        long completed = progress.stream().filter(p -> "COMPLETED".equalsIgnoreCase(p.getStatus())).count();
        long possible = totalPublished * Math.max(1, userRepository.count());
        double completionRate = possible == 0 ? 0d : Math.min(100d, completed * 100d / possible);
        long minutes = histories.stream().map(LearningHistory::getDurationMinutes).filter(Objects::nonNull).mapToLong(Integer::longValue).sum();
        long sessions = histories.size();
        long newLearners = userRepository.countByCreatedAtAfter(fromDt);
        long days = Math.max(1, ChronoUnit.DAYS.between(from, today) + 1);

        Map<LocalDate, long[]> daily = new TreeMap<>();
        for (LocalDate d = from; !d.isAfter(today); d=d.plusDays(1)) daily.put(d,new long[3]);
        histories.forEach(h -> { long[] a=daily.get(h.getLearnedAt().toLocalDate()); if(a!=null){a[0]++; if(h.getProgressPercent()!=null && h.getProgressPercent().doubleValue()>=100)a[1]++;}});
        userRepository.findAll().forEach(u -> { if(u.getCreatedAt()!=null){long[] a=daily.get(u.getCreatedAt().toLocalDate()); if(a!=null)a[2]++;}});
        List<Map<String,Object>> series = new ArrayList<>();
        daily.forEach((d,a)->series.add(Map.of("date",d.toString(),"sessions",a[0],"completed",a[1],"newLearners",a[2])));

        Map<String,Object> out=new LinkedHashMap<>();
        out.put("range",range); out.put("sessions",sessions); out.put("completionRate",Math.round(completionRate*10)/10.0);
        out.put("newLearners",newLearners); out.put("averageMinutesPerDay",Math.round((double)minutes/days)); out.put("series",series);
        out.put("levelDistribution", List.of(
                Map.of("level","BEGINNER","count",userRepository.countByLearningLevel("BEGINNER")),
                Map.of("level","RECOGNITION","count",userRepository.countByLearningLevel("RECOGNITION"))));
        out.put("lessonCompletion", List.of(
                Map.of("status","COMPLETED","count",progress.stream().filter(p->"COMPLETED".equalsIgnoreCase(p.getStatus())).count()),
                Map.of("status","IN_PROGRESS","count",progress.stream().filter(p->"IN_PROGRESS".equalsIgnoreCase(p.getStatus())).count()),
                Map.of("status","NOT_STARTED","count",progress.stream().filter(p->p.getStatus()==null||"NOT_STARTED".equalsIgnoreCase(p.getStatus())).count())));
        return ApiResponse.ok(out);
    }
}
