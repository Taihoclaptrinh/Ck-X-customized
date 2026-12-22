#!/bin/bash
ns=checkout
source /tmp/exam-assets/scripts/shared/lib.sh
prepare
k create cm page --from-literal=index.html="checkout-$RANDOM-$RANDOM"
k run client --image=busybox:1.36 --command -- sleep 86400
k apply -f web.yaml
k expose deploy web --name=checkout --port=80 --target-port=80 --selector=app=old
k rollout status deploy/web --timeout=180s
k get deploy web -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}' > /tmp/exam-assets/good
k patch deploy web --type=json -p='[{"op":"replace","path":"/spec/template/spec/volumes/0/configMap/defaultMode","value":384}]'
k rollout status deploy/web --timeout=180s
k get deploy web -o json > incident.json
