#!/bin/bash
set -e
[[ "$(kubectl get deployment affinity-app -n affinity-lab -o jsonpath='{.status.availableReplicas}')" == "2" ]]
for POD in $(kubectl get pods -n affinity-lab -l app=affinity-app -o name); do NODE=$(kubectl get "$POD" -n affinity-lab -o jsonpath='{.spec.nodeName}'); [[ "$(kubectl get node "$NODE" -o jsonpath='{.metadata.labels.practice-zone}')" == "blue" ]]; done
