package com.codex.springai.model;

import jakarta.validation.constraints.NotBlank;

public record ChatRequest(
        @NotBlank String message,
        String model,
        Double temperature,
        Integer maxTokens
) {
    public ChatRequest(String message) {
        this(message, null, null, null);
    }
}
