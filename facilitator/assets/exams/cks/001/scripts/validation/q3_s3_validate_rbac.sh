#!/bin/bash
set -euo pipefail
kubectl get clusterrole pss-viewer-role -o json | jq -e '
 (.rules|length)==1 and (.rules[0]|.apiGroups==[""] and .resources==["namespaces"] and .resourceNames==["api-security"] and .verbs==["get"])'
kubectl get clusterrolebinding pss-viewer-binding -o json | jq -e '
 .roleRef.name=="pss-viewer-role" and any(.subjects[];.kind=="ServiceAccount" and .name=="pss-viewer" and .namespace=="api-security")'
sa=system:serviceaccount:api-security:pss-viewer
kubectl auth can-i get namespace/api-security --as="$sa"
[[ "$(kubectl auth can-i get namespace/default --as="$sa")" == no ]]
