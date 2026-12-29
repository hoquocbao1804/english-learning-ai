package com.hoquocbao.englishlearningai.repository;

import com.hoquocbao.englishlearningai.entity.Dictionary;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface DictionaryRepository extends JpaRepository<Dictionary, Long> {
    List<Dictionary> findByWordContainingIgnoreCase(String word);
}