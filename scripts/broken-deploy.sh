#!/usr/bin/env sh
set -eu

kubectl set image deployment/kubequest-app \
  app=ghcr.io/example/kubequest-laravel:broken \
  -n kubequest-app

set +e
kubectl rollout status deployment/kubequest-app -n kubequest-app --timeout=90s
STATUS="$?"
set -e

kubectl describe deployment/kubequest-app -n kubequest-app
exit "$STATUS"
