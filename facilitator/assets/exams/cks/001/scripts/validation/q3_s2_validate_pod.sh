#!/bin/bash
set -euo pipefail
kubectl -n api-security get pod secure-pod -o json | jq -e '
  .status.phase=="Running" and .spec.securityContext.runAsNonRoot and .spec.securityContext.runAsUser==1000 and
  .spec.containers[0].image=="nginx" and .spec.containers[0].securityContext.allowPrivilegeEscalation==false'
