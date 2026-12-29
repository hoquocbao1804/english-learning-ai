package com.hoquocbao.englishlearningai.entity;

import jakarta.persistence.*; import lombok.*; import java.time.LocalDateTime;
@Entity
@Table(name="customer_reviews", indexes = {
 @Index(name="idx_customer_reviews_status_created", columnList="status,created_at"),
 @Index(name="idx_customer_reviews_user_created", columnList="user_id,created_at")
})
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class CustomerReview {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @ManyToOne(fetch=FetchType.LAZY, optional=false) @JoinColumn(name="user_id", nullable=false) private User user;
 @ManyToOne(fetch=FetchType.LAZY) @JoinColumn(name="lesson_id") private Lesson lesson;
 @ManyToOne(fetch=FetchType.LAZY) @JoinColumn(name="document_id") private LearningDocument document;
 @Column(nullable=false) private Integer rating;
 @Column(length=255) private String title;
 @Column(columnDefinition="TEXT") private String comment;
 @Column(name="review_type", nullable=false, length=30) private String reviewType;
 @Column(nullable=false, length=30) private String status;
 @Column(name="admin_reply", columnDefinition="TEXT") private String adminReply;
 @Column(name="created_at") private LocalDateTime createdAt;
 @Column(name="updated_at") private LocalDateTime updatedAt;
 @PrePersist void prePersist(){ createdAt=LocalDateTime.now(); updatedAt=LocalDateTime.now(); if(status==null) status="PENDING"; }
 @PreUpdate void preUpdate(){ updatedAt=LocalDateTime.now(); }
}
