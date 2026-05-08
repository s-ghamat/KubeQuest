# KubeQuest Complete Project Record

This document is the full A-to-Z record of the KubeQuest project: what was
built, why it was built this way, how the containers were set up, which
commands were used, and how the live platform was validated.

## 1. Project Goal

The subject asks for a complete Kubernetes platform hosted on AWS virtual
machines. The platform must deploy a Docker Compose application into Kubernetes
and include operational tooling:

- Ingress/load balancing.
- Kubernetes Dashboard.
- Metrics monitoring.
- Logs.
- GitOps-style reusable manifests.
- Helm chart for the application.
- Official Helm chart for the database.
- Automation scripts.
- Kubernetes best practices.
- Security controls.
- Live defense demonstrations: autoscaling, broken deployment, rollback.

The project was designed as an infrastructure repository so every component can
be redeployed from versioned manifests instead of being manually configured only
inside the cluster.

## 2. Repository Structure

```text
clusters/aws/
  base/                 # Platform composition for AWS.
  overlays/dev/         # Environment overlay.

infrastructure/
  namespaces/           # Namespaces and shared labels.
  ingress-nginx/        # Internal ingress/load-balancer entrypoint.
  dashboard/            # Kubernetes Dashboard configuration.
  monitoring/           # kube-prometheus-stack values.
  logging/              # Loki values.
  metrics-server/       # Metrics API required by HPA.
  policies/             # OPA Gatekeeper policies.
  auth/                 # Dex and Kubernetes API RBAC.
  cert-manager/         # Bonus TLS/certificate stack.
  argocd/               # Bonus Argo CD GitOps stack.
  storage/              # Static local PV fallback documentation.

apps/kubequest/
  source/               # Provided app converted from Docker Compose.
  charts/kubequest-app/ # Helm chart for the app.
  gitops/               # Kustomize deployment overlay for the app.

scripts/
  create-platform-secrets.sh
  create-app-secrets.sh
  deploy-platform.sh
  deploy-dashboard.sh
  deploy-app.sh
  verify.sh
  load-test.sh
  broken-deploy.sh
  rollback.sh
  security-audit.sh

docs/
  Runbooks, checklist, live fixes, bonuses, and this full record.
```

Justification: this separation keeps reusable infrastructure, application
delivery, scripts, and documentation clear. It also maps directly to the
subject: platform first, app second, operations and security around both.

## 3. AWS Infrastructure

The subject provides four AWS Linux VMs:

| VM | Purpose |
| --- | --- |
| `kube-1` | Kubernetes control plane and worker |
| `kube-2` | Application/database worker |
| `ingress` | Ingress controller and external entrypoint |
| `monitoring` | Prometheus, Grafana, Loki |

The live cluster used these internal node roles:

```text
kube-1                                         control-plane
ip-10-2-46-123.eu-central-1.compute.internal  worker
ip-10-2-46-185.eu-central-1.compute.internal  ingress
ip-10-2-46-199.eu-central-1.compute.internal  monitoring
```

Justification: separating ingress and monitoring workloads protects the app
worker from observability traffic and makes the architecture easier to explain
during defense.

## 4. Cluster Access

The SSH private key was retrieved from AWS SSM Parameter Store and saved locally:

```sh
chmod 400 ~/kubequest-group-46.pem
ssh -i ~/kubequest-group-46.pem ec2-user@CONTROL_PLANE_PUBLIC_IP
```

The cluster was managed from `kube-1` using `kubectl`.

Validation command:

```sh
kubectl get nodes -o wide
```

Expected result: all four nodes are `Ready`.

Justification: SSH was used because the AWS training environment exposes the
VMs directly and the kubeconfig lives on the control-plane node.

## 5. Platform Deployment

The platform is composed with Kustomize and Helm charts. The main entrypoint is:

```sh
kustomize build --enable-helm clusters/aws/overlays/dev
```

Deployment script:

```sh
sh scripts/deploy-platform.sh
```

The script does three important things:

1. Applies namespaces.
2. Creates runtime secrets.
3. Applies the rendered platform.

