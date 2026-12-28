#!/bin/bash
set -euo pipefail
source /tmp/exam-assets/scripts/validation/common.sh
check_manifest apps/argocd-self.json '
  .spec.source.path="platform/argocd" |
  .spec.destination.namespace="argocd" |
  .spec.syncPolicy.syncOptions=["ServerSideApply=true"]'
