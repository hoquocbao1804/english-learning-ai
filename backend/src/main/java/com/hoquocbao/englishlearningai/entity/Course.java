package com.hoquocbao.englishlearningai.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;

@Entity @Table(name="courses")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Course {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @Column(nullable=false) private String title;
 @Column(columnDefinition="TEXT") private String description;
 private String level;
 @Column(name="thumbnail_url") private String thumbnailUrl;
 private String status;
 @Column(name="sort_order") private Integer sortOrder;
 @Column(name="is_active") private Boolean isActive;
 @Column(name="created_at") private LocalDateTime createdAt;
 @Column(name="updated_at") private LocalDateTime updatedAt;
 @PrePersist void create(){ createdAt=updatedAt=LocalDateTime.now(); if(level==null)level="BEGINNER"; if(status==null)status="DRAFT"; if(sortOrder==null)sortOrder=0; if(isActive==null)isActive=true; }
 @PreUpdate void update(){ updatedAt=LocalDateTime.now(); }
}
