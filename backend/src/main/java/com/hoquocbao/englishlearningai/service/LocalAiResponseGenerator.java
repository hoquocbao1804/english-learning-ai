package com.hoquocbao.englishlearningai.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Component
public class LocalAiResponseGenerator
        implements AiResponseGenerator {

    private static final String DOCUMENT_NOT_FOUND =
            "Tài liệu hiện tại không chứa đủ thông tin để trả lời câu hỏi này.";

    private final ObjectMapper objectMapper;
    private final AdminAiSettingsService adminAiSettingsService;

    private final HttpClient httpClient =
            HttpClient.newBuilder()
                    .connectTimeout(
                            Duration.ofSeconds(15)
                    )
                    .build();

    @Value("${app.ai.chat.endpoint:http://localhost:11434/api/chat}")
    private String endpoint;

    @Value("${app.ai.chat.model:qwen2.5:3b}")
    private String model;

    public LocalAiResponseGenerator(
            ObjectMapper objectMapper,
            AdminAiSettingsService adminAiSettingsService
    ) {
        this.objectMapper = objectMapper;
        this.adminAiSettingsService = adminAiSettingsService;
    }

    @Override
    public String generateGeneralAnswer(
            String question,
            List<String> evidence
    ) {

        return callOllama(
                question,
                evidence == null ? List.of() : evidence,
                false
        );
    }

    @Override
    public String generateDocumentAnswer(
            String question,
            List<String> evidence
    ) {

        if (
                evidence == null ||
                        evidence.isEmpty()
        ) {
            return DOCUMENT_NOT_FOUND;
        }

        return callOllama(
                question,
                evidence,
                true
        );
    }

    private String callOllama(
            String question,
            List<String> evidence,
            boolean strictDocument
    ) {

        String context =
                String.join(
                        "\n\n---\n\n",
                        evidence
                );

        String systemPrompt;

        boolean enforceDocument = strictDocument && adminAiSettingsService.behavior("strictDocumentGrounding", true);
        boolean allowGeneralKnowledge = adminAiSettingsService.behavior("allowGeneralKnowledge", true);
        boolean preferVietnamese = adminAiSettingsService.behavior("preferVietnamese", true);

        if (enforceDocument || (!strictDocument && !allowGeneralKnowledge)) {

            systemPrompt = """
                    Bạn là AI Learning Assistant của hệ thống EnglishAI.

                    NHIỆM VỤ:
                    Trả lời câu hỏi của người dùng CHỈ dựa trên CONTEXT được cung cấp.

                    QUY TẮC BẮT BUỘC:

                    1. Không sử dụng kiến thức bên ngoài CONTEXT.
                    2. Không suy đoán hoặc bịa thêm thông tin.
                    3. Nếu CONTEXT không đủ để trả lời, phải trả lời đúng:
                       "Tài liệu hiện tại không chứa đủ thông tin để trả lời câu hỏi này."
                    4. Có thể diễn giải dễ hiểu hơn nhưng không được thay đổi ý nghĩa nguồn.
                    5. Không được nói rằng bạn biết điều gì nếu nó không xuất hiện trong CONTEXT.
                    6. Ưu tiên trả lời bằng tiếng Việt nếu người dùng hỏi bằng tiếng Việt.
                    7. Nếu câu hỏi yêu cầu giải thích tiếng Anh, có thể giữ các thuật ngữ tiếng Anh cần thiết.
                    """;

        } else {

            systemPrompt = """
                    Bạn là trợ lý AI tổng quát của EnglishAI.

                    Bạn được phép dùng kiến thức tổng quát của mô hình để trả lời các câu hỏi bên ngoài dữ liệu EnglishAI.
                    Nếu CONTEXT có dữ liệu học tập nội bộ liên quan, hãy ưu tiên và kết hợp dữ liệu đó.
                    Nếu CONTEXT trống hoặc không đủ, vẫn trả lời bằng kiến thức tổng quát của bạn.
                    Không được giả vờ có dữ liệu thời gian thực, Internet trực tiếp hoặc nguồn mà hệ thống chưa cung cấp.
                    Ưu tiên trả lời bằng tiếng Việt nếu người dùng hỏi bằng tiếng Việt.
                    """;
        }

        if (preferVietnamese) {
            systemPrompt += "\nƯu tiên trả lời bằng tiếng Việt khi phù hợp với câu hỏi của người dùng.";
        }

        String userPrompt = enforceDocument
                ? """
                  CONTEXT:
                  %s

                  QUESTION:
                  %s
                  """.formatted(context, question)
                : """
                  ENGLISHAI CONTEXT (có thể trống):
                  %s

                  QUESTION:
                  %s
                  """.formatted(context, question);

        try {

            List<Map<String, String>> messages =
                    new ArrayList<>();

            messages.add(
                    Map.of(
                            "role", "system",
                            "content", systemPrompt
                    )
            );

            messages.add(
                    Map.of(
                            "role", "user",
                            "content", userPrompt
                    )
            );

            Map<String, Object> options =
                    new LinkedHashMap<>();

            /*
             * temperature thấp để giảm sáng tạo
             * và bám tài liệu hơn.
             */
            options.put(
                    "temperature",
                    0.1
            );

            Map<String, Object> body =
                    new LinkedHashMap<>();

            String runtimeModel = adminAiSettingsService.activeModel();
            body.put(
                    "model",
                    runtimeModel
            );

            body.put(
                    "messages",
                    messages
            );

            /*
             * Ollama mặc định có thể stream.
             * Spring backend cần response JSON hoàn chỉnh.
             */
            body.put(
                    "stream",
                    false
            );

            body.put(
                    "options",
                    options
            );

            String jsonBody =
                    objectMapper.writeValueAsString(
                            body
                    );

            HttpRequest request =
                    HttpRequest.newBuilder(
                                    URI.create(endpoint)
                            )
                            .timeout(
                                    Duration.ofSeconds(180)
                            )
                            .header(
                                    "Content-Type",
                                    "application/json"
                            )
                            .POST(
                                    HttpRequest.BodyPublishers
                                            .ofString(
                                                    jsonBody,
                                                    StandardCharsets.UTF_8
                                            )
                            )
                            .build();

            HttpResponse<String> response =
                    httpClient.send(
                            request,
                            HttpResponse.BodyHandlers
                                    .ofString(
                                            StandardCharsets.UTF_8
                                    )
                    );

            if (
                    response.statusCode() < 200 ||
                            response.statusCode() >= 300
            ) {

                throw new IllegalStateException(
                        "Ollama LLM lỗi HTTP "
                                + response.statusCode()
                                + ": "
                                + response.body()
                );
            }

            JsonNode root =
                    objectMapper.readTree(
                            response.body()
                    );

            JsonNode content =
                    root.path("message")
                            .path("content");

            if (
                    !content.isTextual() ||
                            !StringUtils.hasText(
                                    content.asText()
                            )
            ) {

                throw new IllegalStateException(
                        "Ollama trả dữ liệu không hợp lệ."
                );
            }

            return content
                    .asText()
                    .trim();

        } catch (InterruptedException e) {

            Thread.currentThread()
                    .interrupt();

            throw new IllegalStateException(
                    "Ollama bị gián đoạn.",
                    e
            );

        } catch (Exception e) {

            if (e instanceof IllegalStateException ise) {
                throw ise;
            }

            throw new IllegalStateException(
                    "Không thể kết nối Ollama tại "
                            + endpoint
                            + ". Kiểm tra Ollama và model "
                            + adminAiSettingsService.activeModel()
                            + ". "
                            + e.getMessage(),
                    e
            );
        }
    }

    @Override
    public String providerName() {
        return "ollama:" + adminAiSettingsService.activeModel();
    }
}