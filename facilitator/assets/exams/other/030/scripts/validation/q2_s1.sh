#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n dataplane "$@"; }
k get cm ipvs -o json | jq -e '.data["vip"]=="10.96.1.8:80" and .data["scheduler"]=="rr"'
