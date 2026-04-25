#!/usr/bin/env sh
set -eu

helm upgrade --install kubernetes-dashboard \
  "https://sourceforge.net/projects/kubernetes-dashboard.mirror/files/kubernetes-dashboard-7.14.0/kubernetes-dashboard-7.14.0.tgz/download" \
  --namespace kubernetes-dashboard \
  --create-namespace \
  -f infrastructure/dashboard/values.yaml

kubectl apply -f infrastructure/dashboard/rbac.yaml
kubectl rollout status deployment/kubernetes-dashboard-api -n kubernetes-dashboard
kubectl rollout status deployment/kubernetes-dashboard-web -n kubernetes-dashboard
