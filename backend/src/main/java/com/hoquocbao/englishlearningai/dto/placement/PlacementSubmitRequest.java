package com.hoquocbao.englishlearningai.dto.placement;

import java.util.Map;

public class PlacementSubmitRequest {
    private Map<Integer, String> answers;

    public Map<Integer, String> getAnswers() { return answers; }
    public void setAnswers(Map<Integer, String> answers) { this.answers = answers; }
}
