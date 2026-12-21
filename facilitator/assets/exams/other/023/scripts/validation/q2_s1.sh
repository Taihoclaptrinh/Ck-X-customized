#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n plumbing "$@"; }
k get cm network -o json | jq -e --arg p "$(jq -r '.plugins[0].type' /tmp/exam/cni.json)" --arg c "$(jq -r .cidr /tmp/exam/node.json)" '.data.plugin==$p and .data.cidr==$c'
