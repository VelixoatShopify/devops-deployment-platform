
#!/bin/bash

set -Eeuo pipefail

PROJECT_DIR="$HOME/devops-training/devops-deployment-platform"
CONTAINER_NAME="deployment-platform"
HEALTH_URL="http://localhost:5000/health"
MAX_ATTEMPTS=15

cd "$PROJECT_DIR"

# Read the currently deployed image before making changes.
PREVIOUS_IMAGE=$(sudo docker inspect \
    --format='{{.Config.Image}}' \
    "$CONTAINER_NAME" 2>/dev/null || true)

PREVIOUS_TAG="${PREVIOUS_IMAGE##*:}"


deployment_failed() {
    echo ""
    echo "=================================="
    echo " DEPLOYMENT FAILED"
    echo "=================================="

    echo "Collecting diagnostic information..."

    sudo docker compose logs --tail=50 || true
    sudo docker compose ps -a || true

    if [[ -n "$PREVIOUS_TAG" ]]; then

        echo ""
        echo "Attempting rollback to: $PREVIOUS_TAG"

        if sudo docker image inspect \
            "ghcr.io/velixoatshopify/devops-deployment-platform:$PREVIOUS_TAG" \
            >/dev/null 2>&1; then

            if sudo env IMAGE_TAG="$PREVIOUS_TAG" \
                docker compose up -d; then

                echo "Waiting for rollback health verification..."

                ROLLBACK_HEALTHY=false

                for attempt in $(seq 1 "$MAX_ATTEMPTS"); do

                    STATUS=$(sudo docker inspect \
                        --format='{{.State.Health.Status}}' \
                        "$CONTAINER_NAME" 2>/dev/null || echo "missing")

                    echo "Rollback attempt $attempt/$MAX_ATTEMPTS: $STATUS"

                    if [[ "$STATUS" == "healthy" ]]; then

                        if curl --fail --silent "$HEALTH_URL" >/dev/null; then
                            ROLLBACK_HEALTHY=true
                            break
                        fi

                    fi

                    sleep 2
                done

                if [[ "$ROLLBACK_HEALTHY" == true ]]; then
                    echo "ROLLBACK SUCCESSFUL: Previous version is healthy."
                else
                    echo "ROLLBACK FAILED: Previous version did not become healthy."
                    sudo docker compose logs --tail=50 || true
                fi

            else
                echo "Rollback deployment command failed."
            fi

        else
            echo "Previous image is unavailable locally."
            echo "Automatic rollback could not be completed."
        fi

    else
        echo "No previous image was found for rollback."
    fi

    exit 1
}


echo "=================================="
echo " Starting GHCR Deployment"
echo "=================================="

# Read the desired tag from .env.
IMAGE_TAG=$(grep '^IMAGE_TAG=' .env | cut -d '=' -f2-)

if [[ -z "$IMAGE_TAG" ]]; then
    echo "ERROR: IMAGE_TAG is missing from .env"
    exit 1
fi

IMAGE="ghcr.io/velixoatshopify/devops-deployment-platform:$IMAGE_TAG"

echo "[1/5] Pulling image: $IMAGE"

sudo docker compose pull || deployment_failed

echo "[2/5] Starting application..."

sudo docker compose up -d || deployment_failed

echo "[3/5] Waiting for container health..."

HEALTHY=false

for attempt in $(seq 1 "$MAX_ATTEMPTS"); do

    STATUS=$(sudo docker inspect \
        --format='{{.State.Health.Status}}' \
        "$CONTAINER_NAME") || deployment_failed

    echo "Attempt $attempt/$MAX_ATTEMPTS: $STATUS"

    if [[ "$STATUS" == "healthy" ]]; then
        HEALTHY=true
        break
    fi

    if [[ "$STATUS" == "unhealthy" ]]; then
        deployment_failed
    fi

    sleep 2
done

if [[ "$HEALTHY" != true ]]; then
    echo "ERROR: Health check timed out."
    deployment_failed
fi

echo "[4/5] Testing HTTP health endpoint..."

if ! curl --fail --silent "$HEALTH_URL"; then
    echo "ERROR: Application HTTP health check failed."
    deployment_failed
fi

echo ""
echo "[5/5] Final deployment status..."

sudo docker compose ps

echo ""
echo "=================================="
echo " DEPLOYMENT COMPLETED SUCCESSFULLY"
echo " Image: $IMAGE"
echo "=================================="
