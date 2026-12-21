#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n packets "$@"; }
chain=$(k get cm trace -o jsonpath='{.data.chain}')
[[ "$chain" =~ ^KUBE-SVC-[A-Z0-9]+$ ]]
grep -F -- "$chain" /tmp/exam/nat.txt
