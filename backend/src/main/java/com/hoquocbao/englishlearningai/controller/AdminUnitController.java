package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.entity.Unit;
import com.hoquocbao.englishlearningai.repository.UnitRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.Comparator;
import java.util.List;

@RestController
@RequestMapping("/api/admin/units")
@RequiredArgsConstructor
public class AdminUnitController {
    private final UnitRepository unitRepository;

    @GetMapping
    public ApiResponse<List<Unit>> all() {
        return ApiResponse.ok(unitRepository.findAll().stream()
                .sorted(Comparator.comparing((Unit u) -> u.getSortOrder() == null ? 0 : u.getSortOrder())
                        .thenComparing(Unit::getId))
                .toList());
    }
}
