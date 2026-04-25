#!/usr/bin/env sh
set -eu

kubectl rollout undo deployment/kubequest-app -n kubequest-app
kubectl rollout status deployment/kubequest-app -n kubequest-app
kubectl get pods -n kubequest-app
