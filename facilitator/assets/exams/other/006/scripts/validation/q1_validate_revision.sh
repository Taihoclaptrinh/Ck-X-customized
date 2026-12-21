#!/bin/bash
set -euo pipefail
helm list -n istio-system -o json | grep -q 'istiod-1-32'
kubectl -n istio-system rollout status deployment/istiod-1-32 --timeout=10s >/dev/null
