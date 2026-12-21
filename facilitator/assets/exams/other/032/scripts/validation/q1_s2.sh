#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n transport "$@"; }
k get secret shop-tls -o jsonpath='{.data.tls\.crt}' | base64 -d | openssl verify -purpose sslserver -verify_hostname shop.test -CAfile /tmp/exam/ca.crt
openssl verify -purpose sslserver -verify_hostname shop.test -CAfile /tmp/exam/ca.crt /tmp/exam/first.crt
openssl x509 -in /tmp/exam/first.crt -noout -serial | grep -iFx serial=65
test "$(k get cm trust -o jsonpath='{.data.host}')" = kubernetes.default.svc
k exec probe -- curl -sS --max-time 6 --cacert /var/run/secrets/kubernetes.io/serviceaccount/ca.crt https://kubernetes.default.svc/version -o /dev/null
