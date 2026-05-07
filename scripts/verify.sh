#!/usr/bin/env sh
set -eu

kubectl get nodes -o wide
kubectl get pods -A
kubectl get ingress -A
kubectl top nodes
kubectl get hpa -n kubequest-app
kubectl top pods -n kubequest-app
kubectl get pvc -n kubequest-app
kubectl get constrainttemplates
kubectl get k8srequiredresources
kubectl get validatingwebhookconfigurations
