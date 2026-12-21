#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n plumbing "$@"; }
k get cm runtime -o json | jq -e --arg id "$(jq -r .id /tmp/exam/sandbox.json)" '.data.engine=="containerd" and .data.sandbox==$id and ($id|length)>12'
