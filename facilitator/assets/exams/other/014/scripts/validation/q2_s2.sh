#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n sandbox "$@"; }
if msg=$(kubectl -n budget run over --image=nginx:1.27-alpine --dry-run=server --overrides='{"spec":{"containers":[{"name":"over","image":"nginx:1.27-alpine","resources":{"requests":{"cpu":"200m","memory":"64Mi"},"limits":{"cpu":"200m","memory":"64Mi"}}}]}}' 2>&1); then exit 1; fi
grep -Fi 'exceeded quota' <<< "$msg"
