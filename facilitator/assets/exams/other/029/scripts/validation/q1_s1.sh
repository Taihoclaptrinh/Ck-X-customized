#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n packets "$@"; }
read -r node addr port ip </tmp/exam/path.txt
k get cm trace -o json | jq -e --arg p "$port" --arg ep "$ip:80" '.data.nodeport==$p and .data.endpoint==$ep'
