#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
cd /tmp/exam
helm lint web-1.1.0.tgz --strict
for r in blue green; do
  n=1; stage=dev
  if [[ $r == green ]]; then n=3; stage=prod; fi
  helm list -n shop -o json | jq -e --arg r "$r" 'any(.[];.name==$r and .chart=="web-1.1.0" and .app_version=="1.27.5" and .status=="deployed")'
  helm get values "$r" -n shop -a -o json | jq -e --argjson n "$n" --arg s "$stage" '.replicas==$n and .stage==$s'
  k get deploy "$r" -o json | jq -e --argjson n "$n" --arg s "$stage" '.spec.replicas==$n and .status.readyReplicas==$n and any(.spec.template.spec.containers[].env[];.name=="STAGE" and .value==$s)'
done