```sh
kubectl apply -k infrastructure/namespaces
sh scripts/create-platform-secrets.sh
kustomize build --enable-helm clusters/aws/overlays/dev | kubectl apply -f -
```

Justification: Kustomize gives GitOps-style composition. Helm is used where
upstream tools are already packaged as mature charts.

## 6. Namespaces

Namespaces are declared in `infrastructure/namespaces/namespaces.yaml`:

- `ingress-nginx`
- `kubernetes-dashboard`
- `monitoring`
- `logging`
- `gatekeeper-system`
- `policy-system`
- `auth`
- `cert-manager`
- `argocd`
- `kubequest-app`

Justification: namespaces isolate platform domains, make RBAC and policies
clearer, and improve debugging.

## 7. Ingress / Internal Load Balancer

Component:

```text
infrastructure/ingress-nginx
```

Live service:

```sh
kubectl get svc -n ingress-nginx
```

Observed service:

```text
ingress-nginx-controller NodePort 80:30080/TCP,443:30443/TCP
```

Access was done through an SSH tunnel:

```sh
ssh -i ~/kubequest-group-46.pem \
  -L 8888:localhost:30080 \
  ec2-user@INGRESS_PUBLIC_IP
```

Local host mapping:

```text
127.0.0.1 sample-app.local dashboard.kubequest.local
```

App URL:

```text
http://sample-app.local:8888
```

Justification: the NodePort was not opened directly to the internet by the AWS
security group, so SSH tunneling provided safe access without changing cloud
firewall rules.

## 8. Kubernetes Dashboard

Component:

```text
infrastructure/dashboard
```

Access through ingress:

```text
http://dashboard.kubequest.local:8888
```

For token login, the Dashboard must be accessed securely through localhost or
HTTPS. A direct port-forward was used:

On `kube-1`:

```sh
kubectl -n kubernetes-dashboard port-forward \
  svc/kubernetes-dashboard 8443:443 --address=0.0.0.0
```

On the local machine:

```sh
ssh -i ~/kubequest-group-46.pem \
  -L 8443:localhost:8443 \
  ec2-user@CONTROL_PLANE_PUBLIC_IP
```

Browser URL:

```text
https://localhost:8443
```

Token command:

```sh
kubectl -n kubernetes-dashboard create token admin-user
```

Justification: the Dashboard is useful for visual inspection during defense.
The HTTPS/self-signed warning is expected for local tunnels.

## 9. Monitoring With Prometheus And Grafana

Component:

```text
infrastructure/monitoring
```

The chart is based on `kube-prometheus-stack`. It provides:

- Prometheus.
- Grafana.
- Alertmanager.
- kube-state-metrics.
- node-exporter.

Live validation:

```sh
kubectl get pods -n monitoring
```

Grafana was accessed by port-forward/tunnel:

On `kube-1`:

```sh
kubectl port-forward -n monitoring \
  svc/kube-prometheus-stack-grafana 3000:80 --address=0.0.0.0
```

On local machine:

```sh
ssh -i ~/kubequest-group-46.pem \
  -L 9090:localhost:3000 \
  ec2-user@CONTROL_PLANE_PUBLIC_IP
```

Browser:

```text
http://localhost:9090
```

Grafana dashboards verified:

- Kubernetes / API server.
- Kubernetes / Compute Resources / Cluster.
- Kubernetes / Compute Resources / Namespace.
- Kubernetes / Kubelet.
- Grafana Overview.
- CoreDNS.
- etcd.

Justification: kube-prometheus-stack is a standard Kubernetes observability
stack and satisfies the metrics/dashboard requirement.

## 10. Grafana Live Fix

Grafana initially crashed with:

```text
Only one datasource per organization can be marked as default
```

Cause: both Prometheus and Loki datasource ConfigMaps were marked as default.

Diagnosis:

```sh
kubectl get configmap,secret -n monitoring -l grafana_datasource=1
kubectl get configmap -n monitoring loki-loki-stack -o yaml
```

Fix:

