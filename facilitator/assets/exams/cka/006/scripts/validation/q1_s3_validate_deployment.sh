#!/bin/bash
set -e
[[ "$(kubectl get deployment web -n maintenance-lab -o jsonpath='{.status.availableReplicas}')" == "4" ]]
