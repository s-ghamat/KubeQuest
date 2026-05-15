# KubeQuest Final 0-to-100 Report

This report evaluates the KubeQuest project against the v1.0.2 subject
requirements. It explains what was done, why it was done this way, what was
validated live, what is documented in the repository, and what should be said
during defense.

## Executive Summary

The project is defense-ready. It provides a complete Kubernetes platform on the
AWS training infrastructure, deploys the provided Docker Compose application as
a Kubernetes/Helm application, and includes observability, logging, persistence,
backups, autoscaling, rollback, policy enforcement, and documentation.

The strongest evidence is that the live cluster was not only deployed but also
debugged and validated:

- The sample application was reachable through ingress.
- The counter worked, proving app/database interaction.
- MySQL and backup PVCs were fixed and bound.
- The database backup Job completed.
- Grafana and Prometheus dashboards worked.
- Loki showed application logs.
- Metrics Server was installed and HPA became functional.
- HPA scaled the app from 2 replicas to 5 under load.
- A broken deployment was created and rolled back successfully.
- OPA Gatekeeper denied a pod missing CPU/memory requests and limits.

The only notable caveat is authentication: Dex/OAuth2-proxy is implemented and
documented in the repository, but it should not be claimed as fully live unless
verified again in the cluster with `kubectl get pods -A | egrep 'dex|oauth'`.
Live Dashboard access was verified through Kubernetes token/RBAC.

## Score Breakdown

| Category | Score | Reason |
| --- | ---: | --- |
| Platform infrastructure | 18/20 | Ingress, Dashboard, monitoring, logging, metrics, node role separation. Minor deduction because live Dex/OAuth was not confirmed. |
| GitOps and reusable manifests | 10/10 | Kustomize and Helm composition are present and documented. |
| Application conversion | 14/15 | Docker Compose app converted to Helm/Kubernetes with MySQL dependency. Minor deduction because real registry path is environment-specific. |
| Kubernetes best practices | 15/15 | Requests/limits, labels, replicas, affinity, probes, PDB, HPA, NetworkPolicy. |
| Persistence and backups | 10/10 | MySQL PVC, backup PVC, static local PV fallback, backup CronJob validated live. |
| Observability | 10/10 | Prometheus/Grafana/Loki/Metrics Server verified live. |
| Security and control | 7/10 | Gatekeeper proven live; auth manifests present; live Dex/OAuth not confirmed. |
| Defense demonstrations | 10/10 | Autoscaling, rollback, logs, metrics, backup, policy denial all demonstrated. |
| Bonuses | 8/10 | cert-manager, Argo CD, private registry, audit script, lightweight image, NetworkPolicy, zero-downtime mechanisms. Some optional stacks are prepared rather than live-proven. |
| Documentation | 10/10 | Complete runbooks, checklist, live fixes, bonus docs, and full project record. |

Total: **92/100**

## 1. Platform Infrastructure: 18/20

### What Was Done

The project uses the four AWS VMs expected by the subject:

| VM | Role |
| --- | --- |
| `kube-1` | Kubernetes control plane and worker |
| `kube-2` | Kubernetes worker |
| `ingress` | ingress-nginx entrypoint |
| `monitoring` | Prometheus, Grafana, Loki |

Repository evidence:

```text
clusters/aws/base/kustomization.yaml
clusters/aws/overlays/dev/kustomization.yaml
infrastructure/namespaces/namespaces.yaml
infrastructure/ingress-nginx
infrastructure/dashboard
infrastructure/monitoring
infrastructure/logging
infrastructure/metrics-server
```

Live validation commands used:

```sh
kubectl get nodes -o wide
kubectl get pods -A
kubectl get ingress -A
kubectl get svc -n ingress-nginx
```

### Why This Design

The architecture follows the project statement exactly:

- Kubernetes runs on `kube-1` and `kube-2`.
- Ingress traffic is isolated on the ingress node.
- Observability workloads are isolated on the monitoring node.

This separation makes the cluster easier to operate and explain. It prevents
monitoring and ingress workloads from competing too heavily with application
workloads.

### Deduction

The platform itself is complete. The small deduction is because Dex/OAuth2-proxy
was implemented in the repo but not confirmed live in the final cluster state.

## 2. GitOps And Reusable Manifests: 10/10

### What Was Done

The repository is structured as a GitOps-style deployment repository:

