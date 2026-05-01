# Application Deployment

The application originally delivered through Docker Compose is deployed through
the local Helm chart in `apps/kubequest/charts/kubequest-app`.

The provided Laravel source is stored in `apps/kubequest/source`. Its
`docker-compose.yaml` used Apache/PHP on port `80` and MySQL on port `3306`;
the Helm chart keeps those runtime assumptions and replaces Compose networking,
Traefik, and the Docker volume with Kubernetes Ingress, Service, PVC, Secret,
and a MySQL chart dependency.

## Prepare Dependencies

```sh
helm dependency update apps/kubequest/charts/kubequest-app
```

## Build Application Image

```sh
docker build -t ghcr.io/example/kubequest-laravel:1.0.0 apps/kubequest/source
docker push ghcr.io/example/kubequest-laravel:1.0.0
```

Update `apps/kubequest/gitops/overlays/dev/values.yaml` with your real registry
path before deploying.

## Deploy With Helm

```sh
sh scripts/create-app-secrets.sh
helm upgrade --install kubequest-app apps/kubequest/charts/kubequest-app \
  --namespace kubequest-app \
  --create-namespace \
  -f apps/kubequest/gitops/overlays/dev/values.yaml
```

## Deploy With GitOps/Kustomize

```sh
sh scripts/create-app-secrets.sh
kustomize build --enable-helm apps/kubequest/gitops/overlays/dev | kubectl apply -f -
```

The secret script generates `APP_KEY`, `mysql-password`, and
`mysql-root-password` at deployment time unless you provide `APP_KEY`,
`MYSQL_PASSWORD`, or `MYSQL_ROOT_PASSWORD` in the environment.

## Verify

```sh
kubectl get pods -n kubequest-app
kubectl logs job/kubequest-app-migrate -n kubequest-app
kubectl get hpa -n kubequest-app
kubectl get networkpolicy -n kubequest-app
kubectl rollout status deployment/kubequest-app -n kubequest-app
curl -H "Host: app.kubequest.local" http://INGRESS_IP/health
```

## Commit Messages

```text
feat: add kubequest application helm chart
feat: add application gitops deployment overlay
feat: add database persistence and backup job
feat: vendor provided laravel sample app
refactor: align app chart with mysql compose service
```
