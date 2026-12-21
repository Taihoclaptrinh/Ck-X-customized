#!/bin/bash
set -euo pipefail
test "$(kubectl get namespace upgrade-lab -o jsonpath='{.metadata.labels.istio\.io/rev}')" = 1-31
POD=$(kubectl -n upgrade-lab get pods -l app=catalog -o jsonpath='{.items[0].metadata.name}')
kubectl -n upgrade-lab wait --for=condition=Ready "pod/${POD}" --timeout=10s >/dev/null
kubectl -n upgrade-lab get pod "$POD" -o jsonpath='{.spec.containers[*].name}' | tr ' ' '\n' | grep -qx istio-proxy
