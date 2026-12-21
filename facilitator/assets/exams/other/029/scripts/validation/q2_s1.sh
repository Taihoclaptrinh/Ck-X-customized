#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n packets "$@"; }
k get svc edge -o json | jq -e '.spec.type=="NodePort" and .spec.externalTrafficPolicy=="Local" and .spec.selector.app=="edge"'
