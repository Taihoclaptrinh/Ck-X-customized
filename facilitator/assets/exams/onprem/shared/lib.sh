#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n "$ns" "$@"; }
agent_nodes() {
    local nodes
    for attempt in {1..60}; do
        nodes=$(kubectl get nodes -o json | jq -r '.items[] |
          select(any(.status.conditions[]; .type=="Ready" and .status=="True")) |
          .metadata.name | select(test("-agent-[0-9]+$"))' | sort)
        if [[ $(wc -l <<<"$nodes") == 2 ]]; then
            echo "$nodes"
            return
        fi
        sleep 2
    done
    echo 'Expected two Ready k3d agents' >&2
    return 1
}
prepare() {
    mkdir -p /tmp/exam
    cd /tmp/exam
    cp -R /tmp/exam-assets/scripts/starter/. .
    if [[ $ns != default ]]; then
        kubectl create ns "$ns" --dry-run=client -o yaml | kubectl apply -f -
    fi
}
# Reports are data. Never source a student's shell input.
field() {
    local value
    value=$(awk -F= -v key="$2" '$1==key {n++; print substr($0,length(key)+2)} END {exit n!=1}' "$1")
    [[ -n $value && $value == "$3" ]]
}
ready() {
    k get deploy "$1" -o json | jq -e --argjson count "$2" '
      .metadata.generation == .status.observedGeneration and
      .spec.replicas == $count and .status.updatedReplicas == $count and
      .status.readyReplicas == $count and .status.replicas == $count'
}
