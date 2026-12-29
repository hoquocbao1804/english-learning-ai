package com.hoquocbao.englishlearningai.entity;

import jakarta.persistence.*; import lombok.*; import java.time.LocalDateTime;
@Entity @Table(name="grammars") @Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Grammar {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @ManyToOne @JoinColumn(name="lesson_id") private Lesson lesson;
 @Column(nullable=false) private String title;
 @Column(name="structure_text", columnDefinition="TEXT") private String structureText;
 @Column(columnDefinition="TEXT") private String explanation;
 @Column(name="example_sentence", columnDefinition="TEXT") private String exampleSentence;
 @Column(name="created_at") private LocalDateTime createdAt;
 @PrePersist void prePersist(){ createdAt=LocalDateTime.now(); }
}
