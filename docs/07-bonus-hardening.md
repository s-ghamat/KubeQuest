# Bonus Hardening

This project includes several bonus items beyond the base KubeQuest
requirements.

## Manifest And Helm Security Evaluation

Run the audit script before defense or before merging infrastructure changes:

```sh
sh scripts/security-audit.sh
```

The script always runs:

- `helm lint` for the application chart.
- `helm template` for the application chart.
- `kustomize build --enable-helm` for the platform.

If installed locally, it also runs:

- `kubeconform` for Kubernetes schema validation.
- `kube-score` for Kubernetes best-practice checks.
- `trivy config` for high and critical IaC findings.

## Lightweight Application Image

The Laravel Dockerfile is optimized for production usage:

- Installs only required OS packages with `--no-install-recommends`.
- Removes `apt` package indexes after installation.
- Installs Composer dependencies without dev packages.
- Uses optimized Composer autoloading.
- Copies `composer.json` and `composer.lock` before application sources to
  improve Docker layer caching.

## Network And Rollout Hardening

The application chart includes:

- `NetworkPolicy` to restrict traffic.
- `PodDisruptionBudget`.
- Rolling updates with `maxUnavailable: 0`.
- Readiness and liveness probes.
- HPA plus Metrics Server for autoscaling.

## TLS With Cert-Manager

The optional `infrastructure/cert-manager` stack installs cert-manager and
defines:

- `kubequest-selfsigned` for local/private defense domains.
- `letsencrypt-staging` for public DNS validation rehearsals.

The application ingress supports TLS through:

```yaml
ingress:
  tls:
    enabled: true
    secretName: kubequest-app-tls
```

The dev overlay enables TLS annotations for cert-manager.

## Argo CD GitOps

The optional `infrastructure/argocd` stack installs Argo CD and provides two
sample `Application` resources:

- `kubequest-platform` for the cluster platform overlay.
- `kubequest-app` for the application overlay.

Before applying it, replace `REPLACE_ME` in
`infrastructure/argocd/applications.yaml` with the actual GitHub organization or
username.

## Private Registry Pulls

The app chart supports image pull secrets through:

```yaml
privateRegistry:
  enabled: true
  secretName: kubequest-registry
```

`scripts/create-app-secrets.sh` can create the registry secret when these
environment variables are set:

```sh
REGISTRY_SERVER=ghcr.io \
REGISTRY_USERNAME=my-user \
REGISTRY_PASSWORD=my-token \
sh scripts/create-app-secrets.sh
```
