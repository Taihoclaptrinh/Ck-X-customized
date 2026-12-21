#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n companions "$@"; }
k wait --for=condition=Ready pod/page --timeout=5s
k get pod page -o json | jq -e 'any(.spec.volumes[];.emptyDir!=null) and any(.spec.containers[];.name=="app" and any(.volumeMounts[];.mountPath=="/usr/share/nginx/html"))'
k exec page -c helper -- wget -qO- http://127.0.0.1/ | grep -Fx shop
