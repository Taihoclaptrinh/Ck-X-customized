#!/bin/bash
set -e
NODE=$(kubectl get pod queue-worker -n scheduling-debug -o jsonpath='{.spec.nodeName}')
[[ -n "$NODE" ]]
[[ "$(kubectl get node "$NODE" -o jsonpath='{.metadata.labels.practice-node}')" == "ready" ]]
