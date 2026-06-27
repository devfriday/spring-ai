# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Spring Boot API server that functions as an MCP (Model Context Protocol) server, exposing REST API endpoints as MCP tools. Designed for local development with Claude Code CLI. Repository: https://github.com/devfriday/spring-ai

## Build & Run

```bash
./mvnw spring-boot:run                          # run the MCP server (no API keys needed)
./mvnw package                                  # build jar
```

Requires Java 21. No API keys required for local development — runs in demo mode by default.

**Local development**: Start the server and connect Claude Code CLI to it at `http://localhost:8080/sse`.

## Architecture

**Dual-purpose server**: REST API + MCP server over SSE on port 8080.

- **REST API** (`/api/chat`, `/api/health`) — standard HTTP endpoints for testing and direct integration
- **MCP Server** (`/sse`) — Spring AI's MCP server exposes `@Tool`-annotated methods in `McpToolService` as MCP tools callable by Claude Code CLI or other MCP clients
- **Demo mode**: Enabled by default (`demo.mode=true` in application.yml). Chat responses are stubs. For production, configure an LLM provider (Anthropic, OpenAI, etc.)
- **Adding MCP tools**: Add `@Tool` methods to `McpToolService`; they auto-register as MCP tools
- **Adding API endpoints**: Create a controller in `controller/`, inject the relevant service

## Postman Integration

REST API endpoints are exposed via Postman collection in `postman/spring-ai.postman_collection.json`. The collection auto-updates when controller files change:

- **Claude Code Hook** — automatic updates when editing controllers (`.claude/settings.json`)
- **Git Pre-Commit Hook** — auto-updates before each commit (`.git/hooks/pre-commit`)
- **Manual Update** — run `scripts/update-postman-collection.ps1` (Windows) or `.py` (Unix)

See [postman/README.md](postman/README.md) for import instructions.

## Key Dependencies

- `spring-ai-core` — Spring AI framework for tools and MCP
- `spring-ai-starter-mcp-server-webmvc` — MCP server over SSE (WebMVC transport)
- Spring AI version `1.0.0`

<!-- SPECKIT START -->
For additional context about technologies to be used, project structure,
shell commands, and other important information, read the current plan
<!-- SPECKIT END -->
