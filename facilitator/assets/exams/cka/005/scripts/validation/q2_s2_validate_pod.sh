#!/bin/bash
set -e
NODE=$(kubectl get pod batch-runner -n taint-lab -o jsonpath='{.spec.nodeName}')
[[ -n "$NODE" && "$(kubectl get node "$NODE" -o jsonpath='{.metadata.labels.practice-taint}')" == "target" ]]
[[ "$(kubectl get pod batch-runner -n taint-lab -o jsonpath='{.status.phase}')" == "Running" ]]
