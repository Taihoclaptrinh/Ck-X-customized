#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n orders "$@"; }
k get cm read -o json | jq -e '.data["fluent.conf"] | contains("/logs/events.log") and contains("pos_file")'
