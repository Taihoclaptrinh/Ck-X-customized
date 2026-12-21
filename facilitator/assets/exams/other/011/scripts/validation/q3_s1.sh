#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n pki "$@"; }
k get certificate api -o json | jq -e '.spec.privateKey.rotationPolicy=="Always" and .status.revision>=2 and .status.renewalTime!=null and any(.status.conditions[]; .type=="Ready" and .status=="True")'
