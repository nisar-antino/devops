# Deploy Script for Windows PowerShell

Write-Host "Checking prerequisites..."
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "Error: docker is not installed." -ForegroundColor Red
    exit 1
}

# Determine Docker Compose command
$DOCKER_COMPOSE = "docker-compose"
if (-not (Get-Command docker-compose -ErrorAction SilentlyContinue)) {
    if (docker compose version) {
        $DOCKER_COMPOSE = "docker compose"
    } else {
        Write-Host "Error: docker-compose is not installed." -ForegroundColor Red
        exit 1
    }
}

# 2. Clean State
Write-Host "Cleaning previous state..."
Invoke-Expression "$DOCKER_COMPOSE down -v"

# 3. Build & Launch
Write-Host "Building and launching..."
Invoke-Expression "$DOCKER_COMPOSE up --build -d"

# 4. Health Check
Write-Host "Waiting for application to be healthy..."
$MAX_RETRIES = 30
$COUNT = 0
$URL = "http://localhost"

while ($COUNT -lt $MAX_RETRIES) {
    try {
        $response = Invoke-WebRequest -Uri $URL -UseBasicParsing -Method Head -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            Write-Host "[SUCCESS] Application is live at $URL" -ForegroundColor Green
            exit 0
        }
    } catch {
        # Ignore error and retry
    }
    
    Write-Host "Waiting for service... ($COUNT/$MAX_RETRIES)"
    Start-Sleep -Seconds 5
    $COUNT++
}

Write-Host "Error: Application failed to start." -ForegroundColor Red
exit 1
