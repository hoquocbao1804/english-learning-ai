package com.hoquocbao.englishlearningai.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;

@Entity
@Table(name="ai_system_settings")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class AiSystemSetting {
    @Id
    @Column(name="setting_key", length=100)
    private String key;
    @Column(name="setting_value", nullable=false, length=500)
    private String value;
    @Column(name="updated_at")
    private LocalDateTime updatedAt;
    @PrePersist @PreUpdate void touch(){ updatedAt=LocalDateTime.now(); }
}
