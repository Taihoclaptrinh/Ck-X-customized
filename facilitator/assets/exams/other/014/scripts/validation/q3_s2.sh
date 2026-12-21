#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n sandbox "$@"; }
kubectl -n secure wait pod/audit --for=condition=Ready --timeout=5s
kubectl -n secure exec audit -- id -u | grep -Fx 1000
kubectl -n secure get pod audit -o json | jq -e '.spec as $s | $s.containers[0].securityContext | .allowPrivilegeEscalation==false and (.capabilities.drop|index("ALL")!=null) and (.runAsNonRoot // $s.securityContext.runAsNonRoot) and ((.seccompProfile // $s.securityContext.seccompProfile).type=="RuntimeDefault")'
