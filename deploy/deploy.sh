
#!/usr/bin/env bash
set -Eeuo pipefail

TAG="${1:-}"
COMMIT_SHA="${2:-}"
FORCE_FAIL="${3:-}"

if [[ -z "$TAG" ]]; then
    echo "Usage: ./deploy.sh <image-tag> <commit-sha> [force-fail]"
    exit 1
fi

if [[ ! "$TAG" =~ ^[a-zA-Z0-9._-]+$ ]]; then
    echo "Error: Invalid image tag."
    exit 1
fi

cd "$(dirname "$0")/.."

LOG_FILE="deploy.log"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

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

# Identify the currently running deployment before changing anything.
PREVIOUS_BACKEND_ID="$(docker compose ps -q backend)"

if [[ -z "$PREVIOUS_BACKEND_ID" ]]; then
    log "FAILED: Cannot identify the previous running backend."
    exit 1
fi

PREVIOUS_IMAGE="$(docker inspect "$PREVIOUS_BACKEND_ID" --format '{{.Config.Image}}')"
PREVIOUS_TAG="${PREVIOUS_IMAGE##*:}"

PREVIOUS_SHA="$(docker inspect "$PREVIOUS_BACKEND_ID" \
    --format '{{range .Config.Env}}{{println .}}{{end}}' \
    | sed -n 's/^GIT_SHA=//p' | head -n 1)"

if [[ -z "$PREVIOUS_TAG" || -z "$PREVIOUS_SHA" ]]; then
    log "FAILED: Could not identify the previous image tag or commit."
    exit 1
fi

log "Previous deployment: $PREVIOUS_TAG ($PREVIOUS_SHA)"
log "Starting deployment: $TAG ($COMMIT_SHA)"

check_health() {
    for attempt in {1..12}; do
        if docker compose exec -T backend node -e '
            fetch("http://localhost:3000/api/health")
              .then(async response => {
                const data = await response.json();
                process.exit(
                  response.ok &&
                  data.status === "ok" &&
                  data.db === "connected" ? 0 : 1
                );
              })
              .catch(() => process.exit(1));
        '; then
            return 0
        fi

        sleep 10
    done

    return 1
}

rollback() {
    log "Starting rollback to $PREVIOUS_TAG"

    export APP_VERSION="$PREVIOUS_TAG"
    export GIT_SHA="$PREVIOUS_SHA"

    if ! docker compose pull; then
        log "ROLLBACK_FAILED: Could not pull previous images."
        return 1
    fi

    if ! docker compose up -d --no-build --remove-orphans; then
        log "ROLLBACK_FAILED: Could not restart previous deployment."
        return 1
    fi

    if ! check_health; then
        log "ROLLBACK_FAILED: Previous deployment did not pass health check."
        return 1
    fi

    log "REVERTED: Successfully restored $PREVIOUS_TAG ($PREVIOUS_SHA)"
    return 0
}

export APP_VERSION="$TAG"
export GIT_SHA="${COMMIT_SHA:-manual-deploy}"

if ! docker compose pull; then
    log "FAILED: Could not pull candidate images for $TAG."
    rollback || true
    exit 1
fi

if ! docker compose up -d --no-build --remove-orphans; then
    log "FAILED: Could not start candidate deployment $TAG."
    rollback || true
    exit 1
fi

if [[ "$FORCE_FAIL" == "force-fail" ]]; then
    log "FAILED: Deliberate health-gate failure requested for testing."
    rollback || true
    exit 1
fi

if ! check_health; then
    log "FAILED: Candidate deployment $TAG did not pass the health gate."
    rollback || true
    exit 1
fi

log "SUCCESS: Deployment $TAG passed the health gate."
docker compose ps

echo "Deployment completed successfully."
