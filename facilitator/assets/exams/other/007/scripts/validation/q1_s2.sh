#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n orders "$@"; }
k logs deployment/read -c read --since=45s --tail=100 | awk '/orders.app.*"level":"INFO".*cart-42/{a=1} /orders.app.*"level":"ERROR".*cart-42/{b=1} END{exit !(a&&b)}'
