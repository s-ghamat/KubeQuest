#!/usr/bin/env sh
set -eu

kubectl apply -f apps/kubequest/gitops/overlays/dev/namespace.yaml
sh scripts/create-app-secrets.sh
helm dependency update apps/kubequest/charts/kubequest-app
kustomize build --enable-helm apps/kubequest/gitops/overlays/dev | kubectl apply -f -
kubectl wait --for=condition=complete job/kubequest-app-migrate -n kubequest-app --timeout=180s
kubectl rollout status deployment/kubequest-app -n kubequest-app
kubectl rollout status statefulset/kubequest-app-mysql -n kubequest-app
