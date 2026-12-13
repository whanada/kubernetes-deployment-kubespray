# Proxmox Ceph preparation

Use an existing Ceph cluster. Create a CephFS filesystem and subvolume group for shared volumes and an RBD pool for block volumes. Configure dedicated least-privilege CephX users using the [Ceph CSI capabilities](https://github.com/ceph/ceph-csi/blob/v3.18.1/docs/capabilities.md), and store keys outside Git. Use `ceph -s`, `ceph fs ls`, `ceph osd pool ls` and `ceph mon dump` to review the existing environment first. Pool layout, replicas, MDS placement and failure domains depend on the Proxmox deployment; do not run fixed host-specific provisioning commands without reviewing a plan.

See [CephFS](../cephfs/README.md) and [Ceph RBD](../ceph-rbd/README.md).

Review the intended changes, then explicitly apply them on a Ceph admin host:

```bash
./deployments/ceph/prepare-proxmox.sh --plan user@ceph-admin <filesystem> <cephfs-data-pool> <rbd-pool>
./deployments/ceph/prepare-proxmox.sh --apply user@ceph-admin <filesystem> <cephfs-data-pool> <rbd-pool>
```

Apply creates missing pools using Ceph defaults, attaches the data pool to an existing filesystem and initializes the RBD pool and CSI subvolume group. Confirm cluster pool defaults and replication first. The filesystem, MDS and CephX users are managed separately. Do not use this script against pools already assigned to other applications.
