#!/bin/bash
set -e
[[ "$(kubectl get pod batch-runner -n taint-lab -o jsonpath='{.spec.tolerations[?(@.key=="practice")].effect}')" == "NoSchedule" ]]
[[ "$(kubectl get pod batch-runner -n taint-lab -o jsonpath='{.spec.tolerations[?(@.key=="practice")].value}')" == "reserved" ]]
[[ "$(kubectl get pod batch-runner -n taint-lab -o jsonpath='{.spec.tolerations[?(@.key=="practice")].operator}')" == "Equal" ]]
