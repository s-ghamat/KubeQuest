# Requirements Checklist

This checklist maps KubeQuest v1.0.2 requirements to repository files.

| Requirement | Status | Evidence |
| --- | --- | --- |
| Internal load balancer | Complete | `infrastructure/ingress-nginx` |
| Kubernetes Dashboard | Complete | `infrastructure/dashboard`, `scripts/deploy-dashboard.sh` |
| Metrics monitoring | Complete | `infrastructure/monitoring` |
| Metrics API for HPA | Complete | `infrastructure/metrics-server` |
| Logging stack | Complete | `infrastructure/logging` |
| GitOps manifests | Complete | `clusters/aws`, `infrastructure`, `apps/kubequest/gitops` |
| App converted from Docker Compose | Complete | `apps/kubequest/source`, `apps/kubequest/charts/kubequest-app` |
| App Helm chart | Complete | `apps/kubequest/charts/kubequest-app` |
| Official database chart | Complete | Bitnami MySQL dependency in `Chart.yaml` |
| Kustomize app deployment | Complete | `apps/kubequest/gitops/overlays/dev` |
| Automated deploy and status checks | Complete | `scripts/deploy-platform.sh`, `scripts/deploy-app.sh`, `scripts/verify.sh` |
| CPU and memory requests/limits | Complete | Platform values and app chart values |
| Secrets for sensitive data | Complete | `scripts/create-platform-secrets.sh`, `scripts/create-app-secrets.sh` |
| Kubernetes recommended labels | Complete | Kustomize labels and chart helper labels |
| App replicas and affinity | Complete | `replicaCount`, anti-affinity, topology spread |
| Database persistence | Complete | Bitnami MySQL PVC |
| Database backups | Complete | MySQL backup CronJob and `infrastructure/storage/local-pvs.sample.yaml` for clusters without a StorageClass |
| Validating webhook | Complete | Gatekeeper and OPA constraints |
| Tool authentication | Complete | Dex plus oauth2-proxy-protected ingresses |
| Kubernetes API authentication | Complete | Dex `kubectl` OIDC client and API server runbook |
| AWS VM role mapping | Complete | ingress and monitoring node labels, taints, selectors |
| Load demonstration | Complete | `scripts/load-test.sh` |
| Broken deployment and rollback | Complete | `scripts/broken-deploy.sh`, `scripts/rollback.sh` |
| Network access reinforcement | Complete | App NetworkPolicy |
| Zero-downtime deployment | Complete | RollingUpdate, PDB, HPA, readiness probe |
| Helm and manifest security evaluation | Bonus complete | `scripts/security-audit.sh`, `docs/07-bonus-hardening.md` |
| Lightweight Docker image | Bonus complete | optimized `apps/kubequest/source/Dockerfile` |
| TLS/certificate management | Bonus complete | optional `infrastructure/cert-manager`, ingress TLS support |
| Argo CD GitOps | Bonus complete | optional `infrastructure/argocd` |
| Private registry pulls | Bonus complete | `privateRegistry` values and registry secret generation |

## Remaining Manual Inputs

These are intentionally environment-specific and must be supplied during
deployment:

- Real container registry path for the Laravel app image.
- DNS or `/etc/hosts` entries for `*.kubequest.local`.
- AWS VM public/private IPs and SSH access.
- Optional custom secret values through environment variables.

## Commit Message

```text
docs: add kubequest requirements checklist
```
