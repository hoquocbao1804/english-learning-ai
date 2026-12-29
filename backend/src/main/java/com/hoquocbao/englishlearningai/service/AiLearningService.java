package com.hoquocbao.englishlearningai.service;

import com.hoquocbao.englishlearningai.dto.AiChatRequest;
import com.hoquocbao.englishlearningai.dto.AiChatResponse;
import com.hoquocbao.englishlearningai.dto.AiChatHistoryResponse;
import com.hoquocbao.englishlearningai.dto.AiSourceDto;
import com.hoquocbao.englishlearningai.entity.AiChatHistory;
import com.hoquocbao.englishlearningai.entity.Grammar;
import com.hoquocbao.englishlearningai.entity.Lesson;
import com.hoquocbao.englishlearningai.entity.SystemDocument;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.entity.UserDocument;
import com.hoquocbao.englishlearningai.entity.Vocabulary;
import com.hoquocbao.englishlearningai.repository.AiChatHistoryRepository;
import com.hoquocbao.englishlearningai.repository.GrammarRepository;
import com.hoquocbao.englishlearningai.repository.LessonRepository;
import com.hoquocbao.englishlearningai.repository.SystemDocumentRepository;
import com.hoquocbao.englishlearningai.repository.UserDocumentRepository;
import com.hoquocbao.englishlearningai.repository.VocabularyRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.text.Normalizer;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;
import java.util.regex.Pattern;

@Service
@RequiredArgsConstructor
public class AiLearningService {
    public static final String MODE_GENERAL = "GENERAL_LEARNING";
    public static final String MODE_DOCUMENT = "DOCUMENT";
    public static final String DOCUMENT_NOT_FOUND = "Tôi không tìm thấy thông tin này trong tài liệu đã chọn.";

    private static final int MAX_EVIDENCE = 5;
    private static final int MIN_DOCUMENT_SCORE = 2;
    private static final Pattern DIACRITICS = Pattern.compile("\\p{M}+");
    private static final Pattern NON_WORD = Pattern.compile("[^\\p{L}\\p{N}']+");
    private static final Set<String> STOP_WORDS = Set.of(
            "a", "an", "the", "is", "are", "am", "was", "were", "be", "been", "being",
            "to", "of", "in", "on", "at", "for", "from", "with", "and", "or", "but",
            "what", "which", "who", "when", "where", "why", "how", "do", "does", "did",
            "can", "could", "would", "should", "please", "tell", "me", "about",
            "la", "gi", "cua", "va", "cho", "toi", "trong", "nay", "mot", "nhung"
    );

    private final VocabularyRepository vocabularyRepository;
    private final GrammarRepository grammarRepository;
    private final LessonRepository lessonRepository;
    private final UserDocumentRepository userDocumentRepository;
    private final SystemDocumentRepository systemDocumentRepository;
    private final AiChatHistoryRepository chatHistoryRepository;
    private final AdminAiSettingsService adminAiSettingsService;
    private final AiResponseGenerator responseGenerator;
    private final DocumentRetrievalService documentRetrievalService;

    @Transactional
    public AiChatResponse chat(User currentUser, AiChatRequest request) {
        requireAuthenticatedUser(currentUser);
        if (request == null || !StringUtils.hasText(request.getMessage())) {
            throw new IllegalArgumentException("Vui lòng nhập câu hỏi.");
        }

        String question = request.getMessage().trim();
        String mode = normalizeMode(request.getMode());
        String sessionId = normalizeSessionId(request.getSessionId());
        return MODE_DOCUMENT.equals(mode)
                ? documentChat(currentUser, request.getDocumentId(), question, sessionId)
                : generalLearningChat(currentUser, question, sessionId);
    }

    @Transactional
    public AiChatResponse chatWithPersonalDocument(User currentUser, Long documentId, String question) {
        requireAuthenticatedUser(currentUser);
        if (!StringUtils.hasText(question)) {
            throw new IllegalArgumentException("Vui lòng nhập câu hỏi.");
        }
        return documentChat(currentUser, documentId, question.trim(), UUID.randomUUID().toString());
    }

