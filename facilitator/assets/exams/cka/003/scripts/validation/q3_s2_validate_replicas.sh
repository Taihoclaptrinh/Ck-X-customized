#!/bin/bash
set -e
[[ "$(kubectl get deployment health-check -n probe-debug -o jsonpath='{.status.availableReplicas}')" == "1" ]]
