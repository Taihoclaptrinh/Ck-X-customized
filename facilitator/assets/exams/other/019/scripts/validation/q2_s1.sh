#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n placement "$@"; }
k get deploy web -o json | jq -e 'any(.spec.template.spec.topologySpreadConstraints[]; .topologyKey=="lab-zone" and .maxSkew==1 and .whenUnsatisfiable=="DoNotSchedule" and .labelSelector.matchLabels.app=="web")'
k get deploy web -o json | jq -e 'any(.spec.template.spec.topologySpreadConstraints[]; .topologyKey=="kubernetes.io/hostname" and .maxSkew==1 and .whenUnsatisfiable=="DoNotSchedule" and .labelSelector.matchLabels.app=="web")'
