package com.hoquocbao.englishlearningai.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Service
public class EmbeddingService {

    private final ObjectMapper objectMapper;

    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(15))
            .build();

    @Value("${app.ai.embedding.endpoint:http://localhost:11434/api/embed}")
    private String endpoint;

    @Value("${app.ai.embedding.model:nomic-embed-text}")
    private String model;

    public EmbeddingService(ObjectMapper objectMapper) {
        this.objectMapper = objectMapper;
    }

    public List<Double> embed(String text) {

        if (!StringUtils.hasText(text)) {
            throw new IllegalArgumentException(
                    "Không thể tạo embedding cho nội dung rỗng."
            );
        }

        List<List<Double>> result = embedAll(List.of(text));

        if (result.isEmpty()) {
            throw new IllegalStateException(
                    "Ollama không trả về embedding."
            );
        }

        return result.get(0);
    }

    public List<List<Double>> embedAll(List<String> texts) {

        if (texts == null || texts.isEmpty()) {
            return List.of();
        }

        if (texts.stream().anyMatch(t -> !StringUtils.hasText(t))) {
            throw new IllegalArgumentException(
                    "Không thể tạo embedding cho nội dung rỗng."
            );
        }

        return ollamaEmbeddings(texts);
    }

    public String modelName() {
        return model;
    }

    public String toJson(List<Double> vector) {

        try {
            return objectMapper.writeValueAsString(vector);
        } catch (Exception e) {
            throw new IllegalStateException(
                    "Không thể lưu embedding.",
                    e
            );
        }
    }

    public List<Double> fromJson(String json) {

        try {

            JsonNode node = objectMapper.readTree(json);

            List<Double> result = new ArrayList<>();

            node.forEach(v ->
                    result.add(v.asDouble())
            );

            return result;

        } catch (Exception e) {

            throw new IllegalStateException(
                    "Embedding trong database không hợp lệ.",
                    e
            );
        }
    }

    public double cosine(
            List<Double> a,
            List<Double> b
    ) {

        if (
                a == null ||
                        b == null ||
                        a.isEmpty() ||
                        a.size() != b.size()
        ) {
            return -1.0;
        }

        double dot = 0;
        double normA = 0;
        double normB = 0;

        for (int i = 0; i < a.size(); i++) {

            double x = a.get(i);
            double y = b.get(i);

            dot += x * y;
            normA += x * x;
            normB += y * y;
        }

        if (normA == 0 || normB == 0) {
            return -1.0;
        }

        return dot /
                (
                        Math.sqrt(normA) *
                                Math.sqrt(normB)
                );
    }

    private List<List<Double>> ollamaEmbeddings(
            List<String> texts
    ) {

        try {

            /*
             * Ollama /api/embed hỗ trợ:
             *
             * {
             *   "model": "nomic-embed-text",
             *   "input": ["text 1", "text 2"]
             * }
             */

            Map<String, Object> body = Map.of(
                    "model", model,
                    "input", texts
            );

            String jsonBody =
                    objectMapper.writeValueAsString(body);

            HttpRequest request =
                    HttpRequest.newBuilder(
                                    URI.create(endpoint)
                            )
                            .timeout(
                                    Duration.ofSeconds(120)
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
                        "Ollama Embedding lỗi HTTP "
                                + response.statusCode()
                                + ": "
                                + response.body()
                );
            }

            JsonNode root =
                    objectMapper.readTree(
                            response.body()
                    );

            JsonNode embeddings =
                    root.path("embeddings");

            if (!embeddings.isArray()) {

                throw new IllegalStateException(
                        "Ollama không trả về trường embeddings."
                );
            }

            List<List<Double>> result =
                    new ArrayList<>();

            for (JsonNode embeddingNode : embeddings) {

                List<Double> vector =
                        new ArrayList<>();

                for (JsonNode value : embeddingNode) {

                    vector.add(
                            value.asDouble()
                    );
                }

                result.add(vector);
            }

            if (result.size() != texts.size()) {

                throw new IllegalStateException(
                        "Số embedding Ollama trả về không khớp số đoạn văn."
                );
            }

            return result;

        } catch (InterruptedException e) {

            Thread.currentThread().interrupt();

            throw new IllegalStateException(
                    "Ollama embedding bị gián đoạn.",
                    e
            );

        } catch (Exception e) {

            if (e instanceof IllegalStateException ise) {
                throw ise;
            }

            throw new IllegalStateException(
                    "Không thể kết nối Ollama Embedding tại "
                            + endpoint
                            + ". Kiểm tra Ollama có đang chạy không. "
                            + e.getMessage(),
                    e
            );
        }
    }
}