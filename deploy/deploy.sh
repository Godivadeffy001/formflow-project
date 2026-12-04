#!/usr/bin/env bash
set -Eeuo pipefail

TAG="${1:-}"

if [[ -z "$TAG" ]]; then
    echo "Usage: ./deploy.sh <image-tag>"
    exit 1
fi

if [[ ! "$TAG" =~ ^[a-zA-Z0-9._-]+$ ]]; then
    echo "Error: Invalid image tag."
    exit 1
fi

cd "$(dirname "$0")/.."

if [[ ! -f .env ]]; then
    echo "Error: .env file not found."
    exit 1
fi

set -a
source .env
set +a

: "${DOCKERHUB_USER:?Missing DOCKERHUB_USER}"
: "${DB_PASSWORD:?Missing DB_PASSWORD}"

export POSTGRES_USER="formflow"
export POSTGRES_PASSWORD="$DB_PASSWORD"
export POSTGRES_DB="formflow"
export APP_VERSION="$TAG"
export GIT_SHA="${2:-${GIT_SHA:-manual-deploy}}"

echo "Deploying FormFlow version: $APP_VERSION"

docker compose pull
docker compose up -d --no-build --remove-orphans

echo "Checking deployment status..."
docker compose ps

echo "Deployment command completed."