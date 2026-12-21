#!/bin/bash
set -euo pipefail
POLICY=$(kubectl -n istio-system get authorizationpolicy admin-jwt-required -o jsonpath='{.spec.action} {.spec.rules[0].to[0].operation.hosts[0]} {.spec.rules[0].from[0].source.notRequestPrincipals[0]} {.spec.rules[1].when[0].key} {.spec.rules[1].when[0].notValues[0]}')
test "$POLICY" = 'DENY admin.example.test * request.auth.claims[role] admin'