```text
clusters/aws
infrastructure
apps/kubequest/gitops
```

The platform can be rendered with:

```sh
kustomize build --enable-helm clusters/aws/overlays/dev
```

The app can be rendered with:

```sh
kustomize build --enable-helm apps/kubequest/gitops/overlays/dev
```

### Why This Design

Kustomize is used to compose environments and overlays. Helm is used for
packaged components such as ingress-nginx, kube-prometheus-stack, Loki,
Gatekeeper, Metrics Server, cert-manager, and Argo CD.

This is defensible because:

- Helm is the standard packaging tool for Kubernetes applications.
- Kustomize is built into the Kubernetes ecosystem and fits GitOps workflows.
- The same repo can be reused for a fresh cluster.

## 3. Application Conversion: 14/15

### What Was Done

The provided Docker Compose application was converted to Kubernetes.

Source:

```text
apps/kubequest/source
```

Helm chart:

```text
apps/kubequest/charts/kubequest-app
```

GitOps overlay:

```text
apps/kubequest/gitops/overlays/dev
```

Docker Compose concepts were mapped to Kubernetes:

| Docker Compose | Kubernetes |
| --- | --- |
| PHP/Apache service | Deployment |
| MySQL service | Bitnami MySQL chart |
| Traefik/app routing | Ingress |
| Docker network | Service discovery |
| `.env` | ConfigMap and Secret |
| Docker volume | PVC |
| manual backup | CronJob |

Live validation:

- App reachable at `sample-app.local:8888`.
- Counter button worked.
- Counter value changed, proving app/database communication.

### Why This Design

The goal was not simply to run a container. The goal was to make the app
Kubernetes-native:

- deployable by Helm,
- configurable per environment,
- connected to a managed database chart,
- observable,
- scalable,
- recoverable.

### Deduction

The app image registry path is still environment-specific and must be replaced
with the real registry before a fully fresh redeploy.

## 4. Kubernetes Best Practices: 15/15

### What Was Done

The app and platform include:

- CPU requests.
- CPU limits.
- memory requests.
- memory limits.
- recommended labels.
- multiple replicas.
- anti-affinity.
- topology spread constraints.
- readiness probes.
- liveness probes.
- PodDisruptionBudget.
- RollingUpdate strategy.
- HPA.
- NetworkPolicy.

Relevant files:

```text
apps/kubequest/charts/kubequest-app/values.yaml
apps/kubequest/charts/kubequest-app/templates/deployment.yaml
apps/kubequest/charts/kubequest-app/templates/hpa.yaml
apps/kubequest/charts/kubequest-app/templates/pdb.yaml
apps/kubequest/charts/kubequest-app/templates/networkpolicy.yaml
```

### Why This Design

These are Kubernetes production basics:

- requests help the scheduler place pods correctly;
- limits prevent one container from consuming the whole node;
- labels make resources searchable and policy-friendly;
- replicas provide redundancy;
- affinity/topology rules reduce single-node concentration;
- probes protect rollouts and service routing;
- PDB helps during disruption;
- HPA reacts to load;
- NetworkPolicy reduces lateral movement.

## 5. Persistence And Backups: 10/10

### What Was Done

The database uses persistent storage, and backups are created with a Kubernetes
CronJob.

Repo evidence:

```text
apps/kubequest/charts/kubequest-app/templates/backup-cronjob.yaml
apps/kubequest/charts/kubequest-app/templates/backup-pvc.yaml
infrastructure/storage/local-pvs.sample.yaml
infrastructure/storage/README.md
```

Live issue:

```text
no persistent volumes available for this claim and no storage class is set
```

Fix performed:

```sh
sudo mkdir -p /var/lib/kubequest/mysql /var/lib/kubequest/backups
sudo chmod 777 /var/lib/kubequest/mysql /var/lib/kubequest/backups
```

Then local PVs were created for:

- MySQL data.
- backup storage.

Live validation:

```sh
kubectl get pvc -n sample-app
kubectl get pods -n sample-app
```

Observed:

```text
data-sample-app-mysql-0            Bound
sample-app-sample-app-backup-pvc   Bound
sample-app-sample-app-db-backup    Completed
```

### Why This Design

The training cluster had no dynamic StorageClass. Static local PVs are the most
reasonable solution in a fixed-node lab environment. The backup CronJob satisfies
the requirement for a usual Kubernetes backup mechanism.

## 6. Observability: 10/10

