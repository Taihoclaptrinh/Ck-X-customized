#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
cd /tmp/exam
app=$(kubectl -n argocd get application checkout -o json)
jq -e --arg url 'git://source.shop.svc.cluster.local:9418/shop.git' '.spec | .project=="checkout" and .destination.namespace=="shop" and (.source | .repoURL==$url and .targetRevision=="main" and .path=="web" and .helm.valueFiles==["prod.yaml"])' <<< "$app"
jq -e --arg rev "$(git -C repo rev-parse main)" '.status|.sync.status=="Synced" and .health.status=="Healthy" and .sync.revision==$rev' <<< "$app"
k get deploy checkout -o json | jq -e 'any(.spec.template.spec.containers[].env[];.name=="STAGE" and .value=="prod") and .status.readyReplicas==.spec.replicas'
parent=$(git -C repo rev-parse HEAD^)
git -C repo log -1 --format=%B | grep -F "This reverts commit $parent"
git -C repo diff --exit-code HEAD^^ HEAD -- web/prod.yaml
git -C repo show HEAD^:web/prod.yaml | grep -Eq '^replicas: +3$'
k get deploy checkout -o json | jq -e '.status.readyReplicas==2'
helm list -n shop --all -o json | jq -e 'all(.[];.name!="checkout")'
