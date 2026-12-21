#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n discovery "$@"; }
k exec probe -- wget -T 5 -qO- http://shard-0.peers.discovery.svc.cluster.local | grep -i nginx
