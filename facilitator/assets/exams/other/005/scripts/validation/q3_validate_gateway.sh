#!/bin/bash
set -euo pipefail
test "$(kubectl -n gateway-api-lab get gateway edge -o jsonpath='{.spec.listeners[0].allowedRoutes.namespaces.from}')" = Same
