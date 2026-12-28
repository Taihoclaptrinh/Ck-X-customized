#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
cd /tmp/exam
if [[ -e repo ]]; then
  test -f repo/apps/argocd-self.json && test -f evidence.json && git -C repo rev-parse --verify main
  exit $?
fi
cp -R /tmp/exam-assets/scripts/starter/. .
cd repo
git init -b main
git config user.name "CK-X Lab"
git config user.email lab@example.invalid
git add apps platform
git commit -m 'Review the platform before rollout'
kubectl kustomize platform/argocd >/dev/null
