package com.codex.springai.mcp;

import org.springframework.ai.tool.annotation.Tool;
import org.springframework.ai.tool.annotation.ToolParam;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;

@Service
public class McpToolService {

    private final RestClient restClient;

    public McpToolService(RestClient.Builder restClientBuilder) {
        this.restClient = restClientBuilder.baseUrl("http://localhost:8080").build();
    }

    @Tool(description = "Send a chat message to the AI and get a response")
    public String chat(@ToolParam(description = "The message to send to the AI") String message) {
        record Req(String message) {}
        record Res(String response, String model) {}

        var res = restClient.post()
                .uri("/api/chat")
                .body(new Req(message))
                .retrieve()
                .body(Res.class);

        return res != null ? res.response() : "No response";
    }

    @Tool(description = "Check the health status of the API server")
    public String healthCheck() {
        return restClient.get()
                .uri("/api/health")
                .retrieve()
                .body(String.class);
    }
}
