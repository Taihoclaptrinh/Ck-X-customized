#!/bin/bash
set -e
[[ "$(kubectl get deployment frontend -n release-lab -o jsonpath='{.spec.strategy.rollingUpdate.maxUnavailable}')" == "0" ]]
[[ "$(kubectl get deployment frontend -n release-lab -o jsonpath='{.spec.strategy.rollingUpdate.maxSurge}')" == "1" ]]
[[ "$(kubectl get deployment frontend -n release-lab -o jsonpath='{.status.availableReplicas}')" == "3" ]]
