#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n orders "$@"; }
k logs deployment/filter -c filter --since=45s --tail=100 | awk '/orders.app.*cart-42/ && /ERROR/{a=1} /orders.app.*INFO/{b=1} END{exit !a||b}'
