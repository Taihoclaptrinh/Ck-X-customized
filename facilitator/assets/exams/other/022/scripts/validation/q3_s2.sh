#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n owners "$@"; }
remaining=$(k get cm invoice --ignore-not-found -o name)
test -z "$remaining"
