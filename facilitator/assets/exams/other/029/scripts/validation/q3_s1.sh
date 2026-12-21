#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n packets "$@"; }
k get svc edge -o json | jq -e '.spec.internalTrafficPolicy=="Local"'
k get ds regional -o json | jq -e '.status.numberReady>=2 and .status.numberReady==.status.desiredNumberScheduled and .spec.template.metadata.labels.app=="edge"'
