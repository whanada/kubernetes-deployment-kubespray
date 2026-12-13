# Velero

Velero backs up and restores Kubernetes resources and, when configured and tested, persistent volume data. The official Helm chart is pinned to 12.2.1, Velero to 1.18.5 and the S3 plugin to 1.14.4. It is optional and is not installed by the cluster playbook. No backup schedule or GUI is installed automatically. Upstream lists Kubernetes 1.36 as expected to be compatible with Velero 1.18, but its published test matrix lists tests through Kubernetes 1.35; validate this combination in a lab.

## Prerequisites

- A working cluster, kubectl, Helm and Velero CLI compatible with the server.
- A separately managed S3-compatible bucket with suitable credentials, network access, TLS trust, retention and access controls. Prefer a failure domain independent of the Kubernetes cluster and its Ceph storage. Verify the S3 implementation with the plugin, including multipart uploads.
- For CSI snapshots: the Kubernetes snapshot CRDs/controller and a CSI driver supporting snapshots. Create one labeled VolumeSnapshotClass per CSI driver as described in the [Velero CSI documentation](https://velero.io/docs/v1.18/csi/). This repository's existing Ceph examples do not install the snapshot controller or snapshot classes.
- Node agent support is enabled in the example for CSI snapshot data movement and filesystem backup; ensure it can run on every eligible node and that the kubelet paths match the nodes.

## Installation

Create the S3 bucket and an AWS-style credentials file in a protected location outside Git:

```ini
[default]
aws_access_key_id = YOUR_ACCESS_KEY
aws_secret_access_key = YOUR_SECRET_KEY
```

Copy `values.example.yaml` outside this repository, replace the bucket, region and HTTPS S3 endpoint, and review the settings. Create the namespace and Secret from the credentials file, then install:

```bash
kubectl create namespace velero
kubectl -n velero create secret generic velero-s3-credentials --from-file=cloud=/secure/path/to/credentials
./deployments/velero/install.sh /secure/path/to/values.yaml
kubectl -n velero get backupstoragelocations
```

The script installs a new Helm release; it does not upgrade an existing one. Wait for the storage location to report `Available` before creating a backup. Custom TLS CAs need to be configured in the BackupStorageLocation.

## Test backup and restore

After configuring CSI snapshot classes, try a disposable namespace containing a representative PVC:

```bash
velero backup create example --include-namespaces example --snapshot-move-data
velero backup describe example --details
velero restore create --from-backup example --namespace-mappings example:example-restore
velero restore describe <restore-name> --details
```

`--snapshot-move-data` requests that supported CSI snapshots be copied to object storage; without data movement, a snapshot may remain in the same storage failure domain. Check backup and restore warnings and verify file contents. Filesystem backup is a separate mode and has its own prerequisites. Database-consistent recovery may require database-native backups or application hooks. Backups can contain Kubernetes Secrets; protect the object store. The built-in data mover's default repository encryption key is common, so access control and independent encryption remain important. Velero does not replace an etcd disaster-recovery plan. Do not assume the untested configuration provides production recovery.

## Optional GUI

Velero itself is operated through its CLI and Kubernetes resources. [Velero UI](https://github.com/otwld/velero-ui) is an independently maintained web interface. It is not installed here. Evaluate its release, RBAC and authentication before deploying it; do not expose it publicly without proper access controls.
