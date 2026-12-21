#!/bin/bash
set -euo pipefail
cd /tmp/exam/repo
# Transfer commits to the disposable read-only remote without exposing a push port.
git bundle create ../main.bundle main
kubectl -n shop exec -i source -- sh -ec 'cat >/tmp/main.bundle; git -C /tmp/repos/shop.git fetch /tmp/main.bundle main:refs/heads/main' < ../main.bundle
if kubectl -n argocd get application checkout >/dev/null 2>&1; then
  kubectl -n argocd annotate application checkout argocd.argoproj.io/refresh=hard --overwrite
fi
