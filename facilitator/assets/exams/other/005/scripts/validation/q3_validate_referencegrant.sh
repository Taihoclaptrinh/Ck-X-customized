#!/bin/bash
set -euo pipefail
FROM=$(kubectl -n backend-lab get referencegrant allow-shop-route -o jsonpath='{.spec.from[0].group} {.spec.from[0].kind} {.spec.from[0].namespace}')
TO=$(kubectl -n backend-lab get referencegrant allow-shop-route -o jsonpath='{.spec.to[0].group} {.spec.to[0].kind} {.spec.to[0].name}')
test "$FROM" = 'gateway.networking.k8s.io HTTPRoute gateway-api-lab'
test "$TO" = ' Service shop'
