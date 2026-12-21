#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n transport "$@"; }
k get ingress shop -o json | jq -e '.spec.ingressClassName=="traefik" and any(.spec.tls[];.secretName=="shop-tls") and any(.spec.rules[];.host=="shop.test" and any(.http.paths[];.backend.service.name=="shop" and .backend.service.port.number==80))'
