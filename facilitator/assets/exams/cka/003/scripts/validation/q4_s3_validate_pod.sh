#!/bin/bash
set -e
[[ "$(kubectl get pod queue-worker -n scheduling-debug -o jsonpath='{.status.phase}')" == "Running" ]]
