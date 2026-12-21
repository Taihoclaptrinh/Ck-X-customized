#!/bin/bash
set -euo pipefail
kubectl -n storage get pvc data-pvc -o json | jq -e '.spec | .storageClassName=="fast-storage" and .accessModes==["ReadWriteOnce"] and .resources.requests.storage=="1Gi"'
