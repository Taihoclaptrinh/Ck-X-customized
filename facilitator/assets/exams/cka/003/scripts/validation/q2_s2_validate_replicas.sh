#!/bin/bash
set -e
[[ "$(kubectl get deployment catalog -n workload-debug -o jsonpath='{.status.availableReplicas}')" == "2" ]]
