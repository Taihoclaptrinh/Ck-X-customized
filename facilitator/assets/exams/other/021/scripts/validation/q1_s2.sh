#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n control "$@"; }
rs=$(k get cm tree -o jsonpath='{.data.owner}')
uid=$(k get cm tree -o jsonpath='{.data.child}')
k get rs "$rs" -o json | jq -e 'any(.metadata.ownerReferences[];.name=="cart" and .controller)'
k get pods -l app=cart -o json | jq -e --arg rs "$rs" --arg uid "$uid" 'any(.items[];.metadata.uid==$uid and any(.metadata.ownerReferences[];.name==$rs and .controller))'
