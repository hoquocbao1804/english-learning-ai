package com.hoquocbao.englishlearningai.service;

import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.entity.UserDocument;
import com.hoquocbao.englishlearningai.repository.SystemDocumentRepository;
import com.hoquocbao.englishlearningai.repository.UserDocumentRepository;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.pdmodel.PDPage;
import org.apache.pdfbox.pdmodel.PDPageContentStream;
import org.apache.pdfbox.pdmodel.font.PDType1Font;
import org.apache.poi.xwpf.usermodel.XWPFDocument;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.mockito.ArgumentCaptor;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.util.ReflectionTestUtils;

import java.io.ByteArrayOutputStream;
import java.nio.file.Path;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

class DocumentServiceExtractionTest {

    @TempDir
    Path tempDir;

    private UserDocumentRepository userDocumentRepository;
    private SystemDocumentRepository systemDocumentRepository;
    private AiLearningService aiLearningService;

    // Hai service mới của RAG
    private DocumentProcessingService documentProcessingService;
    private OcrService ocrService;

    private DocumentService service;
    private User user;

    @BeforeEach
    void setUp() {

        userDocumentRepository = mock(UserDocumentRepository.class);
        systemDocumentRepository = mock(SystemDocumentRepository.class);
        aiLearningService = mock(AiLearningService.class);

        documentProcessingService = mock(DocumentProcessingService.class);
        ocrService = mock(OcrService.class);

        service = new DocumentService(
                userDocumentRepository,
                systemDocumentRepository,
                aiLearningService,
                documentProcessingService,
                ocrService
        );

        ReflectionTestUtils.setField(
                service,
                "uploadDir",
                tempDir.toString()
        );

        when(userDocumentRepository.save(any(UserDocument.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        user = User.builder()
                .id(1L)
                .fullName("Tester")
                .email("tester@example.com")
                .learningLevel("BEGINNER")
                .build();
    }

    @Test
    void extractsTxt() throws Exception {

        uploadAndAssertExtracted(
                new MockMultipartFile(
                        "file",
                        "note.txt",
                        "text/plain",
                        "Hello EnglishAI".getBytes()
                ),
                "Hello EnglishAI"
        );
    }

    @Test
    void extractsDocx() throws Exception {

        ByteArrayOutputStream out = new ByteArrayOutputStream();

        try (XWPFDocument doc = new XWPFDocument()) {
            doc.createParagraph()
                    .createRun()
                    .setText("DOCX extraction works");

            doc.write(out);
        }

        uploadAndAssertExtracted(
                new MockMultipartFile(
                        "file",
                        "note.docx",
                        "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
                        out.toByteArray()
                ),
                "DOCX extraction works"
        );
    }

    @Test
    void extractsTextPdfButDoesNotPretendToOcrImageOnlyPdf() throws Exception {

        /*
         * PDF có text thật
         */
        ByteArrayOutputStream textPdf = new ByteArrayOutputStream();

        try (PDDocument pdf = new PDDocument()) {

            PDPage page = new PDPage();
            pdf.addPage(page);

            try (PDPageContentStream content =
                         new PDPageContentStream(pdf, page)) {

                content.beginText();
                content.setFont(PDType1Font.HELVETICA, 12);
                content.newLineAtOffset(50, 700);
                content.showText("PDF extraction works");
                content.endText();
            }

            pdf.save(textPdf);
        }

        uploadAndAssertExtracted(
                new MockMultipartFile(
                        "file",
                        "text.pdf",
                        "application/pdf",
                        textPdf.toByteArray()
                ),
                "PDF extraction works"
        );

        /*
         * PDF rỗng / giống PDF scan
         */
        ByteArrayOutputStream scanLikePdf =
                new ByteArrayOutputStream();

        try (PDDocument pdf = new PDDocument()) {
            pdf.addPage(new PDPage());
            pdf.save(scanLikePdf);
        }

        service.uploadPersonal(
                new MockMultipartFile(
                        "file",
                        "scan.pdf",
                        "application/pdf",
                        scanLikePdf.toByteArray()
                ),
                user
        );

        ArgumentCaptor<UserDocument> captor =
                ArgumentCaptor.forClass(UserDocument.class);

        verify(userDocumentRepository, times(2))
                .save(captor.capture());

        /*
         * Nếu OCR mock không trả text thì extractedText vẫn phải null.
         *
         * Test này đảm bảo hệ thống không tự bịa rằng đã đọc được PDF.
         */
        assertNull(
                captor.getAllValues()
                        .get(1)
                        .getExtractedText(),
                "Image-only/blank PDF should not be reported as extracted text when OCR returns no text"
        );
    }

    private void uploadAndAssertExtracted(
            MockMultipartFile file,
            String expected
    ) throws Exception {

        service.uploadPersonal(file, user);

        ArgumentCaptor<UserDocument> captor =
                ArgumentCaptor.forClass(UserDocument.class);

        verify(userDocumentRepository, atLeastOnce())
                .save(captor.capture());

        UserDocument saved =
                captor.getAllValues()
                        .get(captor.getAllValues().size() - 1);

        assertNotNull(saved.getExtractedText());

        assertTrue(
                saved.getExtractedText().contains(expected)
        );
    }
}