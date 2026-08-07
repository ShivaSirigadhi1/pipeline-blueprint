# Setup Guide

## Prerequisites

Before you begin, ensure you have:

1. **GitHub repository** created (public or private)
2. **Kubernetes cluster** (EKS, GKE, AKS, or any K8s 1.28+)
3. **Container registry** access (default: ghcr.io)
4. **ArgoCD** installed on your cluster
5. **GitHub Actions** enabled on your repository

## Step 1: Initialize the Template

```bash
# Clone the template
git clone https://github.com/your-org/blueprint-app.git
cd blueprint-app

# Install Python dependencies
cd app && pip install -r requirements.txt
cd ..
```

## Step 2: Configure Template Variables

Update the following files with your organization's values:

### `.github/workflows/` — Container Registry
```yaml
# In all workflow files, change:
IMAGE_REGISTRY: ghcr.io/your-org
IMAGE_NAME: your-app-name
```

### `k8s/` — Namespace Prefix
Edit `k8s/base/kustomization.yaml`:
```yaml
namePrefix: your-app-
namespace: your-app-system
```

### `k8s/argocd/` — Repository URL
Edit all files in `k8s/argocd/apps/`:
```yaml
spec:
  source:
    repoURL: https://github.com/your-org/your-repo
```

## Step 3: Configure GitHub Secrets

Add these secrets to your GitHub repository (Settings → Secrets and variables → Actions):

| Secret | Description |
|--------|-------------|
| `ARGOCD_AUTH_TOKEN` | ArgoCD authentication token |
| `SLACK_WEBHOOK_URL` | Slack webhook for deployment notifications |
| `GITHUB_TOKEN` | Auto-provided by GitHub Actions |

## Step 4: Deploy ArgoCD and Bootstrap

```bash
# Install ArgoCD
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Create the blueprint project
kubectl apply -f k8s/argocd/project.yaml

# Create the monitoring application
kubectl apply -f k8s/argocd/monitoring/app-monitoring.yaml

# Create the dev application
kubectl apply -f k8s/argocd/apps/app-dev.yaml
```

## Step 5: Push First Commit and Verify CI

```bash
git add .
git commit -m "Initial commit: CI/CD pipeline with SecOps and Observability"
git push origin main
```

The CI pipeline will automatically trigger. Monitor it at:
`https://github.com/your-org/your-repo/actions`

## Step 6: Verify ArgoCD Syncs to Dev

```bash
# Check ArgoCD applications
argocd app list

# Check sync status
argocd app get blueprint-app-dev

# View the running application
kubectl get pods -n blueprint-dev
kubectl get svc -n blueprint-dev
```

## Step 7: Deploy Observability Stack

The monitoring stack is deployed automatically via ArgoCD (sync-wave: 0).
To verify:

```bash
# Check Prometheus
kubectl get pods -n monitoring

# Port-forward Grafana
kubectl port-forward svc/grafana 3000:80 -n monitoring

# Access Grafana at http://localhost:3000
# Default credentials: admin/admin
```

## Step 8: Deploy Security Stack

```bash
# Deploy OPA (Gatekeeper)
kubectl apply -f security/opa/install.yaml

# Deploy Trivy operator
kubectl apply -f security/trivy/trivy-operator.yaml

# Deploy Vault
kubectl apply -f security/vault/vault-config.yaml
```

## Template Variables

| Variable | Default | File(s) |
|----------|---------|---------|
| `IMAGE_REGISTRY` | `ghcr.io/your-org` | `.github/workflows/*.yaml` |
| `IMAGE_NAME` | `blueprint-app` | `.github/workflows/*.yaml` |
| `ARGOCD_SERVER` | `argocd.example.com` | `.github/workflows/cd-*.yaml` |
| `namePrefix` | `blueprint-` | `k8s/base/kustomization.yaml` |
| `namespace` | `blueprint-system` | `k8s/base/kustomization.yaml` |
| `repoURL` | `https://github.com/your-org/blueprint-app` | `k8s/argocd/apps/*.yaml` |
| `allowed_registries` | `ghcr.io/your-org` | `security/opa/policies/require_image_source.rego` |

## Next Steps

- [Customize the template](CUSTOMIZATION.md) for your application
- Review the [Architecture](ARCHITECTURE.md) for detailed design
- Read the [Runbook](RUNBOOK.md) for operational procedures