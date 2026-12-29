package com.hoquocbao.englishlearningai.service;

import com.hoquocbao.englishlearningai.entity.User;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;

/**
 * Lưu trữ và phục vụ ảnh đại diện (avatar) do người dùng upload trực tiếp từ máy.
 * Khác với tài liệu học tập (yêu cầu đăng nhập mới tải được), ảnh đại diện cần được
 * phục vụ công khai (public) để trình duyệt hiển thị được qua thẻ <img src="...">.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class AvatarService {

    private static final Map<String, String> ALLOWED_TYPES = Map.of(
            "jpg", "image/jpeg",
            "jpeg", "image/jpeg",
            "png", "image/png",
            "gif", "image/gif",
            "webp", "image/webp"
    );
    private static final long MAX_AVATAR_SIZE_BYTES = 5L * 1024 * 1024; // 5MB

    @Value("${app.upload.avatars-dir:uploads/avatars}")
    private String avatarsDir;

    /**
     * Lưu file ảnh mới, xoá ảnh cũ (nếu ảnh cũ do chính hệ thống lưu trữ), và trả về
     * đường dẫn URL tương đối (public) để lưu vào User.avatarUrl.
     */
    public String storeAvatar(MultipartFile file, User currentUser) throws IOException {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng chọn ảnh cần tải lên.");
        }
        if (file.getSize() > MAX_AVATAR_SIZE_BYTES) {
            throw new IllegalArgumentException("Ảnh đại diện tối đa 5MB.");
        }

        String submittedName = Objects.requireNonNullElse(file.getOriginalFilename(), "avatar.png");
        String ext = getExtension(submittedName).toLowerCase(Locale.ROOT);
        String contentType = ALLOWED_TYPES.get(ext);
        if (contentType == null) {
            throw new IllegalArgumentException("Chỉ hỗ trợ ảnh định dạng JPG, PNG, GIF hoặc WEBP.");
        }

        Path dir = storageDirectory();
        Files.createDirectories(dir);

        String storedName = UUID.randomUUID() + "." + ext;
        Path target = dir.resolve(storedName).normalize();
        if (!target.startsWith(dir)) {
            throw new IllegalArgumentException("Tên file không hợp lệ.");
        }

        try (var input = file.getInputStream()) {
            Files.copy(input, target, StandardCopyOption.REPLACE_EXISTING);
        }

        deleteOldAvatarIfLocal(currentUser.getAvatarUrl());

        return "/api/profile/avatar/" + storedName;
    }

    /** Đọc file ảnh theo tên đã lưu để phục vụ qua endpoint public GET. */
    public LoadedAvatar load(String storedName) throws IOException {
        String safeName = validateStoredName(storedName);
        Path dir = storageDirectory();
        Path path = dir.resolve(safeName).normalize();
        if (!path.startsWith(dir)) {
            throw new IllegalArgumentException("Đường dẫn ảnh không hợp lệ.");
        }
        Resource resource = new UrlResource(path.toUri());
        if (!resource.exists() || !resource.isReadable()) {
            throw new IllegalArgumentException("Không tìm thấy ảnh đại diện.");
        }
        String ext = getExtension(safeName).toLowerCase(Locale.ROOT);
        String contentType = ALLOWED_TYPES.getOrDefault(ext, "application/octet-stream");
        return new LoadedAvatar(resource, contentType);
    }

    private void deleteOldAvatarIfLocal(String currentAvatarUrl) {
        if (!StringUtils.hasText(currentAvatarUrl) || !currentAvatarUrl.startsWith("/api/profile/avatar/")) {
            // Ảnh cũ là URL ngoài (do người dùng dán link) hoặc chưa có ảnh -> không xoá gì cả.
            return;
        }
        try {
            String oldName = currentAvatarUrl.substring("/api/profile/avatar/".length());
            String safeName = validateStoredName(oldName);
            Path dir = storageDirectory();
            Path oldPath = dir.resolve(safeName).normalize();
            if (oldPath.startsWith(dir)) {
                Files.deleteIfExists(oldPath);
            }
        } catch (Exception e) {
            log.warn("Không thể xoá ảnh đại diện cũ: {}", e.getMessage());
        }
    }

    private String validateStoredName(String name) {
        if (!StringUtils.hasText(name) || name.contains("/") || name.contains("\\") || name.contains("..")) {
            throw new IllegalArgumentException("Tên file ảnh không hợp lệ.");
        }
        return name;
    }

    private Path storageDirectory() {
        return Paths.get(avatarsDir).toAbsolutePath().normalize();
    }

    private String getExtension(String fileName) {
        int dot = fileName.lastIndexOf('.');
        return dot >= 0 && dot < fileName.length() - 1 ? fileName.substring(dot + 1) : "";
    }

    public record LoadedAvatar(Resource resource, String contentType) {}
}
