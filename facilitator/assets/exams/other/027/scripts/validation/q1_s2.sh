#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n sizing "$@"; }
k get vpa web -o json | jq -e '.status.recommendation.containerRecommendations[0].target | .cpu!=null and .memory!=null'
