#!/usr/bin/env python3
"""
Auto-update Postman collection based on Spring controller annotations.
Run after modifying controller files to sync Postman collection.
"""

import json
import re
import os
from pathlib import Path

COLLECTION_PATH = "postman/spring-ai.postman_collection.json"
CONTROLLER_DIR = "src/main/java/com/codex/springai/controller"


def extract_endpoints():
    """Extract REST endpoints from controller files."""
    endpoints = {}

    if not os.path.exists(CONTROLLER_DIR):
        print(f"Controller directory not found: {CONTROLLER_DIR}")
        return endpoints

    for file in Path(CONTROLLER_DIR).glob("*.java"):
        with open(file, 'r') as f:
            content = f.read()

        # Extract class-level @RequestMapping
        class_mapping = re.search(r'@RequestMapping\("([^"]+)"\)', content)
        base_path = class_mapping.group(1) if class_mapping else "/api"

        # Extract method-level mappings
        # Pattern: @PostMapping("path") or @GetMapping("path") etc
        method_patterns = [
            (r'@PostMapping\("([^"]+)"\)\s+public\s+\w+\s+(\w+)', 'POST'),
            (r'@GetMapping\("([^"]+)"\)\s+public\s+\w+\s+(\w+)', 'GET'),
            (r'@PutMapping\("([^"]+)"\)\s+public\s+\w+\s+(\w+)', 'PUT'),
            (r'@DeleteMapping\("([^"]+)"\)\s+public\s+\w+\s+(\w+)', 'DELETE'),
        ]

        for pattern, method in method_patterns:
            for match in re.finditer(pattern, content):
                path = match.group(1)
                func_name = match.group(2)
                full_path = f"{base_path}{path}" if not path.startswith("/") else f"{base_path}/{path.lstrip('/')}"

                key = f"{method}:{full_path}"
                endpoints[key] = {
                    "method": method,
                    "path": full_path,
                    "function": func_name,
                    "file": file.name
                }

    return endpoints


def create_postman_request(method, path, description=""):
    """Create a Postman request object."""
    host = "localhost"
    port = "8080"
    protocol = "http"

    # Split path into segments
    path_segments = [p for p in path.split("/") if p]

    request = {
        "name": description or path.split("/")[-1].title(),
        "request": {
            "method": method,
            "header": [],
            "url": {
                "raw": f"{protocol}://{host}:{port}{path}",
                "protocol": protocol,
                "host": [host],
                "port": port,
                "path": path_segments
            },
            "description": description or f"{method} endpoint"
        },
        "response": []
    }

    if method == "POST":
        request["request"]["header"].append({
            "key": "Content-Type",
            "value": "application/json"
        })
        request["request"]["body"] = {
            "mode": "raw",
            "raw": '{\n  "message": "Your request here"\n}'
        }

    return request


def group_endpoints_by_category(endpoints):
    """Group endpoints by category (first path segment or controller name)."""
    grouped = {}

    for key, endpoint in endpoints.items():
        # Use first path segment or default to "API"
        path_parts = endpoint["path"].split("/")
        category = next((p for p in path_parts if p and p != "api"), "API")
        category = category.title()

        if category not in grouped:
            grouped[category] = []
        grouped[category].append(endpoint)

    return grouped


def load_collection():
    """Load existing Postman collection."""
    if os.path.exists(COLLECTION_PATH):
        with open(COLLECTION_PATH, 'r') as f:
            return json.load(f)

    # Return template
    return {
        "info": {
            "_postman_id": "spring-ai-mcp-collection",
            "name": "Spring AI MCP Server",
            "description": "REST API endpoints for Spring AI MCP Server",
            "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json",
            "_exporter_id": "1"
        },
        "item": []
    }


def save_collection(collection):
    """Save Postman collection to file."""
    os.makedirs(os.path.dirname(COLLECTION_PATH), exist_ok=True)
    with open(COLLECTION_PATH, 'w') as f:
        json.dump(collection, f, indent=2)
    print(f"✓ Updated Postman collection: {COLLECTION_PATH}")


def update_collection():
    """Update Postman collection based on controllers."""
    endpoints = extract_endpoints()

    if not endpoints:
        print("No endpoints found in controllers")
        return

    grouped = group_endpoints_by_category(endpoints)
    collection = load_collection()

    # Rebuild item list
    collection["item"] = []

    for category in sorted(grouped.keys()):
        group_item = {
            "name": category,
            "item": []
        }

        for endpoint in grouped[category]:
            request = create_postman_request(
                endpoint["method"],
                endpoint["path"],
                f"{endpoint['method']} {endpoint['path'].split('/')[-1]}"
            )
            group_item["item"].append(request)

        collection["item"].append(group_item)

    save_collection(collection)
    print(f"✓ Found {len(endpoints)} endpoint(s)")
    for key in sorted(endpoints.keys()):
        print(f"  - {key}")


if __name__ == "__main__":
    update_collection()
