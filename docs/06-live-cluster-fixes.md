# Live Cluster Fixes

These notes capture the changes made during the group-46 live cluster recovery
on 2026-05-07.

## Grafana Datasource Conflict

Grafana crashed because both Prometheus and Loki were marked as the default
datasource. The live fix was to change the Loki datasource ConfigMap from
`isDefault: true` to `isDefault: false`, then restart Grafana.

```sh
kubectl get configmap -n monitoring loki-loki-stack -o yaml \
  | sed 's/isDefault: true/isDefault: false/' \
  | kubectl apply -f -
kubectl rollout restart deployment/kube-prometheus-stack-grafana -n monitoring
kubectl rollout status deployment/kube-prometheus-stack-grafana -n monitoring
```

## Static Local Storage

The cluster had no default StorageClass, so MySQL and backup PVCs remained
pending. Static local PVs were created on the worker node hosting MySQL.

```sh
sudo mkdir -p /var/lib/kubequest/mysql /var/lib/kubequest/backups
sudo chmod 777 /var/lib/kubequest/mysql /var/lib/kubequest/backups
```

The reusable manifest template is in
`infrastructure/storage/local-pvs.sample.yaml`.

## Metrics Server

HPA existed but reported `cpu: <unknown>/70%` because the Metrics API was not
installed. Metrics Server was installed and patched with
`--kubelet-insecure-tls`; the declarative version is now in
`infrastructure/metrics-server`.

## Gatekeeper Policy

Gatekeeper was installed and a policy requiring CPU/memory requests and limits
was validated by attempting to create a pod without resources. The admission
webhook denied the pod, proving policy enforcement.
