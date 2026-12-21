#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns transport --dry-run=client -o yaml | kubectl apply -f -
kubectl -n transport create deploy shop --image=nginx:1.27-alpine --replicas=1
kubectl -n transport rollout status deploy/shop --timeout=180s
kubectl -n transport expose deploy shop --port=80
cd /tmp/exam
umask 077
openssl req -x509 -newkey rsa:2048 -nodes -days 7 -keyout ca.key -out ca.crt -subj /CN=CKX-Lab-CA -addext basicConstraints=critical,CA:TRUE
kubectl -n transport run probe --image=curlimages/curl:8.12.1 --restart=Never --command -- sleep 86400
kubectl -n transport wait --for=condition=Ready pod/probe --timeout=120s
kubectl -n transport exec -i probe -- sh -c 'cat >/tmp/ca.crt' <ca.crt
cat >/tmp/exam/server.ext <<'DATA'
subjectAltName=DNS:shop.test
extendedKeyUsage=serverAuth
basicConstraints=CA:FALSE
DATA
