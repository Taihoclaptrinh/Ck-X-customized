#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
cd /tmp/exam
helm status checkout -n shop -o json | jq -e '.info.status=="deployed" and .config.stage=="prod" and .config.replicas==2 and .config.probe=="/" and any(.hooks[]; .name=="checkout-smoke" and .last_run.phase=="Succeeded")'
k get deploy checkout -o json | jq -e '.status.readyReplicas==2'
k get pod checkout-smoke -o json | jq -e '.status.phase=="Succeeded"'
k logs checkout-smoke | grep -i 'welcome to nginx'
