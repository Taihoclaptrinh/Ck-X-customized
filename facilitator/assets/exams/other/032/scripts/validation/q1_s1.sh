#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n transport "$@"; }
k get secret shop-tls -o json | jq -e '.type=="kubernetes.io/tls"'
k get secret shop-tls -o jsonpath='{.data.tls\.crt}' | base64 -d | openssl x509 -noout -ext subjectAltName | grep -F 'DNS:shop.test'
