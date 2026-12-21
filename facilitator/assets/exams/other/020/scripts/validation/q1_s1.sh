#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n services "$@"; }
k get endpointslice -l kubernetes.io/service-name=api -o json | jq -e 'any(.items[].endpoints[];.conditions.ready==true and .targetRef.kind=="Pod")'
