#!/bin/bash
set -e
[[ "$(kubectl get service store-svc -n service-debug -o jsonpath='{.spec.selector.app}')" == "store" ]]
