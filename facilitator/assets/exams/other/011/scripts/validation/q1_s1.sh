#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n pki "$@"; }
k get issuer sandbox -o json | jq -e '.spec.selfSigned!=null'
