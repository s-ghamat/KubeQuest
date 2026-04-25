#!/usr/bin/env sh
set -eu

kubectl get nodes -o wide
kubectl get pods -A
kubectl get ingress -A
kubectl get hpa -n kubequest-app
kubectl get pvc -n kubequest-app
kubectl get constrainttemplates
kubectl get validatingwebhookconfigurations
