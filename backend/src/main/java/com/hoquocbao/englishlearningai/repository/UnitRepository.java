package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.Unit;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface UnitRepository extends JpaRepository<Unit, Long> {
    List<Unit> findByIsActiveTrueOrderBySortOrderAscIdAsc();
    List<Unit> findByLevelIgnoreCaseAndIsActiveTrueOrderBySortOrderAscIdAsc(String level);
}
