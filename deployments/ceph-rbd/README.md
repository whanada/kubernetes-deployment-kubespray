# External Ceph RBD

Ceph RBD provides block-backed RWO volumes, complementing CephFS shared RWX volumes. This example requires an existing Ceph cluster, an initialized RBD pool and a Ceph-CSI Operator. It reuses the `ceph-external` CephConnection from the CephFS example. Configure the CephX user for the pool according to the upstream CSI capabilities and create the secret:

```bash
./deployments/cephfs/create-secret.sh <rbd-user-id> /secure/path/to/key ceph-csi-operator-system ceph-rbd-csi-secret
cp deployments/ceph-rbd/ceph-rbd.example.yaml /path/to/ceph-rbd.yaml
# Edit the pool, connection and secret references before applying.
kubectl apply -f /path/to/ceph-rbd.yaml
```

The class is not default. Retain leaves the RBD image after PVC deletion; plan cleanup and backups. For an independent RBD-only setup, create a CephConnection first. Validate provisioning, attachment, node failure and restore in a test cluster.
