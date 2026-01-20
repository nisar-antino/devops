#!/bin/bash

# 1. Check Prerequisites
echo "Checking prerequisites..."
if ! command -v docker &> /dev/null; then
    echo "Error: docker is not installed."
    exit 1
fi

# Check for docker-compose or docker compose
if command -v docker-compose &> /dev/null; then
    DOCKER_COMPOSE="docker-compose"
elif docker compose version &> /dev/null; then
    DOCKER_COMPOSE="docker compose"
else
    echo "Error: docker-compose is not installed."
    exit 1
fi

# 2. Clean State
echo "Cleaning previous state..."
$DOCKER_COMPOSE down -v

# 3. Build & Launch
echo "Building and launching..."
$DOCKER_COMPOSE up --build -d

# 4. Health Check
echo "Waiting for application to be healthy..."
MAX_RETRIES=30
COUNT=0
URL="http://localhost"

while [ $COUNT -lt $MAX_RETRIES ]; do
    if curl -s -f "$URL" > /dev/null; then
        echo "[SUCCESS] Application is live at $URL"
        exit 0
    fi
    echo "Waiting for service... ($COUNT/$MAX_RETRIES)"
    sleep 5
    COUNT=$((COUNT+1))
done

echo "Error: Application failed to start."
exit 1
