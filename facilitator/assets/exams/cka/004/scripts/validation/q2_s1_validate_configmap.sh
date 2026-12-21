#!/bin/bash
set -e
[[ "$(kubectl get configmap app-settings -n config-lab -o jsonpath='{.data.APP_MODE}')" == "production" ]]
