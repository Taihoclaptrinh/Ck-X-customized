#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=2
source /tmp/exam-assets/scripts/shared/check.sh
./lab r iptables -S FORWARD | grep -Fxq -- '-P FORWARD DROP'
./lab r iptables -S FORWARD | grep -qE 'ctstate .*ESTABLISHED.*-j ACCEPT'
probe a 10.10.2.20:8080 checkout-ok
