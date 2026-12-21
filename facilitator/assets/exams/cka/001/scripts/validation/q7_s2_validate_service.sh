#!/bin/bash
set -euo pipefail
kubectl -n default get svc web-service -o json | jq -e '
  .spec | .type=="NodePort" and .selector.app=="web-app" and
  any(.ports[];.protocol=="TCP" and .port==80 and .targetPort==80)'
kubectl -n default get endpointslice -l kubernetes.io/service-name=web-service -o json |
  jq -e 'any(.items[].endpoints[];.conditions.ready==true)'
