#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n plumbing "$@"; }
k get cm mount -o json | jq -e '.data["pv"]=="db" and .data["handle"]=="vol-28"'
