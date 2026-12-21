#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n pki "$@"; }
k get certificate api -o json | jq -e '.spec | .issuerRef.name=="sandbox" and .secretName=="api-tls" and (.dnsNames|index("api.pki.svc")!=null) and (.duration|startswith("72h")) and (.renewBefore|startswith("24h"))'