    @Transactional
    public AiChatResponse chatWithSystemDocument(User currentUser, Long documentId, String question) {
        requireAuthenticatedUser(currentUser);
        if (documentId == null) {
            throw new IllegalArgumentException("Vui lòng chọn tài liệu hệ thống.");
        }
        if (!StringUtils.hasText(question)) {
            throw new IllegalArgumentException("Vui lòng nhập câu hỏi.");
        }

        SystemDocument document = systemDocumentRepository.findById(documentId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy tài liệu hệ thống."));
        List<String> evidence = retrieveDocumentEvidence(document.getExtractedText(), question.trim());
        String answer = evidence.isEmpty()
                ? "Tài liệu hiện tại không chứa đủ thông tin để trả lời câu hỏi này."
                : responseGenerator.generateDocumentAnswer(question.trim(), evidence);
        LocalDateTime now = LocalDateTime.now();
        // System documents are shared, so no user_document_id is written to chat history.
        saveHistory(currentUser, null, UUID.randomUUID().toString(), question.trim(), answer, now);
        String source = StringUtils.hasText(document.getTitle())
                ? document.getTitle().trim()
                : document.getOriginalFileName();
        return response(MODE_DOCUMENT, document.getId(), source, answer, evidence, List.of(), !evidence.isEmpty(), now);
    }

    private AiChatResponse generalLearningChat(User currentUser, String question, String sessionId) {
        Set<String> tokens = tokenize(question);
        List<ScoredEvidence> candidates = new ArrayList<>();

        for (Vocabulary vocabulary : vocabularyRepository.findAll()) {
            String evidence = formatVocabulary(vocabulary);
            addCandidate(candidates, evidence, tokens, question, "VOCABULARY");
        }
        for (Grammar grammar : grammarRepository.findAll()) {
            String evidence = formatGrammar(grammar);
            addCandidate(candidates, evidence, tokens, question, "GRAMMAR");
        }
        for (Lesson lesson : lessonRepository.findByStatusIgnoreCaseAndIsActiveTrueOrderByUpdatedAtDesc(Lesson.STATUS_PUBLISHED)) {
            String evidence = formatLesson(lesson);
            addCandidate(candidates, evidence, tokens, question, "LESSON");
        }

        List<String> evidence = topEvidence(candidates, 1);
        String answer = responseGenerator.generateGeneralAnswer(question, evidence);
        LocalDateTime now = LocalDateTime.now();
        saveHistory(currentUser, null, sessionId, question, answer, now);
        return response(MODE_GENERAL, null, "AI tổng quát + dữ liệu EnglishAI", answer, evidence, List.of(), !evidence.isEmpty(), now);
    }

    private AiChatResponse documentChat(User currentUser, Long documentId, String question, String sessionId) {
        if (documentId == null) {
            throw new IllegalArgumentException("Vui lòng chọn tài liệu.");
        }
        UserDocument document = userDocumentRepository.findByIdAndUserId(documentId, currentUser.getId())
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy tài liệu cá nhân hoặc bạn không có quyền truy cập."));

        List<DocumentRetrievalService.RetrievedChunk> retrieved = documentRetrievalService.retrieve(currentUser.getId(), document.getId(), question);
        List<String> evidence = retrieved.stream().map(item -> item.chunk().getContent()).toList();
        String answer = evidence.isEmpty()
                ? "Tài liệu hiện tại không chứa đủ thông tin để trả lời câu hỏi này."
                : responseGenerator.generateDocumentAnswer(question, evidence);
        List<AiSourceDto> sources = retrieved.stream().map(item -> AiSourceDto.builder()
                .documentId(document.getId())
                .documentName(documentSource(document))
                .pageNumber(item.chunk().getPageNumber())
                .chunkIndex(item.chunk().getChunkIndex())
                .similarity(Math.round(item.similarity() * 10000.0) / 10000.0)
                .build()).toList();
        LocalDateTime now = LocalDateTime.now();
        saveHistory(currentUser, document, sessionId, question, answer, now);
        return response(MODE_DOCUMENT, document.getId(), documentSource(document), answer, evidence, sources, !evidence.isEmpty(), now);
    }

    private List<String> retrieveDocumentEvidence(String extractedText, String question) {
        if (!StringUtils.hasText(extractedText)) {
            return List.of();
        }
        Set<String> queryTokens = tokenize(question);
        if (queryTokens.isEmpty()) {
            return List.of();
        }

        List<String> chunks = splitDocument(extractedText);
        List<ScoredEvidence> scored = new ArrayList<>();
        for (String chunk : chunks) {
            int score = score(chunk, queryTokens, question);
            if (score >= MIN_DOCUMENT_SCORE) {
                scored.add(new ScoredEvidence(chunk.trim(), score, "DOCUMENT"));
            }
        }
        return topEvidence(scored, MIN_DOCUMENT_SCORE);
    }

    private List<String> splitDocument(String text) {
        String normalized = text.replace("\r\n", "\n").replace('\r', '\n');
        List<String> chunks = new ArrayList<>();

        for (String paragraph : normalized.split("\\n\\s*\\n+")) {
            String clean = paragraph.replaceAll("\\s+", " ").trim();
            if (!StringUtils.hasText(clean)) continue;

            if (clean.length() <= 700) {
                chunks.add(clean);
                continue;
            }

            String[] sentences = clean.split("(?<=[.!?。])\\s+");
            StringBuilder current = new StringBuilder();
            for (String sentence : sentences) {
                if (current.length() > 0 && current.length() + sentence.length() > 650) {
                    chunks.add(current.toString().trim());
                    current.setLength(0);
                }
                if (current.length() > 0) current.append(' ');
                current.append(sentence);
            }
            if (current.length() > 0) chunks.add(current.toString().trim());
        }

        if (chunks.isEmpty()) {
            Arrays.stream(normalized.split("(?<=[.!?。])\\s+"))
                    .map(String::trim)
                    .filter(StringUtils::hasText)
                    .forEach(chunks::add);
        }
        return chunks;
    }

    private void addCandidate(List<ScoredEvidence> target, String evidence, Set<String> tokens, String question, String type) {
        if (!StringUtils.hasText(evidence)) return;
        int score = score(evidence, tokens, question);
        if (score > 0) target.add(new ScoredEvidence(evidence, score, type));
    }

    private int score(String text, Set<String> queryTokens, String rawQuestion) {
        String normalizedText = normalize(text);
        String normalizedQuestion = normalize(rawQuestion);
        int score = 0;

        if (StringUtils.hasText(normalizedQuestion) && normalizedQuestion.length() >= 4 && normalizedText.contains(normalizedQuestion)) {
            score += 8;
        }

        Set<String> textTokens = new HashSet<>(Arrays.asList(NON_WORD.split(normalizedText)));
        for (String token : queryTokens) {
            if (textTokens.contains(token)) score += 3;
            else if (token.length() >= 5 && normalizedText.contains(token)) score += 1;
        }
        return score;
    }

    private List<String> topEvidence(List<ScoredEvidence> candidates, int minScore) {
        LinkedHashSet<String> unique = new LinkedHashSet<>();
        candidates.stream()
                .filter(c -> c.score() >= minScore)
                .sorted(Comparator.comparingInt(ScoredEvidence::score).reversed())
                .map(ScoredEvidence::text)
                .filter(StringUtils::hasText)
                .forEach(text -> {
                    if (unique.size() < MAX_EVIDENCE) unique.add(limit(text, 900));
                });
        return List.copyOf(unique);
    }

    private Set<String> tokenize(String text) {
        LinkedHashSet<String> tokens = new LinkedHashSet<>();
        for (String token : NON_WORD.split(normalize(text))) {
            if (token.length() >= 2 && !STOP_WORDS.contains(token)) tokens.add(token);
        }
        return tokens;
    }

    private String normalize(String value) {
        if (value == null) return "";
        String lower = value.toLowerCase(Locale.ROOT).replace('đ', 'd');
        return DIACRITICS.matcher(Normalizer.normalize(lower, Normalizer.Form.NFD))
                .replaceAll("")
                .trim();
    }

    private String formatVocabulary(Vocabulary v) {
        StringBuilder out = new StringBuilder("Từ vựng: ").append(v.getWord());
        append(out, "loại từ", v.getWordType());
        append(out, "phiên âm", v.getPhonetic());
        append(out, "nghĩa tiếng Việt", v.getMeaningVi());
        append(out, "nghĩa tiếng Anh", v.getMeaningEn());
        append(out, "ví dụ", v.getExampleSentence());
        if (v.getLesson() != null) append(out, "bài học", v.getLesson().getTitle());
        return out.toString();
    }

    private String formatGrammar(Grammar g) {
        StringBuilder out = new StringBuilder("Ngữ pháp: ").append(g.getTitle());
        append(out, "cấu trúc", g.getStructureText());
        append(out, "giải thích", g.getExplanation());
        append(out, "ví dụ", g.getExampleSentence());
        if (g.getLesson() != null) append(out, "bài học", g.getLesson().getTitle());
        return out.toString();
    }

    private String formatLesson(Lesson lesson) {
        StringBuilder out = new StringBuilder("Bài học: ").append(lesson.getTitle());
        append(out, "mục tiêu", lesson.getObjective());
        append(out, "mô tả", lesson.getDescription());
        append(out, "nội dung", limit(lesson.getContent(), 1200));
        append(out, "trình độ", lesson.getLevel());
        return out.toString();
    }

    private void append(StringBuilder out, String label, String value) {
        if (StringUtils.hasText(value)) out.append("; ").append(label).append(": ").append(value.trim());
    }

    private String limit(String value, int maxLength) {
        if (value == null) return null;
        String clean = value.replaceAll("\\s+", " ").trim();
        return clean.length() <= maxLength ? clean : clean.substring(0, maxLength) + "...";
    }

    private String normalizeMode(String mode) {
        if (!StringUtils.hasText(mode)) return MODE_GENERAL;
        String normalized = mode.trim().toUpperCase(Locale.ROOT);
        if (!MODE_GENERAL.equals(normalized) && !MODE_DOCUMENT.equals(normalized)) {
            throw new IllegalArgumentException("Mode không hợp lệ. Chỉ hỗ trợ GENERAL_LEARNING hoặc DOCUMENT.");
        }
        return normalized;
    }

    private void saveHistory(User user, UserDocument document, String sessionId, String question, String answer, LocalDateTime createdAt) {
        if (!adminAiSettingsService.behavior("saveChatHistory", true)) return;
        chatHistoryRepository.save(AiChatHistory.builder()
                .user(user)
                .userDocument(document)
                .sessionId(sessionId)
                .question(question)
                .answer(answer)
                .modelName(responseGenerator.providerName())
                .createdAt(createdAt)
                .build());
    }

    @Transactional(readOnly = true)
    public List<AiChatHistoryResponse> recentHistory(User currentUser) {
        requireAuthenticatedUser(currentUser);
        return chatHistoryRepository.findTop100ByUserIdOrderByCreatedAtDesc(currentUser.getId()).stream()
                .map(history -> {
                    UserDocument document = history.getUserDocument();
                    boolean documentMode = document != null;
                    return AiChatHistoryResponse.builder()
                            .id(history.getId())
                            .sessionId(history.getSessionId())
                            .mode(documentMode ? MODE_DOCUMENT : MODE_GENERAL)
                            .question(history.getQuestion())
                            .answer(history.getAnswer())
                            .documentId(documentMode ? document.getId() : null)
                            .source(documentMode ? documentSource(document) : "AI tổng quát + dữ liệu EnglishAI")
                            .createdAt(history.getCreatedAt())
                            .build();
                })
                .toList();
    }


    @Transactional(readOnly = true)
    public List<AiChatHistoryResponse> historyBySession(User currentUser, String sessionId) {
        requireAuthenticatedUser(currentUser);
        if (!StringUtils.hasText(sessionId)) return List.of();
        return chatHistoryRepository.findByUserIdAndSessionIdOrderByCreatedAtAsc(currentUser.getId(), sessionId.trim()).stream()
                .map(history -> {
                    UserDocument document = history.getUserDocument();
                    boolean documentMode = document != null;
                    return AiChatHistoryResponse.builder()
                            .id(history.getId())
                            .sessionId(history.getSessionId())
                            .mode(documentMode ? MODE_DOCUMENT : MODE_GENERAL)
                            .question(history.getQuestion())
                            .answer(history.getAnswer())
                            .documentId(documentMode ? document.getId() : null)
                            .source(documentMode ? documentSource(document) : "AI tổng quát + dữ liệu EnglishAI")
                            .createdAt(history.getCreatedAt())
                            .build();
                })
                .toList();
    }

    private String normalizeSessionId(String value) {
        if (!StringUtils.hasText(value)) return UUID.randomUUID().toString();
        String clean = value.trim();
        if (clean.length() > 64) throw new IllegalArgumentException("Mã cuộc trò chuyện không hợp lệ.");
        return clean;
    }

    private String documentSource(UserDocument document) {
        if (document == null) return "Tài liệu cá nhân";
        if (StringUtils.hasText(document.getTitle())) return document.getTitle().trim();
        if (StringUtils.hasText(document.getOriginalFileName())) return document.getOriginalFileName().trim();
        return "Tài liệu cá nhân";
    }

    private AiChatResponse response(String mode, Long documentId, String source, String answer, List<String> evidence, List<AiSourceDto> sources, boolean foundInDocument, LocalDateTime now) {
        return AiChatResponse.builder()
                .success(true)
                .ok(true)
                .mode(mode)
                .answer(answer)
                .documentId(documentId)
                .source(source)
                .foundInDocument(foundInDocument)
                .evidence(evidence)
                .sources(sources)
                .createdAt(now)
                .build();
    }

    private void requireAuthenticatedUser(User user) {
        if (user == null || user.getId() == null) throw new IllegalArgumentException("Bạn cần đăng nhập.");
    }

    private record ScoredEvidence(String text, int score, String type) {}
}
