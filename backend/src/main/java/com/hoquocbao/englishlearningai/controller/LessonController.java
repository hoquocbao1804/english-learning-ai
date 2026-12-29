package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.ApiResponse;
import com.hoquocbao.englishlearningai.entity.Lesson;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.repository.LessonRepository;
import com.hoquocbao.englishlearningai.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.net.URI;
import java.net.URISyntaxException;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@RestController
@RequestMapping("/api/lessons")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class LessonController {
    private static final Pattern YOUTUBE_ID = Pattern.compile("^[A-Za-z0-9_-]{6,20}$");
    private static final Pattern YOUTUBE_PATH_ID = Pattern.compile("^/(?:embed|shorts)/([^/?#]+)");
    private static final Pattern GOOGLE_DRIVE_FILE_PATH = Pattern.compile("^/file/d/([A-Za-z0-9_-]+)(?:/.*)?$");
    private final LessonRepository repo;
    private final UserRepository users;

    @GetMapping
    public ApiResponse<List<Lesson>> all(@RequestParam(required = false) Long userId,
                                         @RequestParam(required = false) String level,
                                         @RequestParam(defaultValue = "false") boolean includeDrafts) {
        String resolvedLevel = level;
        if ((resolvedLevel == null || resolvedLevel.isBlank()) && userId != null) {
            resolvedLevel = users.findById(userId).map(User::getLearningLevel).orElse(null);
        }

        if (includeDrafts && isCurrentUserAdmin()) {
            if (resolvedLevel != null && !resolvedLevel.isBlank()) {
                return ApiResponse.ok(repo.findByLevelIgnoreCaseAndIsActiveTrueOrderByUpdatedAtDesc(resolvedLevel.trim().toUpperCase()));
            }
            return ApiResponse.ok(repo.findByIsActiveTrueOrderByUpdatedAtDesc());
        }

        if (resolvedLevel != null && !resolvedLevel.isBlank()) {
            return ApiResponse.ok(repo.findByLevelIgnoreCaseAndStatusIgnoreCaseAndIsActiveTrueOrderByUpdatedAtDesc(
                    resolvedLevel.trim().toUpperCase(), Lesson.STATUS_PUBLISHED));
        }
        return ApiResponse.ok(repo.findByStatusIgnoreCaseAndIsActiveTrueOrderByUpdatedAtDesc(Lesson.STATUS_PUBLISHED));
    }

    @GetMapping("/{id}")
    public ApiResponse<Lesson> one(@PathVariable Long id) {
        return ApiResponse.ok(repo.findById(id).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy bài học")));
    }

    @PostMapping
    public ApiResponse<Lesson> create(@RequestBody Lesson x) {
        validatePlacement(x.getUnitId(), x.getSortOrder());
        normalizeLesson(x);
        if (x.getCreatedBy() != null && x.getCreatedBy().getId() != null) {
            x.setCreatedBy(users.findById(x.getCreatedBy().getId()).orElse(null));
        }
        return ApiResponse.ok("Tạo bài học thành công", repo.save(x));
    }

    @PostMapping(value = "/upload", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ApiResponse<Lesson> createWithFile(@RequestParam String title,
                                              @RequestParam Long unitId,
                                              @RequestParam Integer sortOrder,
                                              @RequestParam(required = false) String description,
                                              @RequestParam(required = false) String objective,
                                              @RequestParam(defaultValue = "15") Integer estimatedMinutes,
                                              @RequestParam(defaultValue = "60") java.math.BigDecimal passingScore,
                                              @RequestParam(defaultValue = "READING") String lessonType,
                                              @RequestParam(defaultValue = "BEGINNER") String level,
                                              @RequestParam(defaultValue = Lesson.STATUS_DRAFT) String status,
                                              @RequestParam(required = false) String content,
                                              @RequestParam(required = false) String videoUrl,
                                              @RequestParam(required = false) Long createdById,
                                              @RequestParam(required = false) MultipartFile file) throws IOException {
        Lesson lesson = Lesson.builder()
                .title(title)
                .unitId(unitId)
                .sortOrder(sortOrder)
                .description(description)
                .objective(objective)
                .estimatedMinutes(estimatedMinutes)
                .passingScore(passingScore)
                .lessonType(lessonType)
                .level(level)
                .status(status)
                .content(content)
                .videoUrl(videoUrl)
                .isActive(true)
                .build();
        if (createdById != null) lesson.setCreatedBy(users.findById(createdById).orElse(null));
        validatePlacement(lesson.getUnitId(), lesson.getSortOrder());
        applyFile(lesson, file);
        normalizeLesson(lesson);
        return ApiResponse.ok("Tạo bài học thành công", repo.save(lesson));
    }

    @PutMapping("/{id}")
    public ApiResponse<Lesson> update(@PathVariable Long id, @RequestBody Lesson in) {
        Lesson x = repo.findById(id).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy bài học"));
        x.setTitle(in.getTitle());
        x.setUnitId(in.getUnitId());
        x.setSortOrder(in.getSortOrder());
        x.setDescription(in.getDescription());
        x.setObjective(in.getObjective());
        x.setEstimatedMinutes(in.getEstimatedMinutes());
        x.setPassingScore(in.getPassingScore());
        x.setLessonType(in.getLessonType());
        x.setLevel(in.getLevel());
        x.setContent(in.getContent());
        x.setVideoUrl(in.getVideoUrl());
        x.setIsActive(in.getIsActive());
        x.setStatus(in.getStatus());
        validatePlacement(x.getUnitId(), x.getSortOrder(), id);
        normalizeLesson(x);
        return ApiResponse.ok("Cập nhật bài học thành công", repo.save(x));
    }

    @PutMapping(value = "/{id}/upload", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ApiResponse<Lesson> updateWithFile(@PathVariable Long id,
                                              @RequestParam String title,
                                              @RequestParam Long unitId,
                                              @RequestParam Integer sortOrder,
                                              @RequestParam(required = false) String description,
                                              @RequestParam(required = false) String objective,
                                              @RequestParam(defaultValue = "15") Integer estimatedMinutes,
                                              @RequestParam(defaultValue = "60") java.math.BigDecimal passingScore,
                                              @RequestParam(defaultValue = "READING") String lessonType,
                                              @RequestParam(defaultValue = "BEGINNER") String level,
                                              @RequestParam(defaultValue = Lesson.STATUS_DRAFT) String status,
                                              @RequestParam(required = false) String content,
                                              @RequestParam(required = false) String videoUrl,
                                              @RequestParam(defaultValue = "false") boolean removeFile,
                                              @RequestParam(required = false) MultipartFile file) throws IOException {
        Lesson lesson = repo.findById(id).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy bài học"));
        lesson.setTitle(title);
        lesson.setUnitId(unitId);
        lesson.setSortOrder(sortOrder);
        lesson.setDescription(description);
        lesson.setObjective(objective);
        lesson.setEstimatedMinutes(estimatedMinutes);
        lesson.setPassingScore(passingScore);
        lesson.setLessonType(lessonType);
        lesson.setLevel(level);
        lesson.setStatus(status);
        lesson.setContent(content);
        lesson.setVideoUrl(videoUrl);
        if (removeFile) clearFile(lesson);
        applyFile(lesson, file);
        validatePlacement(lesson.getUnitId(), lesson.getSortOrder(), id);
        normalizeLesson(lesson);
        return ApiResponse.ok("Cập nhật bài học thành công", repo.save(lesson));
    }

    @GetMapping("/{id}/file")
    public ResponseEntity<byte[]> downloadFile(@PathVariable Long id) {
        Lesson lesson = repo.findById(id).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy bài học"));
        if (lesson.getFileData() == null || lesson.getFileData().length == 0) {
            throw new IllegalArgumentException("Bài học không có file đính kèm");
        }
        MediaType mediaType = MediaType.APPLICATION_OCTET_STREAM;
        if (lesson.getFileContentType() != null && !lesson.getFileContentType().isBlank()) {
            mediaType = MediaType.parseMediaType(lesson.getFileContentType());
        }
        return ResponseEntity.ok()
                .contentType(mediaType)
                .header(HttpHeaders.CONTENT_DISPOSITION, ContentDisposition.attachment()
                        .filename(lesson.getFileName(), StandardCharsets.UTF_8)
                        .build().toString())
                .body(lesson.getFileData());
    }

    @DeleteMapping("/{id}")
    public ApiResponse<?> delete(@PathVariable Long id) {
        Lesson lesson = repo.findById(id).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy bài học"));
        lesson.setIsActive(false);
        repo.save(lesson);
        return ApiResponse.ok("Xóa bài học thành công", null);
    }

    private boolean isCurrentUserAdmin() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        return authentication != null && authentication.getAuthorities().stream()
                .anyMatch(a -> "ROLE_ADMIN".equals(a.getAuthority()));
    }

    private void normalizeLesson(Lesson lesson) {
        if (lesson.getLevel() == null || lesson.getLevel().isBlank()) lesson.setLevel("BEGINNER");
        lesson.setLevel(lesson.getLevel().trim().toUpperCase());
        if (lesson.getLessonType() == null || lesson.getLessonType().isBlank()) lesson.setLessonType("READING");
        lesson.setLessonType(lesson.getLessonType().trim().toUpperCase());
        if (lesson.getContent() == null || lesson.getContent().isBlank()) lesson.setContent("Nội dung đang được cập nhật.");
        if (lesson.getEstimatedMinutes() == null) lesson.setEstimatedMinutes(15);
        if (lesson.getPassingScore() == null) lesson.setPassingScore(new java.math.BigDecimal("60.00"));
        if (lesson.getIsActive() == null) lesson.setIsActive(true);
        lesson.setVideoUrl(validateAndNormalizeVideoUrl(lesson.getVideoUrl()));
        lesson.normalizeStatus();
    }

    private String validateAndNormalizeVideoUrl(String rawUrl) {
        if (rawUrl == null || rawUrl.isBlank()) return null;
        String value = rawUrl.trim();
        if (value.length() > 1000) throw new IllegalArgumentException("URL video tối đa 1000 ký tự");
        try {
            URI uri = new URI(value);
            String scheme = uri.getScheme() == null ? "" : uri.getScheme().toLowerCase(Locale.ROOT);
            String host = uri.getHost() == null ? "" : uri.getHost().toLowerCase(Locale.ROOT);
            if (!("http".equals(scheme) || "https".equals(scheme)) || host.isBlank()) {
                throw new IllegalArgumentException("Video phải dùng URL http hoặc https");
            }

            String cleanHost = host.startsWith("www.") ? host.substring(4) : host;
            if ("youtu.be".equals(cleanHost)) {
                String id = firstPathSegment(uri.getPath());
                if (!YOUTUBE_ID.matcher(id).matches()) throw unsupportedVideoUrl();
                return value;
            }
            if ("youtube.com".equals(cleanHost) || "m.youtube.com".equals(cleanHost)
                    || "youtube-nocookie.com".equals(cleanHost)) {
                String id = queryParameter(uri.getRawQuery(), "v");
                if (id == null) {
                    Matcher matcher = YOUTUBE_PATH_ID.matcher(uri.getPath() == null ? "" : uri.getPath());
                    if (matcher.find()) id = matcher.group(1);
                }
                if (id == null || !YOUTUBE_ID.matcher(id).matches()) throw unsupportedVideoUrl();
                return value;
            }

            if ("drive.google.com".equals(cleanHost)) {
                String drivePath = uri.getPath() == null ? "" : uri.getPath();
                Matcher matcher = GOOGLE_DRIVE_FILE_PATH.matcher(drivePath);
                if (!matcher.matches()) throw unsupportedVideoUrl();
                String fileId = matcher.group(1);
                return "https://drive.google.com/file/d/" + fileId + "/view";
            }

            String path = uri.getPath() == null ? "" : uri.getPath().toLowerCase(Locale.ROOT);
            if (!path.endsWith(".mp4") && !path.endsWith(".webm")) throw unsupportedVideoUrl();
            return value;
        } catch (URISyntaxException exception) {
            throw unsupportedVideoUrl();
        }
    }

    private String firstPathSegment(String path) {
        if (path == null) return "";
        for (String segment : path.split("/")) if (!segment.isBlank()) return segment;
        return "";
    }

    private String queryParameter(String query, String name) {
        if (query == null) return null;
        for (String part : query.split("&")) {
            String[] pair = part.split("=", 2);
            if (pair.length == 2 && name.equals(pair[0])) return pair[1];
        }
        return null;
    }

    private IllegalArgumentException unsupportedVideoUrl() {
        return new IllegalArgumentException("Video chỉ chấp nhận URL YouTube, Google Drive hoặc link trực tiếp .mp4/.webm");
    }

    private void validatePlacement(Long unitId, Integer sortOrder) {
        validatePlacement(unitId, sortOrder, null);
    }

    /**
     * Kiểm tra vị trí (unit + thứ tự) hợp lệ trước khi lưu, tránh để lỗi trùng khoá
     * (uk_lessons_unit_sort) văng thẳng ra ngoài dưới dạng lỗi SQL khó hiểu.
     * excludeLessonId: khi cập nhật bài học, bỏ qua chính bài học đang sửa khi kiểm tra trùng.
     */
    private void validatePlacement(Long unitId, Integer sortOrder, Long excludeLessonId) {
        if (unitId == null) throw new IllegalArgumentException("Vui lòng chọn Unit cho bài học");
        if (sortOrder == null || sortOrder < 1) {
            throw new IllegalArgumentException("Thứ tự bài học phải lớn hơn hoặc bằng 1");
        }
        boolean duplicate = excludeLessonId == null
                ? repo.existsByUnitIdAndSortOrder(unitId, sortOrder)
                : repo.existsByUnitIdAndSortOrderAndIdNot(unitId, sortOrder, excludeLessonId);
        if (duplicate) {
            int suggested = repo.findMaxSortOrderByUnitId(unitId) + 1;
            throw new IllegalArgumentException(
                    "Thứ tự " + sortOrder + " đã được dùng cho một bài học khác trong Unit này. " +
                            "Vui lòng chọn số khác (gợi ý: " + suggested + ").");
        }
    }

    private void applyFile(Lesson lesson, MultipartFile file) throws IOException {
        if (file == null || file.isEmpty()) return;

        lesson.setFileName(file.getOriginalFilename());
        lesson.setFileContentType(file.getContentType());
        lesson.setFileSize(file.getSize());

        // Không lưu file trực tiếp vào DB để tránh lỗi Packet for query is too large
        lesson.setFileData(null);

        if ((lesson.getContent() == null || lesson.getContent().isBlank())
                && isTextLike(file.getContentType(), file.getOriginalFilename())) {
            lesson.setContent(new String(file.getBytes(), StandardCharsets.UTF_8));
        }
    }

    private void clearFile(Lesson lesson) {
        lesson.setFileName(null);
        lesson.setFileContentType(null);
        lesson.setFileSize(null);
        lesson.setFileData(null);
    }

    private boolean isTextLike(String contentType, String fileName) {
        String ct = contentType == null ? "" : contentType.toLowerCase();
        String name = fileName == null ? "" : fileName.toLowerCase();
        return ct.startsWith("text/") || ct.contains("json") || name.endsWith(".txt") || name.endsWith(".md") || name.endsWith(".csv") || name.endsWith(".html");
    }
}