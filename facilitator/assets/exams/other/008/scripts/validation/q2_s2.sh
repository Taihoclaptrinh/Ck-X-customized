#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n metrics "$@"; }
k get --raw '/api/v1/namespaces/metrics/services/prom:http/proxy/api/v1/query?query=process_cpu_seconds_total%7Bteam%3D%22checkout%22%7D' | jq -e '.data.result | length > 0'
