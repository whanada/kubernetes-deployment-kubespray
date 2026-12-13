#!/usr/bin/env bash
# Install or update the RustFS operator (manages RustFS "Tenant" resources).
# STS (temporary credentials for Kubernetes service accounts) is not used here,
# so it is disabled; it would otherwise require a pre-created TLS secret.
set -euo pipefail

helm repo add rustfs-operator https://operator.rustfs.com
helm repo update rustfs-operator

helm upgrade --install rustfs-operator rustfs-operator/rustfs-operator \
  --namespace rustfs-system \
  --create-namespace \
  --version 0.0.9 \
  --set sts.enabled=false \
  --wait
