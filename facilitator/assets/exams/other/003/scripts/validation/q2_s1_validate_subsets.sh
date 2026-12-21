#!/bin/bash
set -euo pipefail
SUBSETS=$(kubectl -n routing-lab get destinationrule reviews -o jsonpath='{range .spec.subsets[*]}{.name}:{.labels.version} {end}' | xargs)
test "$SUBSETS" = 'v1:v1 v2:v2' || test "$SUBSETS" = 'v2:v2 v1:v1'
