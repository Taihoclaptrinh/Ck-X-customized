#!/bin/bash
ns=vault
source /tmp/exam-assets/scripts/shared/lib.sh
prepare
k apply -f ledger.yaml
k rollout status statefulset/ledger --timeout=180s
k wait --for=condition=Ready pod/ledger-0 --timeout=60s
printf 'order,%s,120
order,%s,275
' "$RANDOM" "$RANDOM" | k exec -i ledger-0 -- sh -c 'cat > /data/orders.csv'
k exec ledger-0 -- cat /data/orders.csv | sha256sum | cut -d' ' -f1 > /tmp/exam-assets/source.sha
