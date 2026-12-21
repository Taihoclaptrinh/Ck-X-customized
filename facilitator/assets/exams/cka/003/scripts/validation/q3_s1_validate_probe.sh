#!/bin/bash
set -e
[[ "$(kubectl get deployment health-check -n probe-debug -o jsonpath='{.spec.template.spec.containers[0].livenessProbe.httpGet.path}')" == "/" ]]
[[ "$(kubectl get deployment health-check -n probe-debug -o jsonpath='{.spec.template.spec.containers[0].livenessProbe.httpGet.port}')" == "80" ]]
