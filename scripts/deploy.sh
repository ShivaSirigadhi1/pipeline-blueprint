#!/usr/bin/env bash
# =============================================================================
# Deploy helper script — updates ArgoCD image tag and syncs
# Usage: ./scripts/deploy.sh <environment> <image-tag>
#   environment: dev | staging | production
#   image-tag:  sha-abc1234
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

if [[ $# -lt 2 ]]; then
    echo "Usage: $0 <environment> <image-tag>"
    echo "  environment: dev | staging | production"
    echo "  image-tag:   sha-abc1234"
    exit 1
fi

ENVIRONMENT="$1"
IMAGE_TAG="$2"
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

echo "=== Deploying ${IMAGE_TAG} to ${ENVIRONMENT} ==="

# Update image tag in ArgoCD
argocd app set "${APP_NAME}" \
    --parameter image.tag="${IMAGE_TAG}" \
    --server "${ARGOCD_SERVER}" \
    --auth-token "${ARGOCD_AUTH_TOKEN}" \
    --insecure

# Sync the application
argocd app sync "${APP_NAME}" \
    --server "${ARGOCD_SERVER}" \
    --auth-token "${ARGOCD_AUTH_TOKEN}" \
    --insecure \
    --timeout 600

# Wait for rollout
kubectl rollout status deployment/blueprint-app \
    -n "${NAMESPACE}" --timeout=600s

echo "=== Deployment to ${ENVIRONMENT} complete ==="