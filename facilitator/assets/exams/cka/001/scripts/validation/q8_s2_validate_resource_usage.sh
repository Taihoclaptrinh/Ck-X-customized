#!/bin/bash
set -euo pipefail
kubectl -n monitoring get pod resource-pod -o json | jq -e '
  .status.phase=="Running" and .status.containerStatuses[0].ready and .status.containerStatuses[0].restartCount==0'
