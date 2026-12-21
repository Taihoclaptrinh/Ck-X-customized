#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n companions "$@"; }
k wait --for=condition=Ready pod/client --timeout=5s
k logs client -c app | grep -Fx ready
