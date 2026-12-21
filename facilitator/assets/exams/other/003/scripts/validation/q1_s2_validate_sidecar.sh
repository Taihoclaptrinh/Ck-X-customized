#!/bin/bash
set -euo pipefail
POD=$(kubectl -n sidecar-lab get pods -l app=catalog -o jsonpath='{.items[0].metadata.name}')
kubectl -n sidecar-lab wait --for=condition=Ready "pod/${POD}" --timeout=10s >/dev/null
NAMES=$(kubectl -n sidecar-lab get pod "$POD" -o jsonpath='{.spec.containers[*].name}')
grep -qw istio-proxy <<<"$NAMES"
test "$(wc -w <<<"$NAMES")" -eq 2
