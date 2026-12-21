#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n dataplane "$@"; }
k get cm bpf -o json | jq -e '.data["id"]=="17" and .data["ip"]=="10.42.3.5"'
