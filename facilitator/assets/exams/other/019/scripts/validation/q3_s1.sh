#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n placement "$@"; }
k get deploy batch -o json | jq -e 'any(.spec.template.spec.topologySpreadConstraints[]; .topologyKey=="kubernetes.io/hostname" and .maxSkew==1 and .whenUnsatisfiable=="DoNotSchedule" and .labelSelector.matchLabels.app=="batch")'
k get deploy batch -o json | jq -e '(.spec.template.spec.affinity.podAntiAffinity.requiredDuringSchedulingIgnoredDuringExecution // [] | length)==0'
