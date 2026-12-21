#!/bin/bash
set -e

# Create namespace
kubectl create namespace gateway --dry-run=client -o yaml | kubectl apply -f -

# K3s installs these CRDs with Traefik. Do not downgrade the shared API.
for crd in gateways httproutes; do
  kubectl wait --for=create "crd/$crd.gateway.networking.k8s.io" --timeout=120s
  kubectl wait --for=condition=Established "crd/$crd.gateway.networking.k8s.io" --timeout=60s
done
