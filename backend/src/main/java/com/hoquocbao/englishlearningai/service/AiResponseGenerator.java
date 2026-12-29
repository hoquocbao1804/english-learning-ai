package com.hoquocbao.englishlearningai.service;

import java.util.List;

/**
 * Boundary between retrieval and answer generation.
 * A future OpenAI/Gemini implementation can replace this component without changing controllers.
 */
public interface AiResponseGenerator {
    String generateGeneralAnswer(String question, List<String> evidence);
    String generateDocumentAnswer(String question, List<String> evidence);
    String providerName();
}
