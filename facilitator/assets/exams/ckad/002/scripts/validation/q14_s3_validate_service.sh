#!/bin/bash
set -euo pipefail
kubectl -n init-containers get service myservice -o json | jq -e '.spec.selector.app=="myservice" and any(.spec.ports[];.port==80 and .targetPort==80)'
kubectl -n init-containers get deploy myservice -o json | jq -e '.spec.template.metadata.labels.app=="myservice" and .spec.template.spec.containers[0].image=="nginx" and .status.readyReplicas==1'
