#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n dataplane "$@"; }
k get cm bpf -o json | jq -e '.data["cause"]=="POLICY" and .data["port"]=="8443"'
