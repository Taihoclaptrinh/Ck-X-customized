#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=3
source /tmp/exam-assets/scripts/shared/check.sh
tls() { ./lab a curl -fsS -m 3 --resolve "$1.shop.test:443:192.168.1.20" --cacert ca.pem "https://$1.shop.test/"; }
[[ $(tls checkout) == checkout ]]
[[ $(tls admin) == admin ]]
rc=0
tls unknown 2>/dev/null || rc=$?
[[ $rc == 60 ]]
