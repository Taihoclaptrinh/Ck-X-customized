#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n pki "$@"; }
k get secret api-tls -o jsonpath='{.data.tls\.crt}' | base64 -d | openssl x509 -noout -ext subjectAltName | tr ',' '\n' | sed 's/^ *//' | awk '/^DNS:api\.pki\.svc$/{a=1} /^DNS:api\.pki\.svc\.cluster\.local$/{b=1} END{exit !(a&&b)}'
