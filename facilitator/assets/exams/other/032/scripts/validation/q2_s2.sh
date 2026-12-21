#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n transport "$@"; }
k exec probe -- curl -fsS --max-time 6 --cacert /tmp/ca.crt --connect-to shop.test:443:traefik.kube-system.svc:443 https://shop.test/ | grep -i nginx
