#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
mkdir -p /tmp/exam
cd /tmp/exam
kubectl create namespace logs --dry-run=client -o yaml | kubectl apply -f -
cp -R /tmp/exam-assets/scripts/starter/. .
/tmp/exam-assets/scripts/shared/elastic.sh
kubectl -n logs create cm beat --from-file=filebeat.yml --dry-run=client -o yaml | kubectl apply -f -
kubectl -n logs create deployment orders --image=busybox:1.36 -- sh -c 'while true; do echo "{\"service\":\"orders\",\"status\":503}"; sleep 5; done'
