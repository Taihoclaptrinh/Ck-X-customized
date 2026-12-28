#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
cd /tmp/exam/repo
starter=/tmp/exam-assets/scripts/starter/repo
target=platform/argocd
test "$(git branch --show-current)" = main
git show "refs/heads/main:$target/kustomization.yaml" | cmp -s - "$starter/$target/kustomization.yaml"

# Only fields named in the question may change. Compare parsed objects, not JSON layout.
check_manifest() {
  git show "refs/heads/main:$1" | jq -se --slurpfile original "$starter/$1" \
    "length == 1 and .[0] == (\$original[0] | $2)"
}
