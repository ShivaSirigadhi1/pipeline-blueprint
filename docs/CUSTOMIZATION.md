# Customization Guide

## Replacing the Sample App

The sample app is a Python FastAPI application. To use your own app:

1. **Replace** `app/` directory with your application code
2. **Update** `app/Dockerfile` for your language/framework
3. **Update** `app/requirements.txt` or equivalent
4. **Update** `Makefile` build commands
5. **Update** CI workflow (`ci.yaml`) to use your language's test/lint tools

### Example: Node.js/TypeScript

```yaml
# In .github/workflows/ci.yaml, replace Python steps with:
- name: Setup Node.js
  uses: actions/setup-node@v4
  with:
    node-version: 20
    cache: npm

- name: Install dependencies
  run: npm ci

- name: Run linting
  run: npm run lint

- name: Run tests
  run: npm test -- --coverage
```

### Example: Go

```yaml
# In .github/workflows/ci.yaml, replace Python steps with:
- name: Set up Go
  uses: actions/setup-go@v5
  with:
    go-version: "1.22"

- name: Run linting
  uses: golangci/golangci-lint-action@v4

- name: Run tests
  run: go test -race -coverprofile=coverage.out ./...
```

## Adding New Services

For multi-service architecture:

1. **Add a new directory** under `app/` (e.g., `app/orders-service/`)
2. **Add Dockerfile** for each service
3. **Add CI job** in `ci.yaml` using the same pattern
4. **Add Kustomize base** for each service
5. **Add ArgoCD Application** for each service

## Changing Container Registry

### Change to Amazon ECR
```yaml
# In .github/workflows/ci.yaml
env:
  IMAGE_REGISTRY: 123456789012.dkr.ecr.us-east-1.amazonaws.com
  IMAGE_NAME: my-app

# Add AWS login step:
- name: Login to ECR
  uses: aws-actions/amazon-ecr-login@v2
```

### Change to Docker Hub
```yaml
env:
  IMAGE_REGISTRY: docker.io/your-org
  IMAGE_NAME: my-app

- name: Login to Docker Hub
  uses: docker/login-action@v3
  with:
    username: ${{ secrets.DOCKER_USERNAME }}
    password: ${{ secrets.DOCKER_PASSWORD }}
```

## Customizing OPA Policies

Edit files in `security/opa/policies/`:

### Update Allowed Registries
```rego
# In require_image_source.rego
allowed_registries := {
    "ghcr.io/your-org",
    "123456789012.dkr.ecr.us-east-1.amazonaws.com",
    "docker.io/your-org",
}
```

### Add Custom Policies
Create a new `.rego` file in `security/opa/policies/`:
```rego
package kubernetes.admission

import rego.v1

deny_custom_policy contains msg if {
    # Your custom policy logic here
    msg := "Custom policy violation"
}
```

## Adding Custom Prometheus Alerts

Edit `observability/prometheus/alerting-rules.yaml`:

```yaml
- alert: CustomAlert
  expr: |
    your_metric > threshold
  for: 5m
  labels:
    severity: warning
  annotations:
    summary: "Custom alert triggered"
    description: "Description of what happened"
```

## Adding New Environments

1. **Copy an overlay** directory:
```bash
cp -r k8s/overlays/staging k8s/overlays/qa
```

2. **Update `k8s/overlays/qa/kustomization.yaml`**:
```yaml
namespace: blueprint-qa
commonLabels:
  environment: qa
```

3. **Create ArgoCD Application**:
```yaml
# k8s/argocd/apps/app-qa.yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: blueprint-app-qa
spec:
  project: blueprint
  source:
    path: k8s/overlays/qa
  destination:
    namespace: blueprint-qa
```

4. **Add CD workflow** or update existing one