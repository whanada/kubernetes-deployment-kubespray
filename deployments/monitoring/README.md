# Monitoring

Optional stack: kube-prometheus-stack, Thanos, Loki and Grafana Alloy; no dashboards are included. RustFS supplies only the Thanos and Loki buckets. Review resource sizes, retention, storage class, replica counts, cluster labels and S3 endpoint in the values files before use. No public ingress is installed by default. Configure secure access separately.

Prerequisites: working Kubernetes and Helm, Ceph RBD StorageClass, RustFS tenant with `thanos` and `loki` credentials, and compatible networking. Run `./deployments/rustfs/install-operator.sh`, `./deployments/rustfs/create-secrets.sh`, then review and apply `deployments/rustfs/tenant.example.yaml`. Confirm buckets and pods are ready. Then run `./deployments/monitoring/install.sh`. The script upgrades existing Helm releases; review changes first. Existing credentials are left unchanged. Metrics scrapes require the relevant component metrics to be enabled; etcd is disabled by default. The S3 connection defaults to unencrypted HTTP inside the cluster; configure TLS and network restrictions as appropriate. Helm installs have not been tested against a cluster.

Thanos and Loki use a single RustFS tenant and its backing volume. Replication in Ceph does not remove RustFS as an application-level single point of failure. Configure off-cluster backups and test recovery.

`ingress.example.yaml` is an uninstalled example; replace the hostname and issuer and configure authentication before exposing the endpoint. Loki is not exposed by this example. The cluster playbook sets the Hubble options; `examples/cilium-options.yml` only contains optional download settings and is not automatically loaded.

## Audit logs

The cluster playbook installs and enables `auditd` on Debian-based nodes and loads rules for identity, sudo, SSH and Kubernetes configuration changes. It also enables the Kubernetes API audit log using Kubespray's default audit policy and rotation settings. Alloy reads `/var/log/audit/audit.log` and the API server's host path `/var/log/kubernetes/audit/kube-apiserver-audit.log` through its `/var/log` mount and sends them to Loki. These pipelines do not intentionally rate-limit events; delivery is not a guarantee of lossless audit logging. Verify rule coverage, log rotation, permissions, retention, access controls and forwarding against your security requirements. Existing clusters require a controlled playbook run and API server rollout; changing these files alone does not enable auditing remotely.

## Cilium and Hubble metrics

The cluster playbook enables Cilium agent, operator and Hubble Relay metrics, Hubble Relay and UI, and the static Hubble exporters: DNS, drops, flow, flows-to-world, HTTP v2, ICMP, port distribution, TCP and SCTP. OpenMetrics is enabled. The monitoring PodMonitors collect the agent, operator, Hubble and Hubble Relay endpoints when Prometheus Operator is installed. Hubble UI is not exposed by an Ingress. HTTP and DNS L7 metrics require Cilium L7 visibility policies on the relevant workloads; enabling a metric alone does not create those policies. Metric labels and flow visibility can increase resource usage and reveal traffic metadata; size and restrict access appropriately. Cluster Mesh metrics require a separately configured Cluster Mesh, which this project does not deploy.
