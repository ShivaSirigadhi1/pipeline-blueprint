# Pipeline Blueprint

A reusable end-to-end CI/CD pipeline blueprint with **built-in SecOps and Observability** for containerized applications on Kubernetes.

## Overview

```
┌─────────────┐     ┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│  Developer   │ ──> │   GitHub     │ ──> │  Container   │ ──> │  Kubernetes  │
│  Push Code   │     │  Actions CI  │     │  Registry    │     │  (ArgoCD)    │
└─────────────┘     └──────────────┘     └──────────────┘     └──────────────┘
                          │                      │                     │
                          │ ┌──────────────────┐ │ ┌───────────────┐  │
                          └─┤ Security Checks   │ └─┤ Observability │  │
                            │ • Gitleaks        │   │ • Prometheus  │  │
                            │ • CodeQL          │   │ • Grafana     │  │
                            │ • Trivy           │   │ • OTel        │  │
                            │ • SBOM            │   │ • Loki        │  │
                            │ • OPA Policies    │   │ • Tempo/Jaeger│  │
                            └──────────────────┘   └───────────────┘  │
```

## What's Included

### 🚀 CI/CD Pipeline
- **CI**: Lint → Test → Build → Scan (Trivy) → SBOM (Syft) → Secrets (Gitleaks) → SAST (CodeQL)
- **CD Dev**: Auto-deploy on merge to main via ArgoCD
- **CD Staging**: Manual approval gate with integration tests
- **CD Production**: 2-reviewer approval, canary deploy, auto-rollback

### 🔒 SecOps (Built-in Security)
- **Secrets scanning**: Gitleaks at every push/PR
- **SAST**: CodeQL analysis for Python
- **Container scanning**: Trivy at build time + scheduled runtime scans
- **SBOM**: Syft-generated SPDX bill of materials
- **Image signing**: Cosign with Sigstore
- **K8s admission**: OPA policies (privileged, resources, labels, image source)
- **Dependency updates**: Dependabot for pip, Docker, GitHub Actions
- **License compliance**: pip-licenses scanning

### 📊 Observability (3 Pillars)
- **Metrics**: Prometheus + OTel collector → Grafana dashboards
- **Logs**: Structured JSON logging (structlog) → OTel filelog → Loki
- **Traces**: OpenTelemetry → Jaeger (UI) + Tempo (long-term storage)
- **Alerting**: Prometheus rules → Alertmanager → Slack

### 🏗️ Infrastructure
- **Sample App**: Python FastAPI with OTel instrumentation
- **Kubernetes**: Kustomize manifests (base + 3 environment overlays)
- **GitOps**: ArgoCD Application manifests for declarative deployments
- **HPA**: Auto-scaling based on CPU/memory with smart behavior
- **PDB**: Pod disruption budgets for production resilience

## Quick Start

```bash
# 1. Clone the template
git clone https://github.com/your-org/blueprint-app.git
cd blueprint-app

# 2. Run the sample app locally
cd app
pip install -r requirements.txt
cp .env.example .env
uvicorn src.main:app --reload --port 8080

# 3. Run tests
cd app && python -m pytest

# 4. Build Docker image
make docker-build

# 5. Deploy to Kubernetes (see docs/SETUP.md)
```

## Prerequisites

| Requirement | Version | Purpose |
|------------|---------|---------|
| Python | 3.12+ | Sample app runtime |
| Docker | 24+ | Container builds |
| Kubernetes | 1.28+ | Deployment target |
| ArgoCD | 2.10+ | GitOps operator |
| Helm | 3.14+ | Chart installation |

## Project Structure

```
pipeline-blueprint/
├── .github/          # GitHub Actions workflows + Dependabot
├── app/              # Sample FastAPI application
├── k8s/              # Kubernetes manifests (Kustomize + ArgoCD)
├── observability/    # Prometheus, Grafana, OTel, Loki, Tempo
├── security/         # OPA, Trivy, SBOM, Cosign, Vault
├── scripts/          # Deploy, rollback, setup helpers
└── docs/             # Documentation
```

## Documentation

- [Architecture](docs/ARCHITECTURE.md) — System architecture and data flow diagrams
- [Setup Guide](docs/SETUP.md) — Step-by-step setup for your project
- [Customization](docs/CUSTOMIZATION.md) — How to adapt the template
- [Runbook](docs/RUNBOOK.md) — Operational procedures

## License

MIT