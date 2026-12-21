#!/bin/bash
set -euo pipefail
kubectl -n default create -f /etc/kubernetes/manifests/static-web.yaml --dry-run=client -o json | jq -e '.apiVersion=="v1" and .kind=="Pod" and .metadata.name=="static-web" and (.metadata.namespace // "default")=="default"'
