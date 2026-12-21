#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n owners "$@"; }
k get cm archive -o json | jq -e '.data=={"order":"712","status":"paid"}'
