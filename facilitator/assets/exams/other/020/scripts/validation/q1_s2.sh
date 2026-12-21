#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n services "$@"; }
kubectl -n clients exec front -- curl -fsS --connect-timeout 2 --max-time 4 http://api.services.svc.cluster.local:5678 | grep -Fx api
