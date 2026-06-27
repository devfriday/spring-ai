package com.codex.springai.service;

import com.codex.springai.model.ChatRequest;
import com.codex.springai.model.ChatResponse;
import org.springframework.stereotype.Service;

@Service
public class ChatService {

    public ChatResponse chat(ChatRequest request) {
        return new ChatResponse(
                "Message received: " + request.message(),
                request.model() != null ? request.model() : "spring-ai-mcp"
        );
    }
}
