#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n orders "$@"; }
k logs deployment/sink -c sink --since=45s --tail=100 | awk '/orders.app.*ERROR.*cart-42/{a=1} /orders.app.*INFO/{b=1} END{exit !a||b}'
