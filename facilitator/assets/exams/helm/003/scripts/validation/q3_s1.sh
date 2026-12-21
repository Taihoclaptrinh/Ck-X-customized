#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
cd /tmp/exam
sha256sum -c lock.sha256
tar -tzf web-1.0.0.tgz | grep -E '^web/charts/(guard|policy)/Chart.yaml$'
helm status orders -n shop -o json | jq -e '.info.status=="deployed"'
k get pdb orders -o json | jq -e '.metadata.labels.team=="platform" and .spec.minAvailable==1 and .spec.selector.matchLabels.app=="orders" and .status.expectedPods==2 and .status.disruptionsAllowed==1'
