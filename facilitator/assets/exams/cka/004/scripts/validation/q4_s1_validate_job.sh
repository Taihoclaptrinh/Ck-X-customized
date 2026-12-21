#!/bin/bash
set -e
[[ "$(kubectl get job hello-job -n batch-lab -o jsonpath='{.status.succeeded}')" == "1" ]]
