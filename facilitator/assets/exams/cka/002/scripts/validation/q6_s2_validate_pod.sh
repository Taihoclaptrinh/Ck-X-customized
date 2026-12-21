#!/bin/bash
set -euo pipefail
kubectl -n security get pod secure-pod -o json | jq -e '
 .status.phase=="Running" and (.spec |
 .securityContext.runAsNonRoot and .securityContext.runAsUser==1000 and
 .securityContext.seccompProfile.type=="RuntimeDefault" and any(.volumes[];.name=="html" and .emptyDir!=null) and
 any(.containers[];.image=="nginx" and .securityContext.allowPrivilegeEscalation==false and
 .securityContext.runAsNonRoot and .securityContext.runAsUser==1000 and
 any(.securityContext.capabilities.drop[];.=="ALL") and any(.volumeMounts[];.name=="html" and .mountPath=="/usr/share/nginx/html")))'
