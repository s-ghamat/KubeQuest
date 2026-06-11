# KubeQuest

Kubernetes platform deployment with GitOps, Helm, monitoring, logging, ingress, authentication, and policy validation.

## Overview

KubeQuest provides a complete Kubernetes infrastructure and application deployment setup.

The project includes a cluster platform, reusable infrastructure manifests, a converted application deployment, operational scripts, and defense documentation.

## Scope

* Kubernetes cluster composition
* Ingress controller
* Kubernetes Dashboard
* Monitoring with Prometheus and Grafana
* Logging with Loki
* Policy validation with OPA/Gatekeeper
* Authentication with Dex and OAuth proxy
* Application delivery with Helm
* GitOps deployment structure
* Operational scripts and runbooks
* Optional hardening and bonus components

## Repository Structure

```text
clusters/
  aws/
    base/
    overlays/dev/

infrastructure/
  namespaces/
  ingress-nginx/
  dashboard/
  monitoring/
  logging/
  cert-manager/
  argocd/
  policies/
  auth/

apps/
  kubequest/
    charts/
    gitops/

docs/
scripts/
```

## Documentation

| File                                 | Purpose                          |
| ------------------------------------ | -------------------------------- |
| `docs/01-platform-bootstrap.md`      | Platform bootstrap               |
| `docs/02-application-deployment.md`  | Application build and deployment |
| `docs/03-defense-runbook.md`         | Live defense commands            |
| `docs/04-aws-cluster-bootstrap.md`   | AWS VM and Kubernetes OIDC setup |
| `docs/05-requirements-checklist.md`  | Subject requirement mapping      |
| `docs/07-bonus-hardening.md`         | Security and rollout bonus items |
| `docs/08-complete-project-record.md` | Complete delivery record         |
| `docs/09-final-0-to-100-report.md`   | Final project evaluation         |

## Deployment

Apply the development cluster composition:

```sh
kubectl apply -k clusters/aws/overlays/dev
```

## Delivery Strategy

The project is organized as a step-by-step GitOps delivery.

Each major platform component is committed independently to show a clear progression from the initial scaffold to a complete Kubernetes platform.

Delivery order:

1. Repository scaffold and documentation
2. Namespaces and metadata conventions
3. Ingress controller
4. Kubernetes Dashboard
5. Monitoring stack
6. Logging stack
7. Policy validation
8. Authentication layer
9. Helm application conversion
10. GitOps application overlays
11. Deployment, verification, load-test, autoscaling, and rollback scripts
12. Security checks and image hardening
13. Optional cert-manager, Argo CD, and private registry
14. Final defense documentation

## Components

| Area                  | Technology            |
| --------------------- | --------------------- |
| Cluster deployment    | Kubernetes, Kustomize |
| Application packaging | Helm                  |
| GitOps structure      | Kustomize overlays    |
| Ingress               | ingress-nginx         |
| Monitoring            | Prometheus, Grafana   |
| Logging               | Loki                  |
| Policies              | OPA/Gatekeeper        |
| Authentication        | Dex, OAuth proxy      |
| TLS                   | cert-manager          |
| GitOps bonus          | Argo CD               |

## Commit

Initial scaffold commit:

```text
chore: scaffold kubequest gitops repository
```

## Author

Setayesh Ghamat
