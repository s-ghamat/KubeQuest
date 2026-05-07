#!/usr/bin/env sh
set -eu

HOST="${HOST:-app.kubequest.local}"
URL="${URL:-http://127.0.0.1/}"
REQUESTS="${REQUESTS:-1000}"
CONCURRENCY="${CONCURRENCY:-20}"

i=0
while [ "$i" -lt "$REQUESTS" ]; do
  j=0
  while [ "$j" -lt "$CONCURRENCY" ] && [ "$i" -lt "$REQUESTS" ]; do
    curl -fsS -H "Host: $HOST" "$URL" >/dev/null &
    i=$((i + 1))
    j=$((j + 1))
  done
  wait
done

kubectl get hpa -n kubequest-app
kubectl top pods -n kubequest-app
