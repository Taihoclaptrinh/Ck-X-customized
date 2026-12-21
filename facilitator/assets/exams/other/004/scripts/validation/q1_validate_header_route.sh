#!/bin/bash
set -euo pipefail
ROUTES=$(kubectl -n traffic-lab get virtualservice reviews -o jsonpath='{range .spec.http[*]}{.match[0].headers.end-user.exact}:{.route[0].destination.subset} {end}' | xargs)
test "$ROUTES" = 'qa:v2 :v1'
