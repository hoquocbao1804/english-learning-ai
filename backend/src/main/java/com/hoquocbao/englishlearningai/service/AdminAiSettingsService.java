package com.hoquocbao.englishlearningai.service;

import com.hoquocbao.englishlearningai.entity.AiSystemSetting;
import com.hoquocbao.englishlearningai.repository.AiSystemSettingRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import java.util.LinkedHashMap;
import java.util.Map;

@Service
public class AdminAiSettingsService {
    private static final String MODEL_KEY = "activeModel";
    private final AiSystemSettingRepository repository;
    private final String defaultModel;
    private final Map<String, Boolean> defaults = Map.of(
            "strictDocumentGrounding", true,
            "allowGeneralKnowledge", true,
            "preferVietnamese", true,
            "saveChatHistory", true
    );

    public AdminAiSettingsService(AiSystemSettingRepository repository,
                                  @Value("${app.ai.chat.model:qwen2.5:3b}") String defaultModel) {
        this.repository = repository;
        this.defaultModel = defaultModel;
    }
    public String activeModel() { return get(MODEL_KEY, defaultModel); }
    public void setActiveModel(String model) {
        if (model == null || model.trim().isEmpty()) throw new IllegalArgumentException("Tên model không được để trống");
        save(MODEL_KEY, model.trim());
    }
    public boolean behavior(String key, boolean fallback) {
        if (!defaults.containsKey(key)) return fallback;
        return Boolean.parseBoolean(get(key, String.valueOf(defaults.get(key))));
    }
    public Map<String, Boolean> behaviors() {
        Map<String,Boolean> out=new LinkedHashMap<>();
        defaults.forEach((k,v)->out.put(k,behavior(k,v)));
        return out;
    }
    public void setBehavior(String key, boolean value) {
        if (!defaults.containsKey(key)) throw new IllegalArgumentException("Cài đặt hành vi AI không hợp lệ: " + key);
        save(key, String.valueOf(value));
    }
    private String get(String key, String fallback) { return repository.findById(key).map(AiSystemSetting::getValue).orElse(fallback); }
    private void save(String key, String value) { repository.save(AiSystemSetting.builder().key(key).value(value).build()); }
}