```sh
kubectl get configmap -n monitoring loki-loki-stack -o yaml \
  | sed 's/isDefault: true/isDefault: false/' \
  | kubectl apply -f -

kubectl rollout restart deployment/kube-prometheus-stack-grafana -n monitoring
kubectl rollout status deployment/kube-prometheus-stack-grafana -n monitoring
```

Result:

```text
kube-prometheus-stack-grafana 3/3 Running
```

Justification: Prometheus should remain the default metrics datasource;
Loki should be available but not default.

## 11. Logging With Loki

Component:

```text
infrastructure/logging
```

Live validation in Grafana Explore:

```logql
{namespace="sample-app"}
```

Observed logs:

- `sample-app` labels.
- HTTP requests.
- kube-probe requests.

Justification: Loki is lightweight, integrates well with Grafana, and meets the
requirement to collect and visualize logs.

## 12. Metrics Server For HPA

Component:

```text
infrastructure/metrics-server
```

Problem found live:

```sh
kubectl get hpa -A
kubectl top pods -n sample-app
```

Initial output:

```text
cpu: <unknown>/70%
error: Metrics API not available
```

Live fix:

```sh
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml

kubectl -n kube-system patch deployment metrics-server --type='json' -p='[
  {"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}
]'

kubectl -n kube-system rollout status deployment/metrics-server --timeout=120s
```

Validation:

```sh
kubectl top nodes
kubectl top pods -n sample-app
kubectl get hpa -n sample-app
```

Justification: HPA cannot make CPU-based decisions without the Metrics API.
The insecure TLS flag was needed because the training kubeadm nodes did not
present kubelet certificates trusted by Metrics Server.

## 13. Application Conversion

Original delivery: Docker Compose Laravel app with MySQL.

Converted delivery:

```text
apps/kubequest/source
apps/kubequest/charts/kubequest-app
apps/kubequest/gitops/overlays/dev
```

Compose concepts mapped to Kubernetes:

| Compose concept | Kubernetes replacement |
| --- | --- |
| PHP/Apache service | Deployment |
| MySQL service | Bitnami MySQL chart |
| Container port | Service |
| Traefik routing | Ingress |
| `.env` values | ConfigMap + Secret |
| Docker volume | PVC |
| Manual DB setup | migration Job |
| Backups | CronJob |

Justification: this keeps the application behavior but makes it Kubernetes
native, repeatable, observable, and scalable.

## 14. Application Image

Dockerfile:

```text
apps/kubequest/source/Dockerfile
```

The image is optimized for production:

- Uses PHP Apache base.
- Installs only required OS packages.
- Installs `pdo_mysql`.
- Uses Composer without dev dependencies.
- Optimizes Composer autoload.
- Removes apt cache.
- Configures Apache document root to `public`.

Build command:

```sh
docker build -t REGISTRY/kubequest-laravel:1.0.0 apps/kubequest/source
docker push REGISTRY/kubequest-laravel:1.0.0
```

Justification: the subject accepts Docker image improvements as a bonus. The
optimized Dockerfile reduces unnecessary packages and improves build caching.

## 15. Application Helm Chart

Chart:

```text
apps/kubequest/charts/kubequest-app
```

Important templates:

```text
deployment.yaml
service.yaml
ingress.yaml
hpa.yaml
pdb.yaml
networkpolicy.yaml
backup-cronjob.yaml
backup-pvc.yaml
migration-job.yaml
secrets.yaml
```

Render command:

```sh
helm template kubequest-app apps/kubequest/charts/kubequest-app \
  --namespace kubequest-app
```

Lint command:

```sh
helm lint apps/kubequest/charts/kubequest-app
```

Justification: Helm gives parameterized, reusable deployment logic for the
application while Kustomize chooses environment-specific values.

## 16. Official Database Chart

Dependency:

```yaml
dependencies:
  - name: mysql
    version: 14.0.3
    repository: oci://registry-1.docker.io/bitnamicharts
    condition: mysql.enabled
```

Command:

```sh
helm dependency update apps/kubequest/charts/kubequest-app
```

Justification: the subject explicitly asks to use an official chart for the
database. Bitnami MySQL is a mature maintained chart.

## 17. Secrets

Platform secrets:

