#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
mkdir -p /tmp/exam
cd /tmp/exam
kubectl create namespace shop --dry-run=client -o yaml | kubectl apply -f -
cp -R /tmp/exam-assets/scripts/starter/. .
cp -R /tmp/exam-assets/scripts/shared/web .
kubectl create ns argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl -n argocd apply --server-side -f https://raw.githubusercontent.com/argoproj/argo-cd/v3.6.7/manifests/core-install.yaml
k apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: source, labels: {app: source}}
spec:
  containers:
  - name: git
    image: buildpack-deps:bookworm-scm
    command: [sh, -ec]
    args:
    - |
      git init --bare -b main /tmp/repos/shop.git
      exec git daemon --reuseaddr --export-all --base-path=/tmp/repos /tmp/repos
    readinessProbe:
      tcpSocket: {port: 9418}
---
apiVersion: v1
kind: Service
metadata: {name: source}
spec:
  selector: {app: source}
  ports: [{port: 9418}]
YAML
kubectl -n argocd apply -f - <<'YAML'
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata: {name: checkout}
spec:
  sourceRepos: [git://source.shop.svc.cluster.local:9418/shop.git]
  destinations:
  - {namespace: shop, server: https://kubernetes.default.svc}
  namespaceResourceWhitelist:
  - {group: apps, kind: Deployment}
  - {group: "", kind: Service}
YAML
mkdir -p repo
mv web repo/
printf 'stage: prod\nreplicas: 2\n' > repo/web/prod.yaml
git init -b main repo
git -C repo config user.name "CK-X Lab"
git -C repo config user.email lab@example.invalid
git -C repo add web
git -C repo commit -m 'Deploy checkout baseline'
k wait --for=condition=Ready pod/source --timeout=240s
chmod +x publish.sh
./publish.sh
kubectl -n argocd rollout status deploy/argocd-repo-server --timeout=240s
kubectl -n argocd rollout status statefulset/argocd-application-controller --timeout=240s
