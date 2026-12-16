$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$EnvDocker = Join-Path $RepoRoot ".env.docker"
$VercelUrl = "https://lexi-guard-zeta.vercel.app/"

function Test-EndpointOk {
    param([string]$Url)
    try {
        $resp = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 4 -Headers @{ "ngrok-skip-browser-warning" = "true" }
        return ($resp.StatusCode -eq 200)
    } catch {
        return $false
    }
}

function Read-EnvFile {
    param([string]$Path)
    $map = @{}
    foreach ($line in Get-Content $Path) {
        $trimmed = $line.Trim()
        if (-not $trimmed -or $trimmed.StartsWith("#")) { continue }
        $idx = $trimmed.IndexOf("=")
        if ($idx -gt 0) {
            $k = $trimmed.Substring(0, $idx).Trim()
            $v = $trimmed.Substring($idx + 1).Trim()
            $map[$k] = $v
        }
    }
    return $map
}

function Ensure-DockerRunning {
    $null = docker info 2>$null
    if ($LASTEXITCODE -eq 0) {
        return $true
    }

    $dockerDesktop = "C:\Program Files\Docker\Docker\Docker Desktop.exe"
    if (-not (Test-Path $dockerDesktop)) {
        Write-Host "Docker Desktop was not found at $dockerDesktop." -ForegroundColor Red
        return $false
    }

    Write-Host "Starting Docker Desktop..." -ForegroundColor Cyan
    Start-Process $dockerDesktop

    for ($i = 0; $i -lt 45; $i++) {
        Start-Sleep -Seconds 2
        $null = docker info 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "Docker Desktop is ready." -ForegroundColor Green
            return $true
        }
    }

    Write-Host "Timed out waiting for Docker Desktop." -ForegroundColor Red
    return $false
}

Write-Host "=== Starting LexiGuard ===" -ForegroundColor Magenta

if (-not (Test-Path $EnvDocker)) {
    Write-Host "Missing $EnvDocker." -ForegroundColor Red
    Write-Host "Copy .env.docker.example to .env.docker and set NGROK_AUTHTOKEN + NGROK_DOMAIN first." -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

$envVars = Read-EnvFile $EnvDocker
$ngrokDomain = $envVars["NGROK_DOMAIN"]
$ngrokToken = $envVars["NGROK_AUTHTOKEN"]
$n8nHostPort = if ($envVars["N8N_HOST_PORT"]) { $envVars["N8N_HOST_PORT"] } else { "5679" }

if (-not $ngrokDomain -or $ngrokDomain -like "your-*") {
    Write-Host "NGROK_DOMAIN is not configured in $EnvDocker." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}
if (-not $ngrokToken -or $ngrokToken -like "your_*") {
    Write-Host "NGROK_AUTHTOKEN is not configured in $EnvDocker." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

if (-not (Ensure-DockerRunning)) {
    Read-Host "Docker Desktop is required. Press Enter to exit"
    exit 1
}

# Stop EduGenie containers if running so only LexiGuard is active and holds the static ngrok domain
$runningEdugenie = @(docker ps --filter "name=^edugenie-" --format "{{.Names}}" 2>$null | Where-Object { $_ })
if ($runningEdugenie.Count -gt 0) {
    Write-Host "Stopping EduGenie containers ($($runningEdugenie -join ', '))..." -ForegroundColor Yellow
    docker stop @runningEdugenie | Out-Null
}

$LocalHealthUrl = "http://localhost:$n8nHostPort/healthz"
$NgrokHealthUrl = "https://$ngrokDomain/healthz"

$runningLexiguard = @(docker ps --filter "name=^lexiguard-" --format "{{.Names}}" 2>$null | Where-Object { $_ })
if (-not ($runningLexiguard -contains "lexiguard-n8n" -and $runningLexiguard -contains "lexiguard-ngrok")) {
    Write-Host "Starting LexiGuard containers (lexiguard-n8n on :$n8nHostPort + lexiguard-ngrok)..." -ForegroundColor Cyan
    Push-Location $RepoRoot
    docker compose --env-file $EnvDocker up -d
    Pop-Location
} else {
    Write-Host "LexiGuard containers are already running." -ForegroundColor Green
}

Write-Host "Waiting for local n8n ($LocalHealthUrl) and ngrok tunnel ($NgrokHealthUrl)..." -ForegroundColor Cyan
$ready = $false
for ($i = 0; $i -lt 25; $i++) {
    if ((Test-EndpointOk $LocalHealthUrl) -and (Test-EndpointOk $NgrokHealthUrl)) {
        $ready = $true
        break
    }
    Start-Sleep -Seconds 1
}

if ($ready) {
    Write-Host "LexiGuard backend and ngrok tunnel are online!" -ForegroundColor Green
} else {
    Write-Host "Warning: Tunnel did not respond in time. Check 'docker logs lexiguard-ngrok'." -ForegroundColor Yellow
}

Write-Host "Opening $VercelUrl ..." -ForegroundColor Cyan
Start-Process $VercelUrl
