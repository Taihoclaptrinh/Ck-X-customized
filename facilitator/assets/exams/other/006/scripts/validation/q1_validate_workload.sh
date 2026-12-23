#!/bin/bash
set -euo pipefail
ns=$(kubectl get namespace upgrade-lab -o json)
uid=$(jq -er '.metadata.uid' <<<"$ns")
rev=$(jq -er '.metadata.labels["istio.io/rev"]' <<<"$ns")
proof="$(dirname "$0")/.catalog-1-32"

# Q2 rolls the same namespace back. Only reuse evidence from its own Q1.
if [[ $rev == 1-31 ]]; then
  test -f "$proof" && grep -Fxq "$uid" "$proof"
  exit $?
fi
test "$rev" = 1-32
kubectl -n upgrade-lab rollout status deployment/catalog --timeout=10s
kubectl -n upgrade-lab get pods -l app=catalog -o json | jq -e '
  any(.items[]; .metadata.deletionTimestamp == null and
    any(.status.conditions[]?; .type=="Ready" and .status=="True") and
    any(.spec.containers[]; .name=="istio-proxy") and
    ((.metadata.annotations["sidecar.istio.io/status"] // "{}" | fromjson).revision=="1-32"))'
printf '%s\n' "$uid" > "$proof"
