#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=2
source /tmp/exam-assets/scripts/shared/check.sh
report src=198.51.100.10 dst=10.20.0.20
./lab r iptables -t nat -S PREROUTING | grep -E -- '-d 198[.]51[.]100[.]1/32 .*--dport 8080 -j DNAT --to-destination 10[.]20[.]0[.]20:80$'
./lab r iptables -t nat -nvL PREROUTING | awk '$3=="DNAT" && $1+0>0 {ok=1} END{exit !ok}'
