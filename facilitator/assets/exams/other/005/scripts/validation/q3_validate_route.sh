#!/bin/bash
set -euo pipefail
test "$(kubectl -n gateway-api-lab get httproute shop -o jsonpath='{.spec.hostnames[0]}')" = shop.example.test
PARENT=$(kubectl -n gateway-api-lab get httproute shop -o jsonpath='{.spec.parentRefs[0].name}')
SERVICE=$(kubectl -n gateway-api-lab get httproute shop -o jsonpath='{.spec.rules[0].backendRefs[0].name}')
PORT=$(kubectl -n gateway-api-lab get httproute shop -o jsonpath='{.spec.rules[0].backendRefs[0].port}')
NAMESPACE=$(kubectl -n gateway-api-lab get httproute shop -o jsonpath='{.spec.rules[0].backendRefs[0].namespace}')
test "$PARENT $SERVICE $PORT $NAMESPACE" = 'edge shop 5678 backend-lab'
