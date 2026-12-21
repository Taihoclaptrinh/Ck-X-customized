#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n argocd "$@"; }
k get appproject storefront -o json | jq -e ' .spec | (.clusterResourceWhitelist // [] | length)==0 and ([.namespaceResourceWhitelist[]|.group+"/"+.kind]|sort)==["/Service","apps/Deployment"]'
