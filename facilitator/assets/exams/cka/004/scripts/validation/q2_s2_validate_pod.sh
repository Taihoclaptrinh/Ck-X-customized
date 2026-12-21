#!/bin/bash
set -e
[[ "$(kubectl get pod config-reader -n config-lab -o jsonpath='{.spec.containers[0].env[?(@.name=="APP_MODE")].valueFrom.configMapKeyRef.name}')" == "app-settings" ]]
[[ "$(kubectl get pod config-reader -n config-lab -o jsonpath='{.status.phase}')" == "Running" ]]
