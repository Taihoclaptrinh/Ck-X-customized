#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n placement "$@"; }
k get deploy cache -o json | jq -e 'any(.spec.template.spec.affinity.podAntiAffinity.requiredDuringSchedulingIgnoredDuringExecution[];.topologyKey=="kubernetes.io/hostname" and .labelSelector.matchLabels.app=="cache")'
