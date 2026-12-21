#!/bin/bash
set -euo pipefail
kubectl -n default get role pod-reader -o json | jq -e '
  (.rules|length)==1 and (.rules[0] | .apiGroups==[""] and .resources==["pods"] and (.verbs|sort)==["get","list"] and (.resourceNames // [] | length)==0)'
kubectl -n default get rolebinding read-pods -o json | jq -e '
  .roleRef.kind=="Role" and .roleRef.name=="pod-reader" and
  any(.subjects[];.kind=="ServiceAccount" and .name=="app-sa" and (.namespace // "default")=="default")'
