#!/bin/bash
set -euo pipefail
kubectl -n egress-lab get gateway partner-egress >/dev/null
GATEWAYS=$(kubectl -n egress-lab get virtualservice partner-catalog -o jsonpath='{.spec.gateways[*]}' | xargs)
test "$GATEWAYS" = 'mesh partner-egress' || test "$GATEWAYS" = 'partner-egress mesh'
HOST=$(kubectl -n egress-lab get virtualservice partner-catalog -o jsonpath='{.spec.http[0].route[0].destination.host}')
test "$HOST" = istio-egressgateway.istio-system.svc.cluster.local
