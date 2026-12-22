#!/bin/bash
ns=drill
source /tmp/exam-assets/scripts/shared/lib.sh
prepare
k apply -f source.yaml
k wait --for=condition=Ready pod/source --timeout=210s
value="rev-$RANDOM-$RANDOM"
k exec source -- etcdctl put /orders/release "$value"
echo "$value" > /tmp/exam-assets/baseline
