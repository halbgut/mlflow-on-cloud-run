#!/bin/bash
set -e

# Load environment variables from .env file
if [ ! -f .env ]; then
    echo "Error: .env file not found. Please create one based on .env.example"
    exit 1
fi

# Export all variables from .env file
export $(grep -v '^#' .env | xargs)

# Validate required variables
REQUIRED_VARS=(
    "MLFLOW_FLASK_SERVER_SECRET_KEY"
    "GCS_BUCKET_URL"
    "ALLOWED_HOSTS"
    "ADMIN_USERNAME"
    "ADMIN_PASSWORD"
    "PROJECT_ID"
    "REGION"
    "SERVICE_NAME"
    "SERVICE_ACCOUNT"
    "IMAGE_REGISTRY"
)

for var in "${REQUIRED_VARS[@]}"; do
    if [ -z "${!var}" ]; then
        echo "Error: $var is not set in .env file"
        exit 1
    fi
done

# Build Docker image with build arguments
echo "Building Docker image..."
IMAGE_TAG="${IMAGE_REGISTRY}:latest"

docker buildx build \
    --platform=linux/amd64 \
    --build-arg GCS_BUCKET_URL="${GCS_BUCKET_URL}" \
    --build-arg ALLOWED_HOSTS="${ALLOWED_HOSTS}" \
    --push \
    -t "${IMAGE_TAG}" \
    .

# Deploy to Cloud Run
echo "Deploying to Cloud Run..."
# Note: For production, consider using --set-secrets with Google Secret Manager instead of --set-env-vars
gcloud run deploy "${SERVICE_NAME}" \
    --image="${IMAGE_TAG}" \
    --region="${REGION}" \
    --project="${PROJECT_ID}" \
    --service-account="${SERVICE_ACCOUNT}" \
    --platform=managed \
    --allow-unauthenticated \
    --cpu=2 \
    --memory=4Gi \
    --max-instances=10 \
    --timeout=300 \
    --concurrency=80 \
    --port=5000 \
    --set-env-vars="MLFLOW_FLASK_SERVER_SECRET_KEY=${MLFLOW_FLASK_SERVER_SECRET_KEY},ADMIN_USERNAME=${ADMIN_USERNAME},ADMIN_PASSWORD=${ADMIN_PASSWORD}"

echo "Deployment complete!"
echo "Service URL: https://${SERVICE_NAME}-$(gcloud projects describe ${PROJECT_ID} --format='value(projectNumber)').${REGION}.run.app"
