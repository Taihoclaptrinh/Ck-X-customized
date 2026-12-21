#!/bin/bash
set -euo pipefail
kubectl -n default create -f /etc/kubernetes/manifests/static-web.yaml --dry-run=client -o json | jq -e 'any(.spec.containers[];.image=="nginx:1.19" and any(.ports[];.containerPort==80))'
