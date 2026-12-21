#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n placement "$@"; }
k rollout status deploy/web --timeout=8s
k get pods -l app=web -o json | jq -e '[.items[] | select(.metadata.deletionTimestamp==null and any(.status.conditions[];.type=="Ready" and .status=="True")) | .spec.nodeName] | group_by(.) | map(length) | sort == [1,2,2]'
nodes=$(kubectl get nodes -o json | jq '.items | map({key:.metadata.name,value:.metadata.labels["lab-zone"]})|from_entries')
k get pods -l app=web -o json | jq -e --argjson z "$nodes" '[.items[]|select(.metadata.deletionTimestamp==null)|$z[.spec.nodeName]]|group_by(.)|map(length)|sort==[2,3]'
