#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n pki "$@"; }
k wait certificate/api --for=condition=Ready --timeout=5s
k get secret api-tls -o json | jq -e '.type=="kubernetes.io/tls" and (.data["tls.crt"]|length>0) and (.data["tls.key"]|length>0)'
