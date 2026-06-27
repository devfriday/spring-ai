package com.codex.springai.service;

import com.codex.springai.model.ChatRequest;
import com.codex.springai.model.ChatResponse;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class ChatService {

    @Value("${demo.mode:true}")
    private boolean demoMode;

    public ChatResponse chat(ChatRequest request) {
        if (demoMode) {
            return demoResponse(request.message());
        }
        throw new UnsupportedOperationException("Non-demo mode requires an LLM client configured");
    }

    private ChatResponse demoResponse(String message) {
        String response = "Demo response to: " + message + "\n\n" +
                "This is the Spring AI MCP Server running in demo mode. " +
                "In production, connect this to Claude Code CLI or configure an LLM provider. " +
                "Your message was received and processed by the MCP server.";
        return new ChatResponse(response, "demo-claude");
    }
}
