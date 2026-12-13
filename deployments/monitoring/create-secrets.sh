#!/usr/bin/env bash
# Create the monitoring Secrets (values are never printed or stored in Git):
#   monitoring/thanos-objstore      - Thanos S3 config for bucket thanos-k8s (RustFS user 'thanos')
#   monitoring/loki-s3-creds        - Loki S3 credentials for bucket loki-k8s (RustFS user 'loki')
# Existing Secrets are left untouched, so re-running is safe. To rotate one, delete it first.
set -euo pipefail
ns=monitoring
kubectl get namespace "$ns" >/dev/null 2>&1 || kubectl create namespace "$ns"

exists() { kubectl -n "$ns" get secret "$1" >/dev/null 2>&1 && echo "secret $ns/$1 already exists, left unchanged"; }
rustfs_key() { kubectl -n rustfs get secret "rustfs-user-$1" -o jsonpath="{.data.$2}" | base64 -d; }
random() { openssl rand -base64 36 | tr -d '/+=\n' | cut -c1-32; }

if ! exists thanos-objstore; then
  umask 077
  tmp=$(mktemp)
  trap 'rm -f "$tmp"' EXIT
  cat > "$tmp" <<EOF
type: S3
config:
  bucket: thanos-k8s
  endpoint: rustfs-io.rustfs.svc:9000
  insecure: true
  region: us-east-1
  access_key: $(rustfs_key thanos accesskey)
  secret_key: $(rustfs_key thanos secretkey)
EOF
  kubectl -n "$ns" create secret generic thanos-objstore --from-file=objstore.yml="$tmp"
fi

if ! exists loki-s3-creds; then
  umask 077
  dir=$(mktemp -d)
  trap 'rm -rf "$dir"' EXIT
  rustfs_key loki accesskey > "$dir/AWS_ACCESS_KEY_ID"
  rustfs_key loki secretkey > "$dir/AWS_SECRET_ACCESS_KEY"
  kubectl -n "$ns" create secret generic loki-s3-creds --from-file="$dir/AWS_ACCESS_KEY_ID" --from-file="$dir/AWS_SECRET_ACCESS_KEY"
fi
