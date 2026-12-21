#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n transport "$@"; }
k get secret shop-tls -o jsonpath='{.data.tls\.crt}' | base64 -d | openssl x509 -noout -serial | grep -iFx serial=66
openssl x509 -in /tmp/exam/first.crt -pubkey -noout >/tmp/exam/first.pub
k get secret shop-tls -o jsonpath='{.data.tls\.crt}' | base64 -d | openssl x509 -pubkey -noout > /tmp/exam/current.pub
! cmp -s /tmp/exam/first.pub /tmp/exam/current.pub
