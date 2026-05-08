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

## If PVCs Stay Pending

If the AWS cluster has no default StorageClass, create local PVs from
`infrastructure/storage/local-pvs.sample.yaml` after creating the host
directories on the worker node.

The live group-46 cluster used:

```sh
sudo mkdir -p /var/lib/kubequest/mysql /var/lib/kubequest/backups
sudo chmod 777 /var/lib/kubequest/mysql /var/lib/kubequest/backups
```

## Demonstrate Autoscaling

Point `URL` to the ingress IP or load balancer address.

```sh
HOST=app.kubequest.local URL=http://INGRESS_IP/ REQUESTS=5000 CONCURRENCY=50 sh scripts/load-test.sh
```

Metrics Server must be available for HPA. The platform deployment includes it;
verify with:

```sh
kubectl top nodes
kubectl get hpa -n kubequest-app
```

## Demonstrate Broken Deployment And Rollback

```sh
sh scripts/broken-deploy.sh || true
sh scripts/rollback.sh
```

## Demonstrate Policy Enforcement

Gatekeeper denies pods that do not set CPU and memory requests and limits.

```sh
kubectl run no-resources-test -n kubequest-app --image=nginx --restart=Never
```

Expected result: the admission webhook rejects the pod.

## Demonstrate Bonus Security Audit

```sh
sh scripts/security-audit.sh
```

The script renders the app and platform manifests, lints the Helm chart, and
uses optional local scanners when they are installed.

## Demonstrate Optional Bonus Components

Cert-manager and Argo CD are provided as optional bonus stacks:

```sh
kustomize build --enable-helm infrastructure/cert-manager
kustomize build --enable-helm infrastructure/argocd
```

Do not apply Argo CD until `infrastructure/argocd/applications.yaml` points to
the real repository URL.

## Commit Messages

```text
chore: add deployment and defense scripts
docs: add kubequest defense runbook
```
