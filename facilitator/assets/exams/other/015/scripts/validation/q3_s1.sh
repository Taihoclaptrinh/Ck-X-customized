#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n companions "$@"; }
k get job report -o json | jq -e '.spec.template.spec | .restartPolicy=="Never" and any(.initContainers[];.name=="helper" and .restartPolicy=="Always") and any(.containers[];.name=="app")'
