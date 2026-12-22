#!/bin/bash
ns=edge
source /tmp/exam-assets/scripts/shared/lib.sh
prepare
k create deployment api --image=nginx:1.27-alpine
k expose deployment api --port=8080 --target-port=8080 --selector=app=legacy
k run visitor --image=busybox:1.36 --command -- sleep 86400
k apply -f route.yaml
