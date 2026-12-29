package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.entity.Lesson;
import com.hoquocbao.englishlearningai.entity.Unit;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.repository.LessonRepository;
import com.hoquocbao.englishlearningai.repository.UnitRepository;
import com.hoquocbao.englishlearningai.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/units")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class UnitController {

    private final UnitRepository units;
    private final LessonRepository lessons;
    private final UserRepository users;

    /**
     * Lấy danh sách Unit.
     *
     * Có thể lọc theo:
     * - level được truyền trực tiếp.
     * - level của người dùng thông qua userId.
     */
    @GetMapping
    public ApiResponse<List<Unit>> all(
            @RequestParam(required = false) Long userId,
            @RequestParam(required = false) String level
    ) {
        String resolvedLevel = level;

        // Nếu không truyền level nhưng có userId thì lấy level của user.
        if ((resolvedLevel == null || resolvedLevel.isBlank())
                && userId != null) {

            resolvedLevel = users.findById(userId)
                    .map(User::getLearningLevel)
                    .orElse(null);
        }

        // Lọc Unit theo level.
        if (resolvedLevel != null && !resolvedLevel.isBlank()) {
            return ApiResponse.ok(
                    units.findByLevelIgnoreCaseAndIsActiveTrueOrderBySortOrderAscIdAsc(
                            resolvedLevel.trim().toUpperCase()
                    )
            );
        }

        // Không có level thì lấy toàn bộ Unit đang hoạt động.
        return ApiResponse.ok(
                units.findByIsActiveTrueOrderBySortOrderAscIdAsc()
        );
    }

    /**
     * Lấy danh sách bài học thuộc một Unit.
     *
     * includeDrafts = false:
     * Chỉ lấy bài đã xuất bản.
     *
     * includeDrafts = true:
     * Lấy cả bài nháp và bài đã xuất bản.
     */
    @GetMapping("/{unitId}/lessons")
    public ApiResponse<List<Lesson>> lessonsByUnit(
            @PathVariable Long unitId,
            @RequestParam(defaultValue = "false") boolean includeDrafts
    ) {
        if (includeDrafts) {
            return ApiResponse.ok(
                    lessons.findByUnitIdAndIsActiveTrueOrderBySortOrderAscIdAsc(unitId)
            );
        }

        return ApiResponse.ok(
                lessons.findByUnitIdAndStatusIgnoreCaseAndIsActiveTrueOrderBySortOrderAscIdAsc(
                        unitId,
                        Lesson.STATUS_PUBLISHED
                )
        );
    }
    @PostMapping
    public ApiResponse<Unit> create(@RequestBody Unit input) {
        input.setId(null);
        return ApiResponse.ok("Tạo Unit thành công", units.save(input));
    }

    @PutMapping("/{id}")
    public ApiResponse<Unit> update(@PathVariable Long id, @RequestBody Unit input) {
        Unit unit = units.findById(id).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy Unit"));
        unit.setTitle(input.getTitle());
        unit.setDescription(input.getDescription());
        unit.setLevel(input.getLevel());
        unit.setSortOrder(input.getSortOrder());
        unit.setIsActive(input.getIsActive());
        return ApiResponse.ok("Cập nhật Unit thành công", units.save(unit));
    }

    @DeleteMapping("/{id}")
    public ApiResponse<?> disable(@PathVariable Long id) {
        Unit unit = units.findById(id).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy Unit"));
        unit.setIsActive(false);
        units.save(unit);
        return ApiResponse.ok("Đã disable Unit", null);
    }

}
