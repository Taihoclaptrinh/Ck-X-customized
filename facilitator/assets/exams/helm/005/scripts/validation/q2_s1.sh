#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
cd /tmp/exam
app=$(kubectl -n argocd get application checkout -o json)
jq -e --arg url 'git://source.shop.svc.cluster.local:9418/shop.git' '.spec | .project=="checkout" and .destination.namespace=="shop" and (.source | .repoURL==$url and .targetRevision=="main" and .path=="web" and .helm.valueFiles==["prod.yaml"])' <<< "$app"
jq -e --arg rev "$(git -C repo rev-parse main)" '.status|.sync.status=="Synced" and .health.status=="Healthy" and .sync.revision==$rev' <<< "$app"
k get deploy checkout -o json | jq -e 'any(.spec.template.spec.containers[].env[];.name=="STAGE" and .value=="prod") and .status.readyReplicas==.spec.replicas'
found=false
while read -r rev; do
  if git -C repo show "$rev:web/prod.yaml" | grep -Eq '^replicas: +3$'; then found=true; fi
done < <(jq -r '.status.history[].revision' <<< "$app")
"$found"