```sh
sh scripts/create-platform-secrets.sh
```

Creates:

- Grafana admin secret.
- OAuth2 proxy client secret.
- OAuth2 proxy values secret.

Application secrets:

```sh
sh scripts/create-app-secrets.sh
```

Creates:

- Laravel `APP_KEY`.
- MySQL password.
- MySQL root password.
- Optional private registry pull secret.

Private registry example:

```sh
REGISTRY_SERVER=ghcr.io \
REGISTRY_USERNAME=my-user \
REGISTRY_PASSWORD=my-token \
sh scripts/create-app-secrets.sh
```

Justification: sensitive values must not be committed. Scripts generate secrets
at deploy time while still documenting exactly what the cluster expects.

## 18. Persistent Storage

The MySQL chart creates a PVC for database data. The app chart creates a
separate backup PVC.

Live problem:

```text
no persistent volumes available for this claim and no storage class is set
```

PVCs were pending because the cluster had no dynamic StorageClass.

Live fix on the worker node:

```sh
sudo mkdir -p /var/lib/kubequest/mysql /var/lib/kubequest/backups
sudo chmod 777 /var/lib/kubequest/mysql /var/lib/kubequest/backups
```

Static PV manifests were created for:

- MySQL data.
- Backup files.

Repo fallback:

```text
infrastructure/storage/local-pvs.sample.yaml
```

Validation:

```sh
kubectl get pv
kubectl get pvc -n sample-app
```

Observed result:

```text
data-sample-app-mysql-0            Bound
sample-app-sample-app-backup-pvc   Bound
```

Justification: local PVs are appropriate for the provided fixed-node training
environment when no cloud block storage provisioner is available.

## 19. Database Backup

Template:

```text
apps/kubequest/charts/kubequest-app/templates/backup-cronjob.yaml
```

Live validation:

```sh
kubectl get pods -n sample-app
```

Observed result:

```text
sample-app-sample-app-db-backup-...  Completed
```

Justification: a CronJob is the Kubernetes-native way to schedule periodic
database backups.

## 20. Resources, Labels, Replicas, Affinity

Implemented best practices:

- CPU and memory requests/limits.
- Recommended Kubernetes labels.
- Multiple replicas.
- Pod anti-affinity.
- Topology spread constraints.
- PodDisruptionBudget.
- Readiness/liveness probes.
- RollingUpdate with `maxUnavailable: 0`.

Relevant files:

```text
apps/kubequest/charts/kubequest-app/values.yaml
apps/kubequest/charts/kubequest-app/templates/deployment.yaml
apps/kubequest/charts/kubequest-app/templates/pdb.yaml
```

Justification: these settings make the application safer during scheduling,
node disruption, and rolling deployments.

## 21. Network Policy

Template:

```text
apps/kubequest/charts/kubequest-app/templates/networkpolicy.yaml
```

Purpose:

- Allow ingress traffic only from ingress namespace.
- Allow app-to-MySQL communication.
- Allow DNS.

Justification: this is a bonus network-hardening measure and follows least
privilege principles.

## 22. Autoscaling

HPA template:

```text
apps/kubequest/charts/kubequest-app/templates/hpa.yaml
```

Live HPA:

```sh
kubectl get hpa -n sample-app
```

Before load:

```text
cpu: 30%/70%   REPLICAS 2
```

Load test through SSH tunnel:

```sh
for i in {1..300}; do
  curl -s -H 'Host: sample-app.local' http://127.0.0.1:8888/ >/dev/null &
done
wait
```

Observed spike:

```text
cpu: 255%/70%
```

Observed scale:

```text
REPLICAS 5
```

Validation:

```sh
kubectl get hpa -n sample-app
kubectl get pods -n sample-app
```

Justification: HPA proves the platform can react to CPU pressure and scale
application replicas automatically.

## 23. Broken Deployment And Rollback

First identify the container name:

```sh
kubectl -n sample-app get deploy sample-app-sample-app \
  -o jsonpath='{.spec.template.spec.containers[*].name}{"\n"}'
```

Observed:

```text
app
```

Break the deployment:

