package com.hoquocbao.englishlearningai.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;

@Entity @Table(name="lesson_sections")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class LessonSection {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @JsonIgnore @ManyToOne(optional=false) @JoinColumn(name="lesson_id") private Lesson lesson;
 @Column(name="section_type",nullable=false) private String sectionType;
 private String title;
 @Column(columnDefinition="LONGTEXT") private String content;
 @Column(name="media_url",length=1000) private String mediaUrl;
 @Column(name="sort_order") private Integer sortOrder;
 @Column(name="is_required") private Boolean isRequired;
 @Column(name="created_at") private LocalDateTime createdAt;
 @Column(name="updated_at") private LocalDateTime updatedAt;
 @PrePersist void create(){ createdAt=updatedAt=LocalDateTime.now(); normalize(); }
 @PreUpdate void update(){ updatedAt=LocalDateTime.now(); normalize(); }
 private void normalize(){ if(sectionType==null)sectionType="CONTENT"; sectionType=sectionType.toUpperCase(); if(sortOrder==null)sortOrder=0; if(isRequired==null)isRequired=true; }
}
