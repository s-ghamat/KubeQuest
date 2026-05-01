#!/usr/bin/env sh
set -eu

APP_KEY="${APP_KEY:-base64:$(openssl rand -base64 32)}"
MYSQL_PASSWORD="${MYSQL_PASSWORD:-$(openssl rand -base64 24 | tr -d '\n')}"
MYSQL_ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-$(openssl rand -base64 24 | tr -d '\n')}"

kubectl create namespace kubequest-app --dry-run=client -o yaml | kubectl apply -f -

kubectl create secret generic kubequest-app-app \
  --namespace kubequest-app \
  --from-literal=APP_KEY="$APP_KEY" \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl create secret generic kubequest-app-db \
  --namespace kubequest-app \
  --from-literal=mysql-password="$MYSQL_PASSWORD" \
  --from-literal=mysql-root-password="$MYSQL_ROOT_PASSWORD" \
  --dry-run=client -o yaml | kubectl apply -f -
