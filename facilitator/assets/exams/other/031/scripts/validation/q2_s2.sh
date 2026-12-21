#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n discovery "$@"; }
for id in 0 1; do
  ip=$(k get pod shard-$id -o jsonpath='{.status.podIP}')
  k exec probe -- nslookup shard-$id.peers.discovery.svc.cluster.local | grep -F "$ip"
done
