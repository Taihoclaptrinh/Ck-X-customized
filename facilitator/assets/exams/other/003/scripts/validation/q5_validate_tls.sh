#!/bin/bash
set -euo pipefail
FIELDS=$(kubectl -n gateway-lab get gateway edge -o jsonpath='{range .spec.servers[*]}{.port.number}:{.port.protocol}:{.tls.mode}:{.tls.credentialName}:{.hosts[0]} {end}')
grep -qw '443:HTTPS:SIMPLE:shop-cert:shop.example.test' <<<"$FIELDS"
