#!/usr/bin/env sh
set -eu

kubectl apply -k infrastructure/namespaces
sh scripts/create-platform-secrets.sh
kustomize build --enable-helm clusters/aws/overlays/dev | kubectl apply -f -

kubectl rollout status deployment/ingress-nginx-controller -n ingress-nginx
kubectl rollout status deployment/dex -n auth
kubectl rollout status deployment/gatekeeper-controller-manager -n gatekeeper-system
kubectl rollout status deployment/kube-prometheus-stack-operator -n monitoring
kubectl rollout status statefulset/loki -n logging
