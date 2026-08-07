#!/usr/bin/env bash
# =============================================================================
# Setup script — one-time project initialization
# Usage: ./scripts/setup.sh
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "=============================================="
echo "  Pipeline Blueprint — Project Setup"
echo "=============================================="
echo ""

# Collect project configuration
read -r -p "Project name (e.g., my-app): " PROJECT_NAME
read -r -p "Container registry (e.g., ghcr.io/your-org): " IMAGE_REGISTRY
read -r -p "ArgoCD server URL (e.g., argocd.example.com): " ARGOCD_SERVER
read -r -p "GitHub repo URL (e.g., https://github.com/your-org/your-repo): " REPO_URL
read -r -p "K8s namespace prefix (e.g., myapp): " NAMESPACE_PREFIX
read -r -p "Cluster domain (e.g., example.com): " CLUSTER_DOMAIN

echo ""
echo "=== Updating template variables ==="

# Update CI workflow
sed -i "s|IMAGE_REGISTRY: ghcr.io/\${{ github.repository_owner }}|IMAGE_REGISTRY: ${IMAGE_REGISTRY}|g" \
    "${PROJECT_DIR}/.github/workflows/ci.yaml"
sed -i "s|IMAGE_NAME: blueprint-app|IMAGE_NAME: ${PROJECT_NAME}|g" \
    "${PROJECT_DIR}/.github/workflows/ci.yaml"

# Update CD workflows
for workflow in "${PROJECT_DIR}"/.github/workflows/cd-*.yaml; do
    sed -i "s|IMAGE_REGISTRY: ghcr.io/\${{ github.repository_owner }}|IMAGE_REGISTRY: ${IMAGE_REGISTRY}|g" "$workflow"
    sed -i "s|IMAGE_NAME: blueprint-app|IMAGE_NAME: ${PROJECT_NAME}|g" "$workflow"
    sed -i "s|ARGOCD_SERVER: argocd.example.com|ARGOCD_SERVER: ${ARGOCD_SERVER}|g" "$workflow"
done

# Update Kustomize base
sed -i "s|namePrefix: blueprint-|namePrefix: ${NAMESPACE_PREFIX}-|g" \
    "${PROJECT_DIR}/k8s/base/kustomization.yaml"
sed -i "s|namespace: blueprint-system|namespace: ${NAMESPACE_PREFIX}-system|g" \
    "${PROJECT_DIR}/k8s/base/kustomization.yaml"

# Update Kustomize overlays
for overlay in dev staging production; do
    sed -i "s|namespace: blueprint-${overlay}|namespace: ${NAMESPACE_PREFIX}-${overlay}|g" \
        "${PROJECT_DIR}/k8s/overlays/${overlay}/kustomization.yaml"
    sed -i "s|ghcr.io/your-org/blueprint-app|${IMAGE_REGISTRY}/${PROJECT_NAME}|g" \
        "${PROJECT_DIR}/k8s/overlays/${overlay}/kustomization.yaml"
done

# Update deployment image
sed -i "s|ghcr.io/your-org/blueprint-app:latest|${IMAGE_REGISTRY}/${PROJECT_NAME}:latest|g" \
    "${PROJECT_DIR}/k8s/base/deployment.yaml"

# Update ArgoCD applications
sed -i "s|repoURL: https://github.com/your-org/blueprint-app|repoURL: ${REPO_URL}|g" \
    "${PROJECT_DIR}/k8s/argocd/apps/app-*.yaml"
sed -i "s|https://dev.blueprint.example.com|https://dev.${CLUSTER_DOMAIN}|g" \
    "${PROJECT_DIR}/k8s/argocd/apps/app-dev.yaml"
sed -i "s|https://staging.blueprint.example.com|https://staging.${CLUSTER_DOMAIN}|g" \
    "${PROJECT_DIR}/k8s/argocd/apps/app-staging.yaml"
sed -i "s|https://blueprint.example.com|https://${CLUSTER_DOMAIN}|g" \
    "${PROJECT_DIR}/k8s/argocd/apps/app-production.yaml"

# Update OPA allowed registries
sed -i "s|ghcr.io/your-org|${IMAGE_REGISTRY}|g" \
    "${PROJECT_DIR}/security/opa/policies/require_image_source.rego"

# Update Makefile
sed -i "s|DOCKER_IMAGE ?= ghcr.io/your-org/blueprint-app|DOCKER_IMAGE ?= ${IMAGE_REGISTRY}/${PROJECT_NAME}|g" \
    "${PROJECT_DIR}/Makefile"

# Update CODEOWNERS
sed -i "s|@your-org|@your-org|g" "${PROJECT_DIR}/CODEOWNERS"

# Update Dockerfile labels
sed -i "s|github.com/your-org/blueprint-app|${REPO_URL}|g" \
    "${PROJECT_DIR}/app/Dockerfile"

echo ""
echo "=== Setup complete! ==="
echo ""
echo "Next steps:"
echo "  1. Review the updated files for any additional changes needed"
echo "  2. Configure GitHub secrets (see docs/SETUP.md)"
echo "  3. Push the first commit:"
echo "     git add ."
echo "     git commit -m \"Initial setup: ${PROJECT_NAME}\""
echo "     git push origin main"
echo ""
echo "See docs/SETUP.md for detailed instructions."