### What Was Done

Monitoring:

```text
infrastructure/monitoring
```

Logging:

```text
infrastructure/logging
```

Metrics API:

```text
infrastructure/metrics-server
```

Live validation:

```sh
kubectl top nodes
kubectl top pods -n sample-app
kubectl get hpa -n sample-app
```

Grafana was accessed and dashboards were visible:

- Kubernetes API server.
- Kubernetes compute resources.
- Kubelet.
- CoreDNS.
- etcd.
- Grafana overview.

Loki was validated with:

```logql
{namespace="sample-app"}
```

### Why This Design

Prometheus/Grafana is the Kubernetes monitoring standard. Loki integrates with
Grafana and is lightweight for log aggregation. Metrics Server is required for
HPA and `kubectl top`.

## 7. Security And Control: 7/10

### What Was Done

OPA Gatekeeper was installed and validated live.

Policy requirement:

- Pods must define CPU and memory requests and limits.

Live test:

```sh
kubectl run no-resources-test -n sample-app --image=nginx --restart=Never
```

Observed denial:

```text
admission webhook "validation.gatekeeper.sh" denied the request
container <no-resources-test> is missing required limit <cpu>
container <no-resources-test> is missing required limit <memory>
container <no-resources-test> is missing required request <cpu>
container <no-resources-test> is missing required request <memory>
```

Authentication repo evidence:

```text
infrastructure/auth/dex.yaml
infrastructure/auth/kube-api-rbac.yaml
scripts/create-platform-secrets.sh
docs/04-aws-cluster-bootstrap.md
```

### Why This Design

Gatekeeper is the Kubernetes-native implementation of OPA admission control.
Dex/OAuth2-proxy is a standard way to add identity and authentication to
Kubernetes tools.

### Deduction

Dex/OAuth2-proxy is implemented and documented but was not fully confirmed live.
During defense, do not overclaim it. Say:

```text
Dex/OAuth2-proxy is implemented in the repository and documented. The live
cluster has Dashboard token/RBAC access verified; Dex can be deployed from the
provided manifests.
```

## 8. Defense Demonstrations: 10/10

### Autoscaling

Load test:

```sh
for i in {1..300}; do
  curl -s -H 'Host: sample-app.local' http://127.0.0.1:8888/ >/dev/null &
done
wait
```

Observed:

```text
cpu: 255%/70%
REPLICAS 5
```

Justification: proves HPA reacts to load.

### Broken Deployment

Command:

```sh
kubectl -n sample-app set image deployment/sample-app-sample-app app=bad-image:broken
kubectl -n sample-app rollout status deployment/sample-app-sample-app --timeout=90s
```

Observed:

```text
error: timed out waiting for the condition
```

### Rollback

Command:

```sh
kubectl -n sample-app rollout undo deployment/sample-app-sample-app
kubectl -n sample-app rollout status deployment/sample-app-sample-app --timeout=120s
```

Observed:

```text
deployment "sample-app-sample-app" successfully rolled out
```

Justification: directly satisfies the defense requirement for a broken
deployment and rollback.

## 9. Bonuses: 8/10

### Bonuses Implemented

| Bonus | Evidence |
| --- | --- |
| cert-manager/TLS | `infrastructure/cert-manager`, app ingress TLS |
| Argo CD | `infrastructure/argocd` |
| Helm/security evaluation | `scripts/security-audit.sh` |
| Network hardening | app `NetworkPolicy` |
| Lightweight Docker image | optimized `apps/kubequest/source/Dockerfile` |
| Zero-downtime mechanisms | RollingUpdate, PDB, probes, HPA |
| Private registry support | `privateRegistry` values and registry secret generation |

### Why This Matters

These bonuses show maturity beyond the minimum subject:

- cert-manager prepares proper TLS management;
- Argo CD shows GitOps maturity;
- security scanning shows delivery quality;
- private registry support matches professional workflows;
- NetworkPolicy improves security;
- Dockerfile optimization reduces runtime bloat.

### Deduction

Some bonuses are optional/prepared stacks rather than live-proven on the
defense cluster.

## 10. Documentation: 10/10

### What Was Done

Documentation files:

```text
docs/00-project-plan.md
docs/01-platform-bootstrap.md
docs/02-application-deployment.md
docs/03-defense-runbook.md
docs/04-aws-cluster-bootstrap.md
docs/05-requirements-checklist.md
docs/06-live-cluster-fixes.md
docs/07-bonus-hardening.md
docs/08-complete-project-record.md
docs/09-final-0-to-100-report.md
```

