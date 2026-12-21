#!/bin/bash
set -euo pipefail
WEIGHTS=$(kubectl -n routing-lab get virtualservice reviews -o jsonpath='{range .spec.http[*].route[*]}{.destination.subset}:{.weight} {end}' | xargs)
test "$WEIGHTS" = 'v1:80 v2:20'
