#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n transport "$@"; }
pin=$(k get secret shop-tls -o jsonpath='{.data.tls\.crt}' | base64 -d | openssl x509 -pubkey -noout | openssl pkey -pubin -outform DER | openssl dgst -sha256 -binary | openssl base64 -A)
k exec probe -- curl -fsS --pinnedpubkey "sha256//$pin" --max-time 6 --cacert /tmp/ca.crt --connect-to shop.test:443:traefik.kube-system.svc:443 https://shop.test/ | grep -i nginx
