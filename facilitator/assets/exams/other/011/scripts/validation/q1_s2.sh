#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n pki "$@"; }
k wait issuer/sandbox --for=condition=Ready --timeout=5s
