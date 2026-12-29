package com.hoquocbao.englishlearningai.service;

import org.springframework.stereotype.Service;
import java.text.Normalizer;

@Service
public class TextPreprocessingService {
    public String normalize(String text) {
        if (text == null) return "";
        String normalized = Normalizer.normalize(text.replace("\u0000", ""), Normalizer.Form.NFC)
                .replace("\r\n", "\n").replace('\r', '\n');
        normalized = normalized.replaceAll("[\\t\\x0B\\f]+", " ");
        normalized = normalized.replaceAll("[ ]{2,}", " ");
        normalized = normalized.replaceAll("\\n[ ]+", "\n");
        normalized = normalized.replaceAll("\\n{3,}", "\n\n");
        return normalized.trim();
    }
}
