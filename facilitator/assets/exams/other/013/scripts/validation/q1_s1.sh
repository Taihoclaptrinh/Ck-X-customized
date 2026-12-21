#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n ops "$@"; }
k get sa triage -o json | jq -e '.metadata.name=="triage"'
can() { kubectl auth can-i --as=system:serviceaccount:ops:triage --as-group=system:serviceaccounts --as-group=system:serviceaccounts:ops --as-group=system:authenticated -n live "$@"; }
can get pods
can list pods
can watch pods
can get pods --subresource=log
kubectl -n live get rolebinding triage -o json | jq -e '.roleRef.kind=="Role" and .roleRef.name=="triage" and any(.subjects[]; .namespace=="ops" and .name=="triage" and .kind=="ServiceAccount")'
