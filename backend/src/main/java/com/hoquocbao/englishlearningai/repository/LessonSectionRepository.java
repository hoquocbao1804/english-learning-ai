package com.hoquocbao.englishlearningai.repository;
import com.hoquocbao.englishlearningai.entity.LessonSection;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface LessonSectionRepository extends JpaRepository<LessonSection,Long>{ List<LessonSection> findByLessonIdOrderBySortOrderAscIdAsc(Long lessonId); }
