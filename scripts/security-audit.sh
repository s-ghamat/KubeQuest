#!/usr/bin/env sh
set -eu

TMP_DIR="${TMPDIR:-/tmp}/kubequest-security-audit"
APP_RENDER="$TMP_DIR/app.yaml"
PLATFORM_RENDER="$TMP_DIR/platform.yaml"

mkdir -p "$TMP_DIR"

echo "== Helm lint: application chart =="
helm lint apps/kubequest/charts/kubequest-app

echo "== Helm template: application chart =="
helm template kubequest-app apps/kubequest/charts/kubequest-app \
  --namespace kubequest-app > "$APP_RENDER"

echo "== Kustomize render: platform =="
kustomize build --enable-helm clusters/aws/overlays/dev > "$PLATFORM_RENDER"

if command -v kubeconform >/dev/null 2>&1; then
  echo "== kubeconform =="
  kubeconform -strict -summary "$APP_RENDER" "$PLATFORM_RENDER"
else
  echo "SKIP kubeconform: command not found"
fi

if command -v kube-score >/dev/null 2>&1; then
  echo "== kube-score =="
  kube-score score "$APP_RENDER" "$PLATFORM_RENDER"
else
  echo "SKIP kube-score: command not found"
fi

if command -v trivy >/dev/null 2>&1; then
  echo "== trivy config scan =="
  trivy config --severity HIGH,CRITICAL .
else
  echo "SKIP trivy: command not found"
fi

echo "Rendered manifests are in $TMP_DIR"
