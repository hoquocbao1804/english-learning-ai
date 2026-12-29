package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.Lesson;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface LessonRepository extends JpaRepository<Lesson, Long> {

    long countByStatusIgnoreCaseAndIsActiveTrue(String status);

    long countByLevelIgnoreCaseAndStatusIgnoreCaseAndIsActiveTrue(String level, String status);

    List<Lesson> findByIsActiveTrueOrderByUpdatedAtDesc();

    List<Lesson> findByStatusIgnoreCaseAndIsActiveTrueOrderByUpdatedAtDesc(
            String status
    );

    List<Lesson> findByLevelIgnoreCaseAndStatusIgnoreCaseAndIsActiveTrueOrderByUpdatedAtDesc(
            String level,
            String status
    );

    List<Lesson> findByLevelIgnoreCaseAndIsActiveTrueOrderByUpdatedAtDesc(
            String level
    );

    List<Lesson> findByUnitIdAndIsActiveTrueOrderBySortOrderAscIdAsc(
            Long unitId
    );

    List<Lesson> findByUnitIdAndStatusIgnoreCaseAndIsActiveTrueOrderBySortOrderAscIdAsc(
            Long unitId,
            String status
    );

    boolean existsByUnitIdAndSortOrder(Long unitId, Integer sortOrder);

    boolean existsByUnitIdAndSortOrderAndIdNot(Long unitId, Integer sortOrder, Long id);

    @org.springframework.data.jpa.repository.Query(
            "select coalesce(max(l.sortOrder), 0) from Lesson l where l.unitId = :unitId")
    int findMaxSortOrderByUnitId(@org.springframework.data.repository.query.Param("unitId") Long unitId);
}