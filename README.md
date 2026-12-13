# Cluster Provisioner

Deploy a Kubernetes cluster with Kubespray v2.32.0 from your local machine.

## Requirements

- Git and [uv](https://docs.astral.sh/uv/getting-started/installation/) (the setup uses it to provision Python 3.13)
- Network access to install Python packages and SSH access to all cluster nodes
- Debian or Ubuntu nodes with a supported Python version (the auditd role uses `apt`)
- A remote user with sudo privileges

## Deploy

1. Clone the repository and prepare the local environment:

   ```bash
   git clone --recurse-submodules https://github.com/whanada/kubernetes-deployment-kubespray.git
   cd kubernetes-deployment-kubespray
   ./setup-local.sh
   ./tools/install-helm.sh
   ```

2. Edit `inventory.ini`: configure the nodes, SSH user and key, Kubernetes version, network plugin, subnets and VIP settings. Choose a Kubernetes version supported by Kubespray 2.32, such as `1.36.4`.

3. Deploy the cluster:

   ```bash
   ./deploy.sh --action=install
   ```

   To use another inventory, add `--inventory=path/to/inventory.ini`.

The Helm installer places a checksum-verified binary in `~/.local/bin` (add it to `PATH`). The setup recreates `.venv` with Python 3.13 and installs the Kubespray dependencies. The directory is excluded from Git. Validate your inventory and deployment in a test environment before using it in production.

## Optional components

See [deployments/README.md](deployments/README.md) for cert-manager, Traefik, CephFS, Ceph RBD, Longhorn, RustFS, monitoring and Velero.

## Cluster features

The playbook configures kube-vip, Kubernetes API audit logging, auditd and, when Cilium is selected, Hubble and its metrics. It enables Kubespray's kubeadm certificate renewal timer on control-plane nodes; see [cluster operations](docs/cluster-operations.md). Monitoring is installed separately. Configuration is not proof of a successful deployment: validate bootstrap, certificate renewal and failover in a lab.

## Kubespray license

This project uses [Kubespray](https://github.com/kubernetes-sigs/kubespray) as a Git submodule. Kubespray is licensed under the [Apache License 2.0](https://github.com/kubernetes-sigs/kubespray/blob/v2.32.0/LICENSE).
