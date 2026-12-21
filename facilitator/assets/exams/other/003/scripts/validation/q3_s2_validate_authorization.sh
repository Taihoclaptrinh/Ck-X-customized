#!/bin/bash
set -euo pipefail
test "$(kubectl -n security-lab get authorizationpolicies --no-headers | wc -l)" -eq 1
FIELDS=$(kubectl -n security-lab get authorizationpolicy api-access -o jsonpath='{.spec.selector.matchLabels.app} {.spec.action} {range .spec.rules[*].from[*].source.principals[*]}{.} {end}{range .spec.rules[*].to[*].operation.methods[*]}{.} {end}' | xargs)
test "$FIELDS" = 'api ALLOW cluster.local/ns/security-lab/sa/client GET'
kubectl -n security-lab exec deployment/client -- curl -fsS http://api:5678/ >/dev/null
STATUS=$(kubectl -n security-lab exec deployment/stranger -- curl -sS -o /dev/null -w '%{http_code}' http://api:5678/)
test "$STATUS" = 403
