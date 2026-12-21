#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n discovery "$@"; }
k exec broken -- nslookup kubernetes.default.svc.cluster.local
