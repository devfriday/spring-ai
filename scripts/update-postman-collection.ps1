#!/usr/bin/env pwsh
<#
.SYNOPSIS
Auto-update Postman collection based on Spring controller annotations.
.DESCRIPTION
Scans controller files for request mappings and updates the Postman collection.
#>

$CollectionPath = "postman/spring-ai.postman_collection.json"
$ControllerDir = "src/main/java/com/codex/springai/controller"

function Get-ControllerEndpoints {
    $endpoints = @{}

    if (-not (Test-Path $ControllerDir)) {
        Write-Warning "Controller directory not found: $ControllerDir"
        return $endpoints
    }

    Get-ChildItem $ControllerDir -Filter "*.java" | ForEach-Object {
        $content = Get-Content $_.FullName -Raw

        # Extract class-level @RequestMapping
        $classMapping = [regex]::Match($content, '@RequestMapping\("([^"]+)"\)')
        $basePath = if ($classMapping.Success) { $classMapping.Groups[1].Value } else { "/api" }

        # Extract method-level mappings
        $patterns = @(
            @{ Regex = '@PostMapping\("([^"]+)"\)\s+public\s+\w+\s+(\w+)'; Method = 'POST' },
            @{ Regex = '@GetMapping\("([^"]+)"\)\s+public\s+\w+\s+(\w+)'; Method = 'GET' },
            @{ Regex = '@PutMapping\("([^"]+)"\)\s+public\s+\w+\s+(\w+)'; Method = 'PUT' },
            @{ Regex = '@DeleteMapping\("([^"]+)"\)\s+public\s+\w+\s+(\w+)'; Method = 'DELETE' }
        )

        foreach ($patternObj in $patterns) {
            $regex = [regex]::new($patternObj.Regex)
            $matches = $regex.Matches($content)

            foreach ($match in $matches) {
                $path = $match.Groups[1].Value
                $funcName = $match.Groups[2].Value
                $fullPath = "$basePath/$path".Replace("//", "/")

                $key = "$($patternObj.Method):$fullPath"
                $endpoints[$key] = @{
                    Method = $patternObj.Method
                    Path = $fullPath
                    Function = $funcName
                    File = $_.Name
                }
            }
        }
    }

    return $endpoints
}

function New-PostmanRequest {
    param(
        [string]$Method,
        [string]$Path,
        [string]$Description = ""
    )

    $host = "localhost"
    $port = "8080"
    $protocol = "http"
    $pathSegments = @($Path -split "/" | Where-Object { $_ -ne "" })

    $request = @{
        name = $Description -ne "" ? $Description : ($Path -split "/" | Select-Object -Last 1).Substring(0, 1).ToUpper() + ($Path -split "/" | Select-Object -Last 1).Substring(1).ToLower()
        request = @{
            method = $Method
            header = @()
            url = @{
                raw = "$protocol`://$host`:$port$Path"
                protocol = $protocol
                host = @($host)
                port = $port
                path = $pathSegments
            }
            description = $Description -ne "" ? $Description : "$Method endpoint"
        }
        response = @()
    }

    if ($Method -eq "POST") {
        $request.request.header += @{
            key = "Content-Type"
            value = "application/json"
        }
        $request.request.body = @{
            mode = "raw"
            raw = "{`n  `"message`": `"Your request here`"`n}"
        }
    }

    return $request
}

function Group-EndpointsByCategory {
    param([hashtable]$Endpoints)

    $grouped = @{}

    foreach ($key in $Endpoints.Keys) {
        $endpoint = $Endpoints[$key]
        $pathParts = $endpoint.Path -split "/"
        $category = ($pathParts | Where-Object { $_ -ne "" -and $_ -ne "api" } | Select-Object -First 1)
        if (-not $category) { $category = "API" }
        $category = (Get-Culture).TextInfo.ToTitleCase($category)

        if (-not $grouped.ContainsKey($category)) {
            $grouped[$category] = @()
        }
        $grouped[$category] += $endpoint
    }

    return $grouped
}

function Get-PostmanCollection {
    if (Test-Path $CollectionPath) {
        return Get-Content $CollectionPath | ConvertFrom-Json
    }

    return @{
        info = @{
            _postman_id = "spring-ai-mcp-collection"
            name = "Spring AI MCP Server"
            description = "REST API endpoints for Spring AI MCP Server"
            schema = "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
            _exporter_id = "1"
        }
        item = @()
    }
}

function Update-PostmanCollection {
    $endpoints = Get-ControllerEndpoints

    if ($endpoints.Count -eq 0) {
        Write-Host "No endpoints found in controllers"
        return
    }

    $grouped = Group-EndpointsByCategory $endpoints
    $collection = Get-PostmanCollection

    $collection.item = @()

    foreach ($category in ($grouped.Keys | Sort-Object)) {
        $groupItem = @{
            name = $category
            item = @()
        }

        foreach ($endpoint in $grouped[$category]) {
            $pathSegment = $endpoint.Path -split "/" | Select-Object -Last 1
            $request = New-PostmanRequest -Method $endpoint.Method -Path $endpoint.Path -Description "$($endpoint.Method) $pathSegment"
            $groupItem.item += $request
        }

        $collection.item += $groupItem
    }

    New-Item -ItemType Directory -Force -Path (Split-Path $CollectionPath) | Out-Null
    $collection | ConvertTo-Json -Depth 10 | Set-Content $CollectionPath

    Write-Host "✓ Updated Postman collection: $CollectionPath"
    Write-Host "✓ Found $($endpoints.Count) endpoint(s)"
    foreach ($key in ($endpoints.Keys | Sort-Object)) {
        Write-Host "  - $key"
    }
}

Update-PostmanCollection
