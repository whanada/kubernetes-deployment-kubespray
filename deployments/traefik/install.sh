#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

helm repo add traefik https://traefik.github.io/charts
helm repo update traefik

helm install traefik traefik/traefik \
  --namespace traefik \
  --create-namespace \
  --version 42.4.1 \
  -f values.yaml \
  --wait
