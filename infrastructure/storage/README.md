# Local PersistentVolumes

The KubeQuest AWS training cluster may not provide a default StorageClass. In
that case, MySQL and backup PVCs stay `Pending` until static PersistentVolumes
are created.

Use `local-pvs.sample.yaml` as a template when dynamic provisioning is absent:

1. Create the host directories on the selected worker node.
2. Replace `REPLACE_WITH_WORKER_NODE_HOSTNAME` with the node's
   `kubernetes.io/hostname`.
3. Apply the copied manifest with `kubectl apply -f`.

For the live group-46 cluster, the working paths were:

```sh
sudo mkdir -p /var/lib/kubequest/mysql /var/lib/kubequest/backups
sudo chmod 777 /var/lib/kubequest/mysql /var/lib/kubequest/backups
```
