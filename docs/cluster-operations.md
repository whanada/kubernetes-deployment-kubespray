# Cluster operations

These settings are prepared by `cluster.yml`; they take effect only after the relevant playbooks run successfully on the target nodes. Existing clusters need a reviewed rollout and maintenance plan.

## Local environment

Install `uv`, then run `./setup-local.sh`. It recreates `.venv` with Python 3.13 and installs the requirements from the pinned Kubespray submodule. The script clears the existing `.venv`. Helm is installed locally only if `./tools/install-helm.sh` is run; put `~/.local/bin` on `PATH`.

## API VIP

Kubespray installs kube-vip. Its VIP address is `vip` and its network interface is `iface` from the inventory; MetalLB uses `kube_vip_range_loadbalancer` for application Services. The API VIP must not overlap the MetalLB address pool. Test first-cluster bootstrap, API access and VIP failover on the target network before production.

## Certificate renewal

Kubespray's `k8s-certs-renew.timer` is enabled on the control planes. It runs on the first Monday of each month, starting at 03:00 in each node's system timezone; subsequent control planes use successive hours based on inventory order, wrapping after 20 nodes. Kubespray adds a fixed randomized delay of 10 minutes per control plane. Check time synchronization and ensure the delay and run time cannot overlap across nodes; staggering does not guarantee a successful or disruption-free rollout.

On a control-plane node, inspect the timer and certificate expiration:

```bash
systemctl list-timers k8s-certs-renew.timer
sudo kubeadm certs check-expiration
sudo journalctl -u k8s-certs-renew.service
```

The timer concerns kubeadm-managed certificates. It does not renew external certificates or CAs. Changing the inventory order can change schedules. Test renewal and API recovery before relying on it.

## Auditing and Hubble

The playbook enables API audit and provisions auditd on Debian-based nodes. The optional Alloy monitoring stack collects both node and API audit log paths. Hubble's static exporters, Relay and UI are configured when using Cilium; Prometheus collection requires the optional monitoring stack. The UI is not published externally by this repository. See [monitoring](../deployments/monitoring/README.md) for details and limits.
