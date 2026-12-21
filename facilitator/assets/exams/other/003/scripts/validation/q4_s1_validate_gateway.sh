#!/bin/bash
set -euo pipefail
FIELDS=$(kubectl -n gateway-lab get gateway edge -o jsonpath='{.spec.selector.istio} {.spec.servers[0].hosts[0]} {.spec.servers[0].port.number}')
test "$FIELDS" = 'ingressgateway shop.example.test 80'
