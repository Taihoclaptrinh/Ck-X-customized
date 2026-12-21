#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns ops --dry-run=client -o yaml | kubectl apply -f -
for ns in live stage; do
  kubectl create ns "$ns" --dry-run=client -o yaml | kubectl apply -f -
done
for sa in triage pipeline reader; do kubectl -n ops create sa "$sa"; done
kubectl -n live create configmap public-settings --from-literal=color=blue
kubectl -n live create configmap internal-settings --from-literal=color=red
kubectl -n live create role legacy --verb=get,list --resource=configmaps
kubectl -n live create rolebinding old-reader --role=legacy --serviceaccount=ops:reader
