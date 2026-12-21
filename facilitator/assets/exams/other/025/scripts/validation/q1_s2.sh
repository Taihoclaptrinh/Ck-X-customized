#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n pressure "$@"; }
k rollout status deployment/worker --timeout=8s
