#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update prometheus-community grafana
./create-secrets.sh
helm upgrade --install kps prometheus-community/kube-prometheus-stack -n monitoring --create-namespace --version 93.11.0 -f kube-prometheus-stack.values.yaml --wait --timeout 15m
kubectl apply -f thanos.yaml
helm upgrade --install loki grafana/loki -n monitoring --version 7.7.0 -f loki.values.yaml --wait --timeout 15m
helm upgrade --install alloy-node grafana/alloy -n monitoring --version 1.16.0 -f alloy-node.values.yaml --wait --timeout 10m
helm upgrade --install alloy-cluster grafana/alloy -n monitoring --version 1.16.0 -f alloy-cluster.values.yaml --wait --timeout 10m
kubectl apply -f monitors.yaml
