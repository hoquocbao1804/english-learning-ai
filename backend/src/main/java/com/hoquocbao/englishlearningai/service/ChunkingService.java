package com.hoquocbao.englishlearningai.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import java.util.*;

@Service
public class ChunkingService {
    @Value("${app.ai.rag.chunk-size-chars:2200}")
    private int chunkSize;
    @Value("${app.ai.rag.chunk-overlap-chars:300}")
    private int overlap;

    public List<String> chunk(String text) {
        if (!StringUtils.hasText(text)) return List.of();
        String clean = text.trim();
        int size = Math.max(500, chunkSize);
        int ov = Math.max(0, Math.min(overlap, size / 2));
        List<String> out = new ArrayList<>();
        int start = 0;
        while (start < clean.length()) {
            int end = Math.min(clean.length(), start + size);
            if (end < clean.length()) {
                int preferred = Math.max(clean.lastIndexOf("\n\n", end), clean.lastIndexOf(". ", end));
                if (preferred > start + size / 2) end = preferred + 1;
            }
            String part = clean.substring(start, end).trim();
            if (StringUtils.hasText(part)) out.add(part);
            if (end >= clean.length()) break;
            start = Math.max(start + 1, end - ov);
        }
        return out;
    }
}
