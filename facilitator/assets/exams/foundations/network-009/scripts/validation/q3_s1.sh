#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=3
source /tmp/exam-assets/scripts/shared/check.sh
probe a 198.51.100.1:8080 checkout-ok
./lab r iptables -t nat -S POSTROUTING | grep -F -- '-s 198.51.100.10/32' | grep -F -- '-d 10.20.0.20/32' | grep -F -- '--dport 80' | grep -F -- '--ctstate DNAT -j SNAT --to-source 10.20.0.1'
./lab r conntrack -L -p tcp | grep -E 'src=198[.]51[.]100[.]10 dst=198[.]51[.]100[.]1 .*dport=8080 .*src=10[.]20[.]0[.]20 dst=10[.]20[.]0[.]1 sport=80 '
rc=0
./lab a curl -s -m 1 http://198.51.100.1:8081/ || rc=$?
[[ $rc == 7 ]]
