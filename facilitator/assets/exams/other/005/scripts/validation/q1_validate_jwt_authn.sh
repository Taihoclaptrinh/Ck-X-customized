#!/bin/bash
set -euo pipefail
FIELDS=$(kubectl -n istio-system get requestauthentication admin-jwt -o jsonpath='{.spec.selector.matchLabels.istio} {.spec.jwtRules[0].issuer} {.spec.jwtRules[0].jwksUri}')
test "$FIELDS" = 'ingressgateway https://auth.example.test https://auth.example.test/keys.json'
