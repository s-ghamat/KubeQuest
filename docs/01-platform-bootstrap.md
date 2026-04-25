# Platform Bootstrap

The platform is deployed from Kustomize bases that render pinned Helm charts.
Run these commands from the repository root.

## Prerequisites

```sh
kubectl version --client
kustomize version
helm version
```

## Render Manifests

Kustomize must be run with Helm support because the infrastructure components
are declared as `helmCharts`.

```sh
kustomize build --enable-helm clusters/aws/overlays/dev
```

## Deploy Platform

```sh
kustomize build --enable-helm clusters/aws/overlays/dev | kubectl apply -f -
```

## Deploy OAuth2 Proxy

The OAuth2 proxy chart is installed after the `auth` namespace and secret exist:

```sh
helm repo add oauth2-proxy https://oauth2-proxy.github.io/manifests
helm repo update
helm upgrade --install oauth2-proxy oauth2-proxy/oauth2-proxy \
  --namespace auth \
  --version 10.4.3 \
  -f <(kubectl get secret oauth2-proxy-values -n auth -o jsonpath='{.data.values\.yaml}' | base64 -d)
```

Replace the placeholder Dex and OAuth2 secrets before using this outside a demo.

## Deploy Kubernetes Dashboard

The Kubernetes Dashboard project currently documents a Helm repository at
`https://kubernetes.github.io/dashboard/`, but on April 25, 2026 that endpoint
returned `404` for `index.yaml` during validation. Keep the values in
`infrastructure/dashboard/values.yaml`, then install from the chart package if
the repository is still unavailable:

```sh
helm upgrade --install kubernetes-dashboard \
  https://sourceforge.net/projects/kubernetes-dashboard.mirror/files/kubernetes-dashboard-7.14.0/kubernetes-dashboard-7.14.0.tgz/download \
  --namespace kubernetes-dashboard \
  --create-namespace \
  -f infrastructure/dashboard/values.yaml
kubectl apply -f infrastructure/dashboard/rbac.yaml
```

## Local Hostnames

Point these names to the public IP of the `ingress` VM:

```text
dashboard.kubequest.local
grafana.kubequest.local
loki.kubequest.local
dex.kubequest.local
auth.kubequest.local
app.kubequest.local
```

## Commit Messages

```text
feat: add ingress nginx platform entrypoint
feat: add kubernetes dashboard manifests
feat: add monitoring stack configuration
feat: add loki logging stack
feat: add gatekeeper validation policies
feat: add dex and oauth2 proxy auth layer
```