```sh
kubectl -n sample-app set image deployment/sample-app-sample-app app=bad-image:broken
kubectl -n sample-app rollout status deployment/sample-app-sample-app --timeout=90s
```

Observed:

```text
error: timed out waiting for the condition
```

Rollback:

```sh
kubectl -n sample-app rollout undo deployment/sample-app-sample-app
kubectl -n sample-app rollout status deployment/sample-app-sample-app --timeout=120s
kubectl -n sample-app get pods
```

Observed:

```text
deployment "sample-app-sample-app" successfully rolled out
```

Justification: this directly satisfies the defense requirement to show a
broken deployment and rollback.

## 24. OPA Gatekeeper Validating Webhook

Component:

```text
infrastructure/policies
```

Live install:

```sh
helm repo add gatekeeper https://open-policy-agent.github.io/gatekeeper/charts
helm repo update
helm install gatekeeper gatekeeper/gatekeeper \
  --namespace gatekeeper-system \
  --create-namespace
```

Policy:

- Require CPU limits.
- Require memory limits.
- Require CPU requests.
- Require memory requests.

Live denial test:

```sh
kubectl run no-resources-test -n sample-app --image=nginx --restart=Never
```

Observed:

```text
admission webhook "validation.gatekeeper.sh" denied the request
container <no-resources-test> is missing required limit <cpu>
container <no-resources-test> is missing required limit <memory>
container <no-resources-test> is missing required request <cpu>
container <no-resources-test> is missing required request <memory>
```

Justification: the subject asks for a validating webhook using OPA. Gatekeeper
is OPA's Kubernetes-native policy controller.

## 25. Authentication

Repo components:

```text
infrastructure/auth/dex.yaml
infrastructure/auth/kube-api-rbac.yaml
scripts/create-platform-secrets.sh
```

Prepared features:

- Dex identity provider.
- OAuth2-proxy client.
- Kubectl OIDC client.
- ClusterRoleBinding for `kubequest-admins`.
- OAuth-protected ingress annotations for tools.

Kubernetes API OIDC arguments documented in:

```text
docs/04-aws-cluster-bootstrap.md
```

Important note for defense:

```text
Dex/OIDC and OAuth2-proxy are prepared in the repository. The live cluster also
uses Dashboard token login and Kubernetes RBAC. If asked specifically about
Dex live status, explain whether it has been deployed on that live cluster.
```

Justification: authentication is split between web-tool access and Kubernetes
API access. Dex centralizes identity, OAuth2-proxy protects web tools, and RBAC
authorizes Kubernetes actions.

## 26. Cert-Manager Bonus

Component:

```text
infrastructure/cert-manager
```

Includes:

- `kubequest-selfsigned` ClusterIssuer.
- `letsencrypt-staging` ClusterIssuer template.
- App ingress TLS support.

Render:

```sh
kustomize build --enable-helm infrastructure/cert-manager
```

Justification: TLS/certificate management is listed as a bonus. Self-signed TLS
works for private demo domains; Let's Encrypt staging is prepared for public DNS.

## 27. Argo CD Bonus

Component:

```text
infrastructure/argocd
```

Includes:

- Argo CD Helm chart values.
- Example `Application` for platform.
- Example `Application` for app.

Render:

```sh
kustomize build --enable-helm infrastructure/argocd
```

Before applying:

```text
Replace REPLACE_ME in infrastructure/argocd/applications.yaml.
```

Justification: Argo CD is a strong GitOps bonus. The repo already uses
Kustomize; Argo CD would continuously reconcile those manifests.

## 28. Private Registry Bonus

Chart values:

```yaml
privateRegistry:
  enabled: true
  secretName: kubequest-registry
```

Secret generation:

```sh
REGISTRY_SERVER=ghcr.io \
REGISTRY_USERNAME=my-user \
REGISTRY_PASSWORD=my-token \
sh scripts/create-app-secrets.sh
```

Justification: private registry support is listed as a bonus and is common in
professional Kubernetes deployments.

## 29. Security Audit Bonus

Script:

```text
scripts/security-audit.sh
```

Run:

```sh
sh scripts/security-audit.sh
```

