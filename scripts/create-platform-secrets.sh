#!/usr/bin/env sh
set -eu

random_secret() {
  openssl rand -base64 32 | tr -d '\n'
}

GRAFANA_ADMIN_USER="${GRAFANA_ADMIN_USER:-admin}"
GRAFANA_ADMIN_PASSWORD="${GRAFANA_ADMIN_PASSWORD:-$(random_secret)}"
OAUTH2_PROXY_CLIENT_SECRET="${OAUTH2_PROXY_CLIENT_SECRET:-$(random_secret)}"
OAUTH2_PROXY_COOKIE_SECRET="${OAUTH2_PROXY_COOKIE_SECRET:-$(openssl rand -base64 24 | tr -d '\n')}"

kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace auth --dry-run=client -o yaml | kubectl apply -f -

kubectl create secret generic grafana-admin \
  --namespace monitoring \
  --from-literal=admin-user="$GRAFANA_ADMIN_USER" \
  --from-literal=admin-password="$GRAFANA_ADMIN_PASSWORD" \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl create secret generic oauth2-proxy-client \
  --namespace auth \
  --from-literal=client-secret="$OAUTH2_PROXY_CLIENT_SECRET" \
  --dry-run=client -o yaml | kubectl apply -f -

cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: Secret
metadata:
  name: oauth2-proxy-values
  namespace: auth
  labels:
    app.kubernetes.io/name: oauth2-proxy
    app.kubernetes.io/component: authentication
    app.kubernetes.io/part-of: kubequest
    app.kubernetes.io/managed-by: script
type: Opaque
stringData:
  values.yaml: |
    config:
      clientID: oauth2-proxy
      clientSecret: ${OAUTH2_PROXY_CLIENT_SECRET}
      cookieSecret: ${OAUTH2_PROXY_COOKIE_SECRET}
    extraArgs:
      provider: oidc
      oidc-issuer-url: https://dex.kubequest.local
      email-domain: "*"
      upstream: static://200
      cookie-secure: "true"
      redirect-url: https://auth.kubequest.local/oauth2/callback
    ingress:
      enabled: true
      className: nginx
      hosts:
        - auth.kubequest.local
      path: /oauth2
    resources:
      requests:
        cpu: 50m
        memory: 64Mi
      limits:
        cpu: 250m
        memory: 128Mi
EOF
