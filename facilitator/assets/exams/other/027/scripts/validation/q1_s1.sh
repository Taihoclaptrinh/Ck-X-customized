#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n sizing "$@"; }
k get vpa web -o json | jq -e '.spec.targetRef.kind=="Deployment" and .spec.targetRef.name=="web" and .spec.updatePolicy.updateMode=="Off"'
