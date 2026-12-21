#!/bin/bash
set -euo pipefail
FIELDS=$(kubectl -n gateway-lab get virtualservice shop -o jsonpath='{.spec.gateways[0]} {.spec.http[0].route[0].destination.host} {.spec.http[0].route[0].destination.port.number}')
test "$FIELDS" = 'edge shop 80'
