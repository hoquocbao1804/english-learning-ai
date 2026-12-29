package com.hoquocbao.englishlearningai.entity;

import jakarta.persistence.*; import lombok.*; import java.time.LocalDateTime;
@Entity @Table(name="vocabularies") @Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Vocabulary {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @ManyToOne @JoinColumn(name="lesson_id") private Lesson lesson;
 @Column(nullable=false, length=100) private String word;
 private String phonetic;
 @Column(name="meaning_vi", columnDefinition="TEXT") private String meaningVi;
 @Column(name="meaning_en", columnDefinition="TEXT") private String meaningEn;
 @Column(name="example_sentence", columnDefinition="TEXT") private String exampleSentence;
 @Column(name="word_type") private String wordType;
 private String level;
 @Column(name="created_at") private LocalDateTime createdAt;
 @PrePersist void prePersist(){ createdAt=LocalDateTime.now(); }
}
