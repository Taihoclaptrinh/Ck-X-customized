#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n release "$@"; }
k rollout status deploy/site --timeout=8s
k exec client -- wget -qO- http://site | grep -i nginx
