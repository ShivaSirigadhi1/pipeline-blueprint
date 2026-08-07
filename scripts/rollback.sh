#!/usr/bin/env bash
# =============================================================================
# Rollback helper script — rolls back an ArgoCD application to previous revision
# Usage: ./scripts/rollback.sh <environment> [revision]
#   environment: dev | staging | production
#   revision:    ArgoCD revision number (default: previous)
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <environment> [revision]"
    echo "  environment: dev | staging | production"
    echo "  revision:    ArgoCD revision number (default: previous)"
    exit 1
fi

ENVIRONMENT="$1"
REVISION="${2:-}"
ARGOCD_SERVER="${ARGOCD_SERVER:-argocd.example.com}"
ARGOCD_AUTH_TOKEN="${ARGOCD_AUTH_TOKEN:-}"

# Map environment to ArgoCD app name
case "${ENVIRONMENT}" in
    dev)
        APP_NAME="blueprint-app-dev"
        NAMESPACE="blueprint-dev"
        ;;
    staging)
        APP_NAME="blueprint-app-staging"
        NAMESPACE="blueprint-staging"
        ;;
    production)
        APP_NAME="blueprint-app-production"
        NAMESPACE="blueprint-production"
        ;;
    *)
        echo "Unknown environment: ${ENVIRONMENT}"
        echo "Valid options: dev, staging, production"
        exit 1
        ;;
esac

echo "=== Rolling back ${ENVIRONMENT} ==="

# Get deployment history
echo "Deployment history:"
argocd app get "${APP_NAME}" \
    --server "${ARGOCD_SERVER}" \
    --auth-token "${ARGOCD_AUTH_TOKEN}" \
    --insecure

# Rollback to specified revision or previous
ROLLBACK_ARGS=("${APP_NAME}" "--server" "${ARGOCD_SERVER}" "--auth-token" "${ARGOCD_AUTH_TOKEN}" "--insecure")
if [[ -n "${REVISION}" ]]; then
    ROLLBACK_ARGS+=("${REVISION}")
fi

argocd app rollback "${ROLLBACK_ARGS[@]}"

# Wait for rollback to complete
kubectl rollout status deployment/blueprint-app \
    -n "${NAMESPACE}" --timeout=600s

echo "=== Rollback to ${ENVIRONMENT} complete ==="