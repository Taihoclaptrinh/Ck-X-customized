#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n queue "$@"; }
k get scaledobject orders -o json | jq -e '.spec | .scaleTargetRef.name=="consumer" and .minReplicaCount==0 and .maxReplicaCount==3 and .pollingInterval==5 and .cooldownPeriod==30 and any(.triggers[];.type=="redis" and .metadata.listName=="orders" and .metadata.listLength=="5" and .metadata.address=="redis.queue.svc.cluster.local:6379")'
