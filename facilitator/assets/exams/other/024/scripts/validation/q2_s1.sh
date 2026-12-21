#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n release "$@"; }
k get deploy site -o json | jq -e '.spec.template.spec | .terminationGracePeriodSeconds==30 and .containers[0].lifecycle.preStop.exec.command==["sleep","5"]'
