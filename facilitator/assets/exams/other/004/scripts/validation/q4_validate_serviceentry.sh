#!/bin/bash
set -euo pipefail
test "$(kubectl -n egress-lab get serviceentry partner-catalog -o jsonpath='{.spec.hosts[0]}')" = catalog.partner.example
test "$(kubectl -n egress-lab get sidecar default -o jsonpath='{.spec.outboundTrafficPolicy.mode}')" = REGISTRY_ONLY
