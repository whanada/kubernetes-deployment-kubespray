#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 || ! -f $1 ]]; then
  echo "Usage: $0 <configured-values.yaml>" >&2
  exit 1
fi
values_file=$1
if grep -q 'REPLACE_WITH_' "$values_file"; then
  echo 'Replace the example S3 settings before installation.' >&2
  exit 1
fi
command -v helm >/dev/null || { echo 'Helm is required.' >&2; exit 1; }
command -v kubectl >/dev/null || { echo 'kubectl is required.' >&2; exit 1; }
kubectl -n velero get secret velero-s3-credentials >/dev/null || {
  echo 'Create velero/velero-s3-credentials before installation; see README.' >&2
  exit 1
}

helm install velero oci://ghcr.io/vmware-tanzu/charts/velero \
  --namespace velero \
  --version 12.2.1 \
  --values "$values_file" \
  --wait --timeout 10m
