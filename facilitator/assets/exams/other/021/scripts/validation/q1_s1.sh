#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n control "$@"; }
k get deploy cart -o json | jq -e '.spec.replicas==2 and .status.readyReplicas==2'
old=$(cat /tmp/exam/old-uid)
k get pods -l app=cart -o json | jq -e --arg old "$old" '(.items|length)==2 and all(.items[];.metadata.uid!=$old)'
