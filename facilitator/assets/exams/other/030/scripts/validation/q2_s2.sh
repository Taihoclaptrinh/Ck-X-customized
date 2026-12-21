#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n dataplane "$@"; }
k get cm ipvs -o json | jq -e '.data["next"]=="10.42.2.11" and .data["active"]=="8"'
