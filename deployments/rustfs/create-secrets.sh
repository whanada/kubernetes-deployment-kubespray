#!/usr/bin/env bash
# Create random RustFS credentials as Kubernetes Secrets (never printed or stored in Git).
#   rustfs/rustfs-root-creds    - tenant root (admin) credentials
#   rustfs/rustfs-user-thanos   - S3 user for Thanos (bucket thanos-k8s only)
#   rustfs/rustfs-user-loki     - S3 user for Loki (bucket loki-k8s only)
# Existing Secrets are left untouched, so re-running is safe.
set -euo pipefail
ns=rustfs

kubectl get namespace "$ns" >/dev/null 2>&1 || kubectl create namespace "$ns"

create() {
  local name=$1 access=$2
  if kubectl -n "$ns" get secret "$name" >/dev/null 2>&1; then
    echo "secret $ns/$name already exists, left unchanged"
    return
  fi
  local dir
  umask 077
  dir=$(mktemp -d)
  trap 'rm -rf -- "$dir"' RETURN
  printf %s "$access" > "$dir/accesskey"
  openssl rand -hex 32 | tr -d '\n' > "$dir/secretkey"
  kubectl -n "$ns" create secret generic "$name" --from-file="$dir/accesskey" --from-file="$dir/secretkey"
  rm -rf "$dir"
}

create rustfs-root-creds "admin-$(openssl rand -hex 4)"
create rustfs-user-thanos "thanos-$(openssl rand -hex 4)"
create rustfs-user-loki "loki-$(openssl rand -hex 4)"
