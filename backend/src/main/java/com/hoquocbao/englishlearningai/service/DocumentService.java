package com.hoquocbao.englishlearningai.service;

import com.hoquocbao.englishlearningai.dto.DocumentDto;
import com.hoquocbao.englishlearningai.entity.SystemDocument;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.entity.UserDocument;
import com.hoquocbao.englishlearningai.repository.SystemDocumentRepository;
import com.hoquocbao.englishlearningai.repository.UserDocumentRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.text.PDFTextStripper;
import org.apache.poi.xwpf.usermodel.XWPFDocument;
import org.apache.poi.xwpf.usermodel.XWPFParagraph;
import org.apache.poi.xwpf.usermodel.XWPFTable;
import org.apache.poi.xwpf.usermodel.XWPFTableCell;
import org.apache.poi.xwpf.usermodel.XWPFTableRow;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class DocumentService {
    private static final List<String> ALLOWED_EXTENSIONS = List.of("pdf", "docx", "txt");
    private static final int MAX_EXTRACTED_TEXT_CHARS = 250_000;

    private final UserDocumentRepository userDocumentRepository;
    private final SystemDocumentRepository systemDocumentRepository;
    private final AiLearningService aiLearningService;
    private final DocumentProcessingService documentProcessingService;
    private final OcrService ocrService;

    @Value("${app.upload.documents-dir:uploads/documents}")
    private String uploadDir;

    public List<DocumentDto> listPersonalDocuments(User currentUser) {
        requireAuthenticatedUser(currentUser);
        return userDocumentRepository.findByUserIdOrderByUploadedAtDesc(currentUser.getId())
                .stream()
                .map(this::toPersonalDto)
                .collect(Collectors.toList());
    }

    public DocumentDto uploadPersonal(MultipartFile file, User currentUser) throws IOException {
        requireAuthenticatedUser(currentUser);
        StoredFile stored = saveFile(file, "personal");

        UserDocument doc = UserDocument.builder()
                .user(currentUser)
                .title(removeExtension(stored.originalName()))
                .originalFileName(stored.originalName())
                .fileUrl(stored.path().toString())
                .fileType(stored.ext())
                .fileSize(file.getSize())
                .extractedText(stored.extractedText())
                .status("PROCESSING")
                .level(currentUser.getLearningLevel())
                .uploadedAt(LocalDateTime.now())
                .build();
        doc = userDocumentRepository.save(doc);
        try {
            documentProcessingService.process(doc);
            doc.setStatus("PROCESSED");
            doc = userDocumentRepository.save(doc);
        } catch (RuntimeException ex) {
            doc.setStatus("FAILED");
            userDocumentRepository.save(doc);
            throw ex;
        }
        return toPersonalDto(doc);
    }

    public DocumentDto reprocessPersonal(Long id, User currentUser) throws IOException {
        UserDocument doc = requireOwnedPersonalDocument(id, currentUser);
        Path path = validatedStoredPath(doc.getFileUrl(), "personal");
        doc.setStatus("PROCESSING");
        userDocumentRepository.save(doc);
        try {
            String extracted = safeExtractText(path, doc.getFileType(), doc.getOriginalFileName());
            doc.setExtractedText(extracted);
            userDocumentRepository.save(doc);
            documentProcessingService.process(doc);
            doc.setStatus("PROCESSED");
            return toPersonalDto(userDocumentRepository.save(doc));
        } catch (IOException | RuntimeException ex) {
            doc.setStatus("FAILED");
            userDocumentRepository.save(doc);
            throw ex;
        }
    }

    public DocumentDto renamePersonal(Long id, User currentUser, String title) {
        requireAuthenticatedUser(currentUser);
        if (!StringUtils.hasText(title)) {
            throw new IllegalArgumentException("Tên tài liệu không được để trống.");
        }
        UserDocument doc = requireOwnedPersonalDocument(id, currentUser);
        doc.setTitle(title.trim());
        return toPersonalDto(userDocumentRepository.save(doc));
    }

    public void deletePersonal(Long id, User currentUser) throws IOException {
        UserDocument doc = requireOwnedPersonalDocument(id, currentUser);
        deletePhysicalFile(doc.getFileUrl(), "personal");
        userDocumentRepository.delete(doc);
    }

    public PersonalDownload downloadPersonal(Long id, User currentUser) throws IOException {
        UserDocument doc = requireOwnedPersonalDocument(id, currentUser);
        return new PersonalDownload(resourceFromPath(doc.getFileUrl(), "personal"), safeDownloadFileName(doc.getOriginalFileName()));
    }

    public Map<String, Object> chatPersonal(Long id, User currentUser, String message) {
        UserDocument doc = requireOwnedPersonalDocument(id, currentUser);
        var aiResponse = aiLearningService.chatWithPersonalDocument(currentUser, id, message);

        Map<String, Object> body = new LinkedHashMap<>();
        body.put("success", true);
        body.put("answer", aiResponse.getAnswer());
        body.put("source", aiResponse.getSource());
        body.put("evidence", aiResponse.getEvidence());
        body.put("document", toPersonalDto(doc));
        body.put("createdAt", aiResponse.getCreatedAt().toString());
        return body;
    }

    public List<DocumentDto> listSystemDocuments() {
        return systemDocumentRepository.findAllByOrderByUploadedAtDesc()
                .stream()
                .map(this::toSystemDto)
                .collect(Collectors.toList());
    }

    public SystemDownload downloadSystem(Long id) throws IOException {
        SystemDocument doc = requireSystemDocument(id);
        return new SystemDownload(resourceFromPath(doc.getFileUrl(), "system"), safeDownloadFileName(doc.getOriginalFileName()));
    }

    public Map<String, Object> chatSystem(Long id, User currentUser, String message) {
        requireAuthenticatedUser(currentUser);
        SystemDocument doc = requireSystemDocument(id);
        var aiResponse = aiLearningService.chatWithSystemDocument(currentUser, id, message);

        Map<String, Object> body = new LinkedHashMap<>();
        body.put("success", true);
        body.put("answer", aiResponse.getAnswer());
        body.put("source", aiResponse.getSource());
        body.put("evidence", aiResponse.getEvidence());
        body.put("document", toSystemDto(doc));
        body.put("createdAt", aiResponse.getCreatedAt().toString());
        return body;
    }

    public DocumentDto uploadSystem(MultipartFile file, String title, String learningLevel, User admin) throws IOException {
        requireAdmin(admin);
        StoredFile stored = saveFile(file, "system");
        SystemDocument doc = SystemDocument.builder()
                .admin(admin)
                .title(StringUtils.hasText(title) ? title.trim() : removeExtension(stored.originalName()))
                .originalFileName(stored.originalName())
                .fileUrl(stored.path().toString())
                .fileType(stored.ext())
                .fileSize(file.getSize())
                .extractedText(stored.extractedText())
                .status("PROCESSED")
                .level(StringUtils.hasText(learningLevel) ? learningLevel.trim() : null)
                .uploadedAt(LocalDateTime.now())
                .build();
        return toSystemDto(systemDocumentRepository.save(doc));
    }

    public DocumentDto renameSystem(Long id, String title, User admin) {
        requireAdmin(admin);
        if (!StringUtils.hasText(title)) {
            throw new IllegalArgumentException("Tên tài liệu không được để trống.");
        }
        SystemDocument doc = requireSystemDocument(id);
        doc.setTitle(title.trim());
        return toSystemDto(systemDocumentRepository.save(doc));
    }

    public void deleteSystem(Long id, User admin) throws IOException {
        requireAdmin(admin);
        SystemDocument doc = requireSystemDocument(id);
        deletePhysicalFile(doc.getFileUrl(), "system");
        systemDocumentRepository.delete(doc);
    }

    private UserDocument requireOwnedPersonalDocument(Long id, User currentUser) {
        requireAuthenticatedUser(currentUser);
        if (id == null) throw new IllegalArgumentException("Thiếu document id.");
        return userDocumentRepository.findByIdAndUserId(id, currentUser.getId())
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy tài liệu cá nhân hoặc bạn không có quyền truy cập."));
    }

    private SystemDocument requireSystemDocument(Long id) {
        if (id == null) throw new IllegalArgumentException("Thiếu document id.");
        return systemDocumentRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy tài liệu hệ thống."));
    }

    private StoredFile saveFile(MultipartFile file, String folder) throws IOException {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng chọn file cần upload.");
        }

        String submittedName = Objects.requireNonNullElse(file.getOriginalFilename(), "document.txt");
        String originalName = validateAndNormalizeOriginalName(submittedName);
        String ext = getExtension(originalName).toLowerCase(Locale.ROOT);
        if (!ALLOWED_EXTENSIONS.contains(ext)) {
            throw new IllegalArgumentException("Chỉ hỗ trợ PDF, DOCX và TXT.");
        }

        Path dir = storageDirectory(folder);
        Files.createDirectories(dir);

        String storedName = UUID.randomUUID() + "-" + safeDownloadFileName(originalName);
        Path target = dir.resolve(storedName).normalize();
        if (!target.startsWith(dir)) {
            throw new IllegalArgumentException("Tên file không hợp lệ.");
        }

        try (var input = file.getInputStream()) {
            Files.copy(input, target, StandardCopyOption.REPLACE_EXISTING);
        }

        String extractedText = safeExtractText(target, ext, originalName);
        return new StoredFile(originalName, ext, target, extractedText);
    }

    private String validateAndNormalizeOriginalName(String submittedName) {
        String normalizedSeparators = submittedName.replace('\\', '/');
        if (normalizedSeparators.contains("/") || normalizedSeparators.contains("..")) {
            throw new IllegalArgumentException("Tên file không hợp lệ.");
        }
        String cleaned = StringUtils.cleanPath(submittedName).trim();
        if (!StringUtils.hasText(cleaned) || ".".equals(cleaned) || "..".equals(cleaned)) {
            throw new IllegalArgumentException("Tên file không hợp lệ.");
        }
        return cleaned;
    }

    private void deletePhysicalFile(String fileUrl, String folder) throws IOException {
        Path path = validatedStoredPath(fileUrl, folder);
        Files.deleteIfExists(path);
    }

    private Resource resourceFromPath(String fileUrl, String folder) throws IOException {
        Path path = validatedStoredPath(fileUrl, folder);
        Resource resource = new UrlResource(path.toUri());
        if (!resource.exists() || !resource.isReadable()) {
            throw new IllegalArgumentException("File không còn tồn tại trên server.");
        }
        return resource;
    }

    private Path validatedStoredPath(String fileUrl, String folder) {
        if (!StringUtils.hasText(fileUrl)) {
            throw new IllegalArgumentException("Đường dẫn file không hợp lệ.");
        }
        Path allowedDir = storageDirectory(folder);
        Path path = Paths.get(fileUrl).toAbsolutePath().normalize();
        if (!path.startsWith(allowedDir)) {
            throw new IllegalArgumentException("Đường dẫn file không hợp lệ.");
        }
        return path;
    }

    private Path storageDirectory(String folder) {
        Path root = Paths.get(uploadDir).toAbsolutePath().normalize();
        Path dir = root.resolve(folder).normalize();
        if (!dir.startsWith(root)) {
            throw new IllegalArgumentException("Thư mục lưu trữ không hợp lệ.");
        }
        return dir;
    }

    private void requireAuthenticatedUser(User user) {
        if (user == null || user.getId() == null) {
            throw new IllegalArgumentException("Bạn cần đăng nhập.");
        }
    }

    private void requireAdmin(User user) {
        requireAuthenticatedUser(user);
        if (user.getRole() == null || !"ADMIN".equalsIgnoreCase(user.getRole().getName())) {
            throw new IllegalArgumentException("Chỉ tài khoản ADMIN được thao tác tài liệu hệ thống.");
        }
    }

    private String safeExtractText(Path path, String ext, String originalName) throws IOException {
        try {
            String extracted = extractText(path, ext);
            if (!StringUtils.hasText(extracted)) {
                throw new IOException("Không trích xuất được văn bản từ tài liệu.");
            }
            return limitExtractedText(extracted);
        } catch (IOException | RuntimeException e) {
            log.warn("Could not extract text from document '{}': {}", originalName, e.getMessage());
            throw e;
        }
    }

    private String extractText(Path path, String ext) throws IOException {
        return switch (ext) {
            case "txt" -> Files.readString(path, StandardCharsets.UTF_8);
            case "pdf" -> extractPdfText(path);
            case "docx" -> extractDocxText(path);
            default -> throw new IOException("Định dạng file không hỗ trợ.");
        };
    }

    private String extractPdfText(Path path) throws IOException {
        try (PDDocument document = PDDocument.load(path.toFile())) {
            if (document.isEncrypted()) throw new IOException("PDF được mã hóa hoặc yêu cầu mật khẩu.");
            String text = new PDFTextStripper().getText(document);
            if (StringUtils.hasText(text) && text.replaceAll("\\s+", "").length() >= 40) return text;
        }
        log.info("PDF appears scanned/image-only. Starting OCR for {}", path.getFileName());
        String ocrText = ocrService.extractScannedPdf(path);
        if (!StringUtils.hasText(ocrText)) throw new IOException("PDF dạng scan nhưng OCR không đọc được nội dung.");
        return ocrText;
    }

    private String extractDocxText(Path path) throws IOException {
        try (var input = Files.newInputStream(path); XWPFDocument document = new XWPFDocument(input)) {
            StringBuilder text = new StringBuilder();
            for (XWPFParagraph paragraph : document.getParagraphs()) {
                appendExtractedLine(text, paragraph.getText());
                if (text.length() >= MAX_EXTRACTED_TEXT_CHARS) break;
            }
            if (text.length() < MAX_EXTRACTED_TEXT_CHARS) {
                outer:
                for (XWPFTable table : document.getTables()) {
                    for (XWPFTableRow row : table.getRows()) {
                        for (XWPFTableCell cell : row.getTableCells()) {
                            appendExtractedLine(text, cell.getText());
                            if (text.length() >= MAX_EXTRACTED_TEXT_CHARS) break outer;
                        }
                    }
                }
            }
            return text.toString();
        }
    }

    private void appendExtractedLine(StringBuilder target, String value) {
        if (!StringUtils.hasText(value) || target.length() >= MAX_EXTRACTED_TEXT_CHARS) return;
        if (target.length() > 0) target.append('\n');
        int remaining = MAX_EXTRACTED_TEXT_CHARS - target.length();
        String cleaned = value.trim();
        target.append(cleaned, 0, Math.min(cleaned.length(), remaining));
    }

    private String limitExtractedText(String text) {
        String normalized = text.replace("\u0000", "").trim();
        if (!StringUtils.hasText(normalized)) return null;
        return normalized.length() <= MAX_EXTRACTED_TEXT_CHARS ? normalized : normalized.substring(0, MAX_EXTRACTED_TEXT_CHARS);
    }

    private String getExtension(String fileName) {
        int dot = fileName.lastIndexOf('.');
        return dot >= 0 && dot < fileName.length() - 1 ? fileName.substring(dot + 1) : "";
    }

    private String removeExtension(String fileName) {
        int dot = fileName.lastIndexOf('.');
        return dot > 0 ? fileName.substring(0, dot) : fileName;
    }

    private String safeDownloadFileName(String value) {
        String candidate = Objects.requireNonNullElse(value, "document").replaceAll("[\\r\\n\\\"\\\\/]", "_");
        candidate = candidate.replaceAll("[^a-zA-Z0-9._ -]", "_").trim();
        return StringUtils.hasText(candidate) ? candidate : "document";
    }

    private DocumentDto toPersonalDto(UserDocument doc) {
        return DocumentDto.builder()
                .id(doc.getId())
                .title(doc.getTitle())
                .originalFileName(doc.getOriginalFileName())
                .fileType(doc.getFileType())
                .fileSize(doc.getFileSize())
                .status(doc.getStatus())
                .type("PERSONAL")
                .learningLevel(doc.getLevel())
                .uploadedAt(doc.getUploadedAt())
                .downloadUrl("/api/documents/personal/" + doc.getId() + "/download")
                .build();
    }

    private DocumentDto toSystemDto(SystemDocument doc) {
        return DocumentDto.builder()
                .id(doc.getId())
                .title(doc.getTitle())
                .originalFileName(doc.getOriginalFileName())
                .fileType(doc.getFileType())
                .fileSize(doc.getFileSize())
                .status(doc.getStatus())
                .type("SYSTEM")
                .learningLevel(doc.getLevel())
                .uploadedAt(doc.getUploadedAt())
                .downloadUrl("/api/documents/system/" + doc.getId() + "/download")
                .build();
    }

    private record StoredFile(String originalName, String ext, Path path, String extractedText) {}
    public record PersonalDownload(Resource resource, String fileName) {}
    public record SystemDownload(Resource resource, String fileName) {}
}
