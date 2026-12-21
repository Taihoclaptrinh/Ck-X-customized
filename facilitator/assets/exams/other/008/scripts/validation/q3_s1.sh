#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n metrics "$@"; }
k get --raw '/api/v1/namespaces/metrics/services/prom:http/proxy/api/v1/query?query=checkout%3Aprocess_cpu%3Arate1m' | jq -e '.data.result | length > 0'
k get cm prom -o json | jq -e '.data["rules.yml"] | contains("rate(") and contains("[1m]") and contains("checkout")'
