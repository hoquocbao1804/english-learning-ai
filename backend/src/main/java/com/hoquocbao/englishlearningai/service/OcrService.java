package com.hoquocbao.englishlearningai.service;

import jakarta.annotation.PostConstruct;
import lombok.extern.slf4j.Slf4j;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.rendering.PDFRenderer;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.imageio.ImageIO;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;

/**
 * Chạy OCR cho các file PDF dạng scan/ảnh bằng Tesseract.
 * <p>
 * Tesseract là chương trình cài đặt bên ngoài (không đi kèm JAR), nên service này sẽ:
 * 1. Ưu tiên dùng đường dẫn cấu hình trong application.properties / biến môi trường TESSERACT_COMMAND.
 * 2. Nếu không cấu hình (mặc định "tesseract") và không tìm thấy trong PATH, tự động dò các vị trí
 *    cài đặt phổ biến trên Windows/macOS/Linux để người dùng không cần tự sửa PATH thủ công.
 * 3. Nếu vẫn không tìm thấy, báo lỗi rõ ràng kèm hướng dẫn cài đặt thay vì lỗi CreateProcess khó hiểu.
 */
@Service
@Slf4j
public class OcrService {
    @Value("${app.ocr.tesseract-command:tesseract}") private String configuredCommand;
    @Value("${app.ocr.language:eng+vie}") private String language;
    @Value("${app.ocr.dpi:220}") private int dpi;

    private static final List<String> COMMON_WINDOWS_PATHS = List.of(
            "C:\\Program Files\\Tesseract-OCR\\tesseract.exe",
            "C:\\Program Files (x86)\\Tesseract-OCR\\tesseract.exe"
    );
    private static final List<String> COMMON_UNIX_PATHS = List.of(
            "/usr/bin/tesseract",
            "/usr/local/bin/tesseract",
            "/opt/homebrew/bin/tesseract"
    );

    /** Đường dẫn tesseract thực sự sẽ dùng, được xác định một lần khi khởi động ứng dụng. */
    private volatile String resolvedCommand;
    private volatile boolean available;

    @PostConstruct
    void resolveOnStartup() {
        resolvedCommand = resolveTesseractCommand();
        available = isExecutable(resolvedCommand);
        if (available) {
            log.info("OCR (Tesseract) sẵn sàng, sử dụng lệnh: {}", resolvedCommand);
        } else {
            log.warn("Không tìm thấy Tesseract OCR (đã thử: '{}'). Upload PDF dạng scan/ảnh sẽ báo lỗi cho đến khi " +
                            "cài Tesseract và/hoặc cấu hình biến môi trường TESSERACT_COMMAND trỏ đến file tesseract.exe.",
                    resolvedCommand);
        }
    }

    public boolean isAvailable() {
        return available;
    }

    public String extractScannedPdf(Path pdfPath) throws IOException {
        if (!available) {
            throw new IOException(buildNotAvailableMessage());
        }
        Path tempDir = Files.createTempDirectory("englishai-ocr-");
        try (PDDocument document = PDDocument.load(pdfPath.toFile())) {
            PDFRenderer renderer = new PDFRenderer(document);
            StringBuilder text = new StringBuilder();
            for (int i = 0; i < document.getNumberOfPages(); i++) {
                Path image = tempDir.resolve("page-" + (i + 1) + ".png");
                ImageIO.write(renderer.renderImageWithDPI(i, Math.max(120, dpi)), "png", image.toFile());
                text.append(runTesseract(image));
                text.append("\n\n");
            }
            return text.toString().trim();
        } finally {
            try (var walk = Files.walk(tempDir)) {
                walk.sorted(Comparator.reverseOrder()).forEach(p -> { try { Files.deleteIfExists(p); } catch (IOException ignored) {} });
            }
        }
    }

    private String runTesseract(Path image) throws IOException {
        ProcessBuilder pb = new ProcessBuilder(resolvedCommand, image.toString(), "stdout", "-l", language, "--psm", "6");
        pb.redirectErrorStream(true);
        Process process;
        try {
            process = pb.start();
        } catch (IOException e) {
            // Phòng trường hợp Tesseract bị gỡ/đổi chỗ sau khi ứng dụng đã khởi động.
            available = false;
            throw new IOException(buildNotAvailableMessage(), e);
        }
        byte[] output;
        try (InputStream in = process.getInputStream()) { output = in.readAllBytes(); }
        try {
            int exit = process.waitFor();
            if (exit != 0) throw new IOException("OCR thất bại. Kiểm tra Tesseract và language pack. Chi tiết: " + new String(output, StandardCharsets.UTF_8));
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new IOException("OCR bị gián đoạn.", e);
        }
        return new String(output, StandardCharsets.UTF_8);
    }

    /**
     * Xác định lệnh/đường dẫn tesseract sẽ dùng:
     * - Nếu người dùng đã cấu hình cụ thể (khác giá trị mặc định "tesseract"), dùng đúng giá trị đó.
     * - Nếu không, thử "tesseract" (đã có trong PATH), rồi thử các vị trí cài đặt phổ biến.
     */
    private String resolveTesseractCommand() {
        if (!"tesseract".equalsIgnoreCase(configuredCommand)) {
            return configuredCommand;
        }
        if (isExecutable(configuredCommand)) {
            return configuredCommand;
        }
        List<String> candidates = isWindows() ? COMMON_WINDOWS_PATHS : COMMON_UNIX_PATHS;
        for (String candidate : candidates) {
            if (isExecutable(candidate)) {
                return candidate;
            }
        }
        return configuredCommand;
    }

    private boolean isExecutable(String command) {
        try {
            if (command.contains(File.separator) || command.contains("/") || command.contains("\\")) {
                return Files.isExecutable(Paths.get(command));
            }
            Process process = new ProcessBuilder(command, "--version").redirectErrorStream(true).start();
            try (InputStream in = process.getInputStream()) { in.readAllBytes(); }
            return process.waitFor() == 0;
        } catch (Exception e) {
            return false;
        }
    }

    private boolean isWindows() {
        return System.getProperty("os.name", "").toLowerCase(Locale.ROOT).contains("win");
    }

    private String buildNotAvailableMessage() {
        return "Không tìm thấy Tesseract OCR trên máy chủ nên không thể đọc file PDF dạng scan/ảnh. " +
                "Vui lòng cài Tesseract OCR (https://github.com/UB-Mannheim/tesseract/wiki), thêm vào PATH " +
                "hoặc đặt biến môi trường TESSERACT_COMMAND trỏ tới tesseract.exe, sau đó khởi động lại ứng dụng. " +
                "Trong lúc chờ, bạn có thể upload file PDF dạng chữ (không phải scan), DOCX hoặc TXT.";
    }
}