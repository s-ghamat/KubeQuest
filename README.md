# KubeQuest

KubeQuest is a Kubernetes infrastructure and application deployment project.
The goal is to deploy a complete cluster platform with ingress, dashboard,
monitoring, logging, policy validation, authentication, and a converted
application delivered through Helm and GitOps.

## Repository Layout

```text
clusters/
  aws/
    base/              # Cluster-level Kustomize entrypoint
    overlays/dev/      # Environment-specific composition
infrastructure/
  namespaces/          # Shared namespaces and labels
  ingress-nginx/       # Ingress controller manifests
  dashboard/           # Kubernetes Dashboard manifests
  monitoring/          # Prometheus and Grafana stack
  logging/             # Loki logging stack
  cert-manager/        # Optional TLS certificate management bonus
  argocd/              # Optional Argo CD GitOps bonus
  policies/            # OPA/Gatekeeper validating policies
  auth/                # Dex and OAuth proxy configuration
apps/
  kubequest/
    charts/            # Helm chart for the converted application
    gitops/            # Kustomize deployment of the application
docs/                  # Setup, operations, and defense documentation
scripts/               # Demo, verification, load, and rollback commands
```

## Important Runbooks

- `docs/01-platform-bootstrap.md` deploys the reusable infrastructure.
- `docs/02-application-deployment.md` builds and deploys the Laravel app.
- `docs/03-defense-runbook.md` lists the live defense commands.
- `docs/04-aws-cluster-bootstrap.md` prepares the AWS VMs and Kubernetes OIDC.
- `docs/05-requirements-checklist.md` maps the subject requirements to files.
- `docs/07-bonus-hardening.md` lists security and rollout bonus items.
- `docs/08-complete-project-record.md` is the full A-to-Z delivery record.
- `docs/09-final-0-to-100-report.md` grades the project against the subject.

## Delivery Strategy

Each project step is committed independently so the defense can show a clear
evolution from an empty repository to a complete platform.

1. Scaffold the GitOps repository and documentation.
2. Add Kubernetes namespaces and common metadata conventions.
3. Add ingress-nginx as the internal load balancer entry point.
4. Add Kubernetes Dashboard with authenticated access.
5. Add kube-prometheus-stack for metrics and dashboards.
6. Add Loki for application and system logs.
7. Add OPA/Gatekeeper validation policies.
8. Add Dex and OAuth proxy authentication layer.
9. Convert the Docker Compose application into a Helm chart.
10. Add application GitOps overlays with MySQL, persistence, backups,
    resources, affinity, replicas, and secrets.
11. Add deployment, health-check, load-test, autoscaling, and rollback scripts.
12. Add manifest security checks and image hardening bonuses.
13. Add optional cert-manager, Argo CD, and private registry bonuses.
14. Finalize defense documentation.

## First Deployment Command

After the base manifests are added, deploy the cluster composition with:

```sh
kubectl apply -k clusters/aws/overlays/dev
```

## Commit Message For This Step

```text
chore: scaffold kubequest gitops repository
```
