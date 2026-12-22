
#!/bin/bash

set -e

PROJECT_DIR="$HOME/devops-training/devops-deployment-platform"
CONTAINER_NAME="deployment-platform"

deployment_failed() {
    echo ""
    echo "=================================="
    echo " DEPLOYMENT FAILED"
    echo "=================================="

    echo "Recent application logs:"

    sudo docker compose logs --tail=50 || true

    echo ""
    echo "Container status:"

    sudo docker compose ps -a || true

    exit 1
}

trap 'deployment_failed' ERR

echo "=================================="
echo " Starting Application Deployment"
echo "=================================="

cd "$PROJECT_DIR"

echo "[1/4] Building Docker image..."

sudo docker compose build || deployment_failed

echo "[2/4] Starting application..."

sudo docker compose up -d || deployment_failed

echo "[3/4] Waiting for application health..."

HEALTHY=false

for attempt in {1..15}; do

    STATUS=$(sudo docker inspect \
        --format='{{.State.Health.Status}}' \
        "$CONTAINER_NAME") || deployment_failed

    echo "Health status: $STATUS"

    if [ "$STATUS" = "healthy" ]; then
        HEALTHY=true
        echo "Application is healthy!"
        break
    fi

    if [ "$STATUS" = "unhealthy" ]; then
        deployment_failed
    fi

    sleep 2

done

if [ "$HEALTHY" = false ]; then
    echo "ERROR: Health check timed out."
    deployment_failed
fi

echo "[4/4] Deployment verification..."

sudo docker compose ps

echo "=================================="
echo " Deployment completed successfully"
echo "=================================="
