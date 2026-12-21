#!/bin/bash
set -euo pipefail
kubectl -n gateway get httproute app-routes -o json | jq -e '
 .spec as $s | any($s.parentRefs[];.name=="main-gateway") and
 all(["app1","app2"][]; . as $app | any($s.rules[];
 any(.matches[];.path.type=="PathPrefix" and .path.value==("/"+$app)) and
 any(.backendRefs[];.name==($app+"-svc") and .port==8080)))'
