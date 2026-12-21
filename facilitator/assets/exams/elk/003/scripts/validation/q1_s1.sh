#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
k get ds beat -o json | jq -e '(.status.desiredNumberScheduled>0 and .status.numberReady==.status.desiredNumberScheduled) and (.spec.template.spec | any(.volumes[];.name=="logs" and .hostPath.path=="/var/log") and any(.containers[].volumeMounts[];.name=="logs" and .mountPath=="/var/log" and .readOnly))'
