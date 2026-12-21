#!/bin/bash
set -e
[[ "$(kubectl get deployment frontend -n release-lab -o jsonpath='{.spec.template.spec.containers[0].image}')" == "nginx:1.20" ]]
[[ "$(kubectl get deployment frontend -n release-lab -o jsonpath='{.spec.replicas}')" == "3" ]]
