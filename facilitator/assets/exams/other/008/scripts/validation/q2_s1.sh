#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n metrics "$@"; }
k get --raw /api/v1/namespaces/metrics/services/collector:http/proxy/metrics | grep -E '^process_cpu_seconds_total.*team="checkout"'
