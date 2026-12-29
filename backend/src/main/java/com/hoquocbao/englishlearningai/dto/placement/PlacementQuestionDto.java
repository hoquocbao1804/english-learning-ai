package com.hoquocbao.englishlearningai.dto.placement;

import java.util.List;

public class PlacementQuestionDto {
    private Long id;
    private String question;
    private List<String> options;

    public PlacementQuestionDto(Long id, String question, List<String> options) {
        this.id = id;
        this.question = question;
        this.options = options;
    }

    public Long getId() { return id; }
    public String getQuestion() { return question; }
    public List<String> getOptions() { return options; }
}
