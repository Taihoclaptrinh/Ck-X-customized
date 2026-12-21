#!/bin/bash
set -e
[[ "$(kubectl get networkpolicy backend-ingress -n network-lab -o jsonpath='{.spec.podSelector.matchLabels.role}')" == "backend" ]]
[[ "$(kubectl get networkpolicy backend-ingress -n network-lab -o jsonpath='{.spec.policyTypes[0]}')" == "Ingress" ]]