Always runs:

- Helm lint.
- Helm template.
- Kustomize render.

Runs if installed:

- kubeconform.
- kube-score.
- trivy config scan.

Justification: this addresses the bonus about Helm artifact/security
evaluation and creates a repeatable pre-defense validation command.

## 30. Live Final State

Final cluster snapshot showed:

- All core Kubernetes pods running.
- Ingress running.
- Dashboard running.
- Grafana/Prometheus running.
- Loki/promtail running.
- Metrics Server running.
- Gatekeeper running.
- MySQL running.
- App pods running.
- Backup job completed.
- HPA scaled app to 5 replicas after load.
- Gatekeeper policy in `deny` mode.

Representative commands:

```sh
kubectl get pods -A
kubectl get hpa -n sample-app
kubectl get k8srequiredresources
```

Representative result:

```text
sample-app-sample-app   cpu: 30%/70%   REPLICAS 5
require-cpu-memory      deny           0 violations
```

## 31. Defense Story

A concise defense explanation:

```text
We built a Kubernetes platform on the provided AWS VMs. The ingress node
exposes applications through ingress-nginx. The monitoring node hosts
Prometheus, Grafana, Loki, and logging agents. The application was converted
from Docker Compose into a Helm chart and deployed through a Kustomize GitOps
overlay. MySQL uses the official Bitnami chart, persistent storage, and a
backup CronJob.

We implemented Kubernetes best practices: requests and limits, secrets,
recommended labels, multiple replicas, anti-affinity, topology spread,
readiness/liveness probes, PDB, HPA, and NetworkPolicy.

For security, we use Gatekeeper as an OPA validating webhook. We demonstrated
that a pod without CPU and memory resources is denied. Authentication is
prepared with Dex/OAuth2-proxy and Dashboard access is protected by Kubernetes
token/RBAC.

For live operations, we demonstrated logs in Loki, metrics in Grafana,
autoscaling with HPA, and a failed deployment followed by rollback.
```

## 32. Main Commands To Remember

Platform:

```sh
sh scripts/deploy-platform.sh
sh scripts/deploy-dashboard.sh
```

Application:

```sh
sh scripts/create-app-secrets.sh
kustomize build --enable-helm apps/kubequest/gitops/overlays/dev | kubectl apply -f -
```

Verify:

```sh
sh scripts/verify.sh
```

Load:

```sh
HOST=app.kubequest.local URL=http://127.0.0.1:8888/ REQUESTS=1000 CONCURRENCY=20 sh scripts/load-test.sh
```

Broken deploy:

```sh
sh scripts/broken-deploy.sh || true
sh scripts/rollback.sh
```

Security audit:

```sh
sh scripts/security-audit.sh
```

## 33. Why This Design Is Defensible

- It uses standard Kubernetes tools instead of custom fragile scripts.
- It keeps infrastructure and app deployment declarative.
- It uses Helm for packaged software and Kustomize for environment composition.
- It uses official charts where required.
- It avoids committing secrets.
- It demonstrates real operations, not only static YAML.
- It includes live evidence for metrics, logs, rollback, backup, HPA, and policy
  enforcement.
- It has clear documentation and reproducible commands.

## 34. Known Caveats

- Public DNS was not available, so `/etc/hosts` and SSH tunnels were used for
  browser access.
- The live cluster had no default StorageClass, so static local PVs were
  required.
- Dex/OAuth2-proxy is prepared in the repository, but the live defense cluster
  should be checked before claiming it is actively running.
- Argo CD and cert-manager are optional bonus stacks and should be applied only
  after replacing placeholder values such as repository URLs and issuer email.

## 35. Final Checklist

Before defense, capture screenshots or terminal output for:

- `kubectl get nodes -o wide`
- `kubectl get pods -A`
- App page and counter.
- `kubectl get pvc -A`
- Backup pod `Completed`.
- Grafana dashboards.
- Loki query for app logs.
- HPA before and after load.
- Rollback command output.
- Gatekeeper denial output.
- Dashboard login or dashboard view.

This set of evidence covers the mandatory requirements and several bonuses.
