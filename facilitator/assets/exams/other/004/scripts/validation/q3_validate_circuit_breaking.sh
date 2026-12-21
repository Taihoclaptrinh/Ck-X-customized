#!/bin/bash
set -euo pipefail
VALUES=$(kubectl -n traffic-lab get destinationrule reviews -o jsonpath='{.spec.trafficPolicy.connectionPool.http.http1MaxPendingRequests} {.spec.trafficPolicy.outlierDetection.consecutive5xxErrors}')
test "$VALUES" = '10 3'
