#!/bin/bash
set -e
[[ "$(kubectl get deployment catalog -n workload-debug -o jsonpath='{.spec.template.spec.containers[0].image}')" == "nginx:1.19" ]]
