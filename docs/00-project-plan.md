# KubeQuest Project Plan

This document maps the subject requirements to repository deliverables.

## Required Platform Components

| Requirement | Planned Implementation | Location |
| --- | --- | --- |
| Internal load balancer | ingress-nginx | `infrastructure/ingress-nginx` |
| Container dashboard | kubernetes-dashboard | `infrastructure/dashboard` |
| Metrics monitoring | kube-prometheus-stack | `infrastructure/monitoring` |
| GitOps reusable manifests | Kustomize bases and overlays | `clusters`, `infrastructure`, `apps` |
| Logging stack | Loki | `infrastructure/logging` |
| Application Helm chart | Custom chart | `apps/kubequest/charts/kubequest-app` |
| Official database chart | Bitnami MySQL dependency | `apps/kubequest/charts/kubequest-app` |
| Secrets | Kubernetes Secret templates | `apps/kubequest/gitops` |
| Resource requests and limits | Deployment and chart values | `apps/kubequest/charts/kubequest-app` |
| Redundancy | Replicas, anti-affinity, topology spread | `apps/kubequest/charts/kubequest-app` |
| Persistent database storage | MySQL PVCs | `apps/kubequest/charts/kubequest-app` |
| Database backups | CronJob using `mysqldump` | `apps/kubequest/gitops` |
| Validating webhook | Gatekeeper constraints | `infrastructure/policies` |
| Authentication | Dex and oauth2-proxy | `infrastructure/auth` |

## Defense Flow

1. Start a fresh Kubernetes cluster on the AWS VMs.
2. Apply platform namespaces and infrastructure with Kustomize.
3. Install Helm chart dependencies.
4. Deploy the converted application using Helm or Kustomize.
5. Demonstrate observability in Grafana and logs in Loki.
6. Run prepared load scripts to show autoscaling and metrics.
7. Trigger a broken deployment and demonstrate rollback.

## Step Commit Message

```text
chore: scaffold kubequest gitops repository
```
