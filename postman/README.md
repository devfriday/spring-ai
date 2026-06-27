# Postman Collection

The Postman collection automatically syncs with your API controllers.

## Import Collection

1. Open Postman
2. Click **Import** → select `spring-ai.postman_collection.json`
3. All API endpoints are ready to test

## Auto-Update Collection

The collection automatically updates when you modify controller files:

### Option 1: Claude Code Hook (Recommended)
- Configured in `.claude/settings.json`
- Runs when controller files are edited in Claude Code
- No manual action needed

### Option 2: Git Pre-Commit Hook
- Configured in `.git/hooks/pre-commit`
- Runs before each commit
- Automatically stages updated collection

### Option 3: Manual Update
```bash
# Windows (PowerShell)
powershell -File scripts/update-postman-collection.ps1

# macOS/Linux
python3 scripts/update-postman-collection.py
```

## Current Endpoints

- `POST /api/chat` — Send a message to the AI
- `GET /api/health` — Check server health

The collection scans controller files for:
- `@RequestMapping` (class level)
- `@PostMapping`, `@GetMapping`, `@PutMapping`, `@DeleteMapping` (method level)

New endpoints are automatically added when you add `@Mapping` annotations.
