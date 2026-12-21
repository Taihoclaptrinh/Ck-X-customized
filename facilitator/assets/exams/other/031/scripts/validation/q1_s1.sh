#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n discovery "$@"; }
k get pod broken -o json | jq -e '.spec.dnsPolicy=="ClusterFirst" and .spec.dnsConfig==null'
