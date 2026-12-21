#!/bin/bash
set -e
[[ "$(kubectl get networkpolicy backend-ingress -n network-lab -o jsonpath='{.spec.ingress[0].from[0].podSelector.matchLabels.role}')" == "frontend" ]]
[[ "$(kubectl get networkpolicy backend-ingress -n network-lab -o jsonpath='{.spec.ingress[0].ports[0].protocol}')" == "TCP" ]]
[[ "$(kubectl get networkpolicy backend-ingress -n network-lab -o jsonpath='{.spec.ingress[0].ports[0].port}')" == "80" ]]
[[ -z "$(kubectl get networkpolicy backend-ingress -n network-lab -o jsonpath='{.spec.ingress[1]}')" ]]
[[ -z "$(kubectl get networkpolicy backend-ingress -n network-lab -o jsonpath='{.spec.ingress[0].from[1]}')" ]]
[[ -z "$(kubectl get networkpolicy backend-ingress -n network-lab -o jsonpath='{.spec.ingress[0].ports[1]}')" ]]
