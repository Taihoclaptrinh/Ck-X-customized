#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl create ns shop --dry-run=client -o yaml | kubectl apply -f -
kubectl -n argocd apply --server-side -f https://raw.githubusercontent.com/argoproj/argo-cd/v3.6.7/manifests/core-install.yaml
kubectl -n argocd rollout status statefulset/argocd-application-controller --timeout=240s
kubectl -n argocd apply -f - <<'YAML'
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata: {name: storefront}
spec:
  sourceRepos: [https://github.com/argoproj/argocd-example-apps.git]
  destinations:
  - {namespace: wrong, server: https://kubernetes.default.svc}
  namespaceResourceWhitelist:
  - {group: apps, kind: Deployment}
YAML
cat >/tmp/exam/cart.yaml <<'EOF'
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata: {name: cart}
spec:
  project: storefront
  source:
    repoURL: https://github.com/argoproj/argocd-example-apps.git
    targetRevision: 8088f4c0d970abb09e250248cc97e35623447cb5
    path: missing
    kustomize:
      images: ["gcr.io/google-samples/gb-frontend=nginx:1.27-alpine"]
  destination: {namespace: shop, server: https://kubernetes.default.svc}
  syncPolicy:
    automated: {prune: false, selfHeal: false}
EOF
