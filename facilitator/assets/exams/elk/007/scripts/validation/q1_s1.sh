#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
jq -e '.["429"]=="retry-backoff" and .["400"]=="quarantine" and .overflow=="block"' decisions.json
