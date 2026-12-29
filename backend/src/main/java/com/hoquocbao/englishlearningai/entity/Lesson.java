package com.hoquocbao.englishlearningai.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "lessons")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Lesson {
    public static final String STATUS_PUBLISHED = "PUBLISHED";
    public static final String STATUS_DRAFT = "DRAFT";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String title;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(name = "lesson_type", nullable = false)
    private String lessonType;

    @Column(name = "unit_id")
    private Long unitId;

    @Column(name = "sort_order", nullable = false)
    private Integer sortOrder;

    @Column(columnDefinition = "TEXT")
    private String objective;

    @Column(name = "estimated_minutes", nullable = false)
    private Integer estimatedMinutes;

    @Column(name = "passing_score", nullable = false)
    private BigDecimal passingScore;

    @Column(nullable = false)
    private String level;

    @Column(nullable = false, columnDefinition = "LONGTEXT")
    private String content;

    /** URL video bài học do admin cung cấp: YouTube hoặc file MP4/WebM trực tiếp. */
    @Column(name = "video_url", length = 1000)
    private String videoUrl;

    @ManyToOne
    @JoinColumn(name = "created_by")
    private User createdBy;

    @Column(name = "is_active")
    private Boolean isActive = true;

    @Column(nullable = false, length = 20)
    private String status = STATUS_DRAFT;

    @Column(name = "file_name")
    private String fileName;

    @Column(name = "file_content_type")
    private String fileContentType;

    @Column(name = "file_size")
    private Long fileSize;

    @JsonIgnore
    @Lob
    @Column(name = "file_data", columnDefinition = "LONGBLOB")
    private byte[] fileData;

    @Column(name = "created_at")
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    public boolean isPublished() {
        return STATUS_PUBLISHED.equalsIgnoreCase(status);
    }

    @PrePersist
    void prePersist() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
        if (isActive == null) isActive = true;
        if (estimatedMinutes == null) estimatedMinutes = 15;
        if (passingScore == null) passingScore = new BigDecimal("60.00");
        normalizeStatus();
    }

    @PreUpdate
    void preUpdate() {
        updatedAt = LocalDateTime.now();
        normalizeStatus();
    }

    public void normalizeStatus() {
        if (status == null || status.isBlank()) {
            status = STATUS_DRAFT;
            return;
        }
        status = status.trim().toUpperCase();
        if (!STATUS_PUBLISHED.equals(status) && !STATUS_DRAFT.equals(status)) {
            status = STATUS_DRAFT;
        }
    }
}
