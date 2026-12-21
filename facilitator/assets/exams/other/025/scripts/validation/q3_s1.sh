#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n pressure "$@"; }
k get cm node-event -o json | jq -e '.data["condition"]=="DiskPressure" and .data["reason"]=="Evicted"'
