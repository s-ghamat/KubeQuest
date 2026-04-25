#!/usr/bin/env sh
set -eu

helm dependency update apps/kubequest/charts/kubequest-app
kustomize build --enable-helm apps/kubequest/gitops/overlays/dev | kubectl apply -f -
kubectl rollout status deployment/kubequest-app -n kubequest-app
kubectl rollout status statefulset/kubequest-app-mysql -n kubequest-app
