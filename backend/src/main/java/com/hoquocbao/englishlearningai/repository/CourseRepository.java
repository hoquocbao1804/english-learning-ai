package com.hoquocbao.englishlearningai.repository;
import com.hoquocbao.englishlearningai.entity.Course;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface CourseRepository extends JpaRepository<Course,Long>{ List<Course> findByIsActiveTrueOrderBySortOrderAscIdAsc(); }
