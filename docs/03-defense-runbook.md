# Defense Runbook

Run all commands from the repository root.

## Fresh Cluster

```sh
kubectl get nodes -o wide
kubectl label node ingress kubequest.io/role=ingress
kubectl taint node ingress kubequest.io/role=ingress:NoSchedule
kubectl label node monitoring kubequest.io/role=monitoring
kubectl taint node monitoring kubequest.io/role=monitoring:NoSchedule
```

## Deploy Platform

```sh
sh scripts/deploy-platform.sh
sh scripts/deploy-dashboard.sh
```

## Deploy Application

```sh
sh scripts/deploy-app.sh
sh scripts/verify.sh
```

## Demonstrate Autoscaling

Point `URL` to the ingress IP or load balancer address.

```sh
HOST=app.kubequest.local URL=http://INGRESS_IP/ REQUESTS=5000 CONCURRENCY=50 sh scripts/load-test.sh
```

## Demonstrate Broken Deployment And Rollback

```sh
sh scripts/broken-deploy.sh || true
sh scripts/rollback.sh
```

## Commit Messages

```text
chore: add deployment and defense scripts
docs: add kubequest defense runbook
```
