#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=3
source /tmp/exam-assets/scripts/shared/check.sh
./lab r2 iptables -S OUTPUT | grep -F -- '-d 10.2.0.20/32' | grep -F -- '--icmp-type 3/4 -j ACCEPT'
./lab r2 iptables -S OUTPUT | grep -F -- '--icmp-type 3/4 -j DROP'
for n in r1 r2; do ./lab "$n" ip -j link show mid | jq -e '.[0].mtu==1400'; done
for n in a b; do ./lab "$n" ip -j link show eth0 | jq -e '.[0].mtu==1500'; done
[[ $(./lab a bash get health) == ready ]]
for i in 1 2 3; do
    ./lab a bash get report | sha256sum -c <(sed s/report/-/ report.sha256)
done
probe r2 10.2.0.20:9090 local-only
blocked a 10.2.0.20:9090
