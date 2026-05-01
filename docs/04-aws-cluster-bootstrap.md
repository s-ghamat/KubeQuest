# AWS Cluster Bootstrap

This runbook prepares the four project VMs for a fresh defense cluster.
Run the node preparation commands on `kube-1`, `kube-2`, `ingress`, and
`monitoring` unless a section says otherwise.

## VM Roles

| VM | Kubernetes role |
| --- | --- |
| `kube-1` | control plane and worker |
| `kube-2` | worker |
| `ingress` | worker dedicated to ingress-nginx |
| `monitoring` | worker dedicated to Prometheus, Grafana, and Loki |

## Install Runtime And Kubernetes Packages

```sh
sudo swapoff -a
sudo modprobe overlay
sudo modprobe br_netfilter

cat <<EOF | sudo tee /etc/sysctl.d/99-kubernetes.conf
net.bridge.bridge-nf-call-iptables = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward = 1
EOF
sudo sysctl --system

sudo apt-get update
sudo apt-get install -y ca-certificates curl gpg containerd
sudo mkdir -p /etc/containerd
containerd config default | sudo tee /etc/containerd/config.toml >/dev/null
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
sudo systemctl enable --now containerd

sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.30/deb/Release.key \
  | sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.30/deb/ /' \
  | sudo tee /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update
sudo apt-get install -y kubelet kubeadm kubectl
sudo apt-mark hold kubelet kubeadm kubectl
```

## Initialize Control Plane

Run on `kube-1`.

```sh
sudo kubeadm init --pod-network-cidr=10.244.0.0/16
mkdir -p "$HOME/.kube"
sudo cp /etc/kubernetes/admin.conf "$HOME/.kube/config"
sudo chown "$(id -u):$(id -g)" "$HOME/.kube/config"
```

Install a CNI plugin:

```sh
kubectl apply -f https://github.com/flannel-io/flannel/releases/latest/download/kube-flannel.yml
```

Copy the `kubeadm join ...` command printed by `kubeadm init` and run it on
`kube-2`, `ingress`, and `monitoring`.

## Label And Taint Dedicated Nodes

Run from a machine with cluster admin access.

```sh
kubectl label node ingress kubequest.io/role=ingress --overwrite
kubectl taint node ingress kubequest.io/role=ingress:NoSchedule --overwrite

kubectl label node monitoring kubequest.io/role=monitoring --overwrite
kubectl taint node monitoring kubequest.io/role=monitoring:NoSchedule --overwrite
```

## Kubernetes API Authentication With Dex

Dex is deployed by the platform manifests and exposes two clients:
`oauth2-proxy` for web tools and `kubectl` for Kubernetes API login.

After Dex is reachable at `https://dex.kubequest.local`, add these arguments to
the `kube-apiserver` container in `/etc/kubernetes/manifests/kube-apiserver.yaml`
on `kube-1`:

```yaml
- --oidc-issuer-url=https://dex.kubequest.local
- --oidc-client-id=kubectl
- --oidc-username-claim=email
- --oidc-groups-claim=groups
```

The API server restarts automatically after the manifest changes. The repo also
creates a `ClusterRoleBinding` for the Dex group `kubequest-admins`.

Client login can be configured with `kubelogin`:

```sh
kubectl oidc-login setup \
  --oidc-issuer-url=https://dex.kubequest.local \
  --oidc-client-id=kubectl
```

Keep the original admin kubeconfig as the break-glass credential for the
defense.

## Deploy From The Repo

```sh
sh scripts/deploy-platform.sh
sh scripts/deploy-dashboard.sh
sh scripts/deploy-app.sh
sh scripts/verify.sh
```

## Commit Message

```text
docs: add aws cluster bootstrap runbook
```