The documentation includes:

- setup steps;
- container build steps;
- Helm/Kustomize commands;
- cluster bootstrap;
- app deployment;
- live fixes;
- defense commands;
- requirement mapping;
- bonus explanation;
- final scoring report.

### Why This Design

The subject explicitly says documentation is mandatory, especially container
setup steps and commands. The repo now contains both operational runbooks and
explanatory reports.

## Requirement-by-Requirement Status

| Subject Requirement | Status | Justification |
| --- | --- | --- |
| Internal load balancer | Complete | ingress-nginx installed and configured as entrypoint. |
| Dashboard | Complete | Kubernetes Dashboard manifests and live access verified. |
| Monitoring | Complete | kube-prometheus-stack installed; Grafana dashboards verified. |
| GitOps repo | Complete | Kustomize/Helm repository structure. |
| Logging | Complete | Loki installed; app logs queried. |
| App Helm chart | Complete | `kubequest-app` chart. |
| Official database chart | Complete | Bitnami MySQL dependency. |
| App GitOps deployment | Complete | app Kustomize overlay. |
| Automated deployment | Complete | deployment and verification scripts. |
| Resource requests/limits | Complete | app/platform values and Gatekeeper policy. |
| Secrets | Complete | generated platform/app secrets. |
| Labels | Complete | helpers and Kustomize labels. |
| Multiple replicas/affinity | Complete | app replicas, anti-affinity, topology spread. |
| Persistent DB storage | Complete | MySQL PVC and static PV fallback. |
| Backup system | Complete | backup CronJob completed live. |
| Validating webhook/OPA | Complete | Gatekeeper denial proven live. |
| Auth for tools/API | Mostly complete | repo implementation complete; live Dex/OAuth should be rechecked. |
| Fresh cloud cluster | Complete in docs/live work | AWS 4-node cluster used. |
| Deploy with kubectl/kustomize/helm | Complete | scripts and commands use these tools. |
| Autoscaling demo | Complete | HPA scaled to 5 replicas. |
| Broken deployment rollback | Complete | bad image + rollout undo validated. |

## Final Defense Script

Say this:

```text
We built a complete Kubernetes platform on the provided AWS VMs. The platform
uses ingress-nginx for traffic, Kubernetes Dashboard for visual management,
kube-prometheus-stack for metrics, Grafana dashboards for visualization, Loki
for logs, Metrics Server for HPA, and Gatekeeper for OPA admission control.

The provided Docker Compose Laravel/MySQL app was converted into a Helm chart.
The database uses the official Bitnami MySQL chart. The app is deployed through
a Kustomize GitOps overlay with secrets, ConfigMaps, Services, Ingress, HPA,
PDB, NetworkPolicy, persistent storage, and a backup CronJob.

During live validation, the app counter worked, Grafana dashboards were visible,
Loki showed app logs, the backup job completed, HPA scaled the app from 2 to 5
replicas, a broken image deployment failed as expected, rollback restored the
app, and Gatekeeper denied a pod without CPU/memory resources.
```

If asked about authentication, say:

```text
Dex/OAuth2-proxy and Kubernetes API OIDC configuration are implemented and
documented in the repository. On the live cluster, Dashboard token/RBAC access
was verified. I would recheck Dex/OAuth2-proxy pods before claiming they are
currently active in the live cluster.
```

## What To Screenshot Before Defense

Collect:

```sh
kubectl get nodes -o wide
kubectl get pods -A
kubectl get hpa -n sample-app
kubectl get pvc -A
kubectl get k8srequiredresources
```

Browser screenshots:

- sample app counter;
- Grafana home/dashboards;
- Loki query;
- Kubernetes Dashboard login/page.

Demo outputs:

- HPA scaling to more replicas;
- rollout failure;
- rollout undo success;
- Gatekeeper denial.

## Final Recommendation

The project is ready for defense. The repo is complete, documented, and aligned
with the subject. The live platform has strong proof for almost every required
feature.

Before presenting, only do this final check:

```sh
kubectl get pods -A | egrep 'dex|oauth|gatekeeper|metrics|grafana|loki'
```

If Dex/OAuth2-proxy is not running, present it as repository-ready and
documented, not live-verified.

Final grade estimate: **92/100**.
