#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=2
source /tmp/exam-assets/scripts/shared/check.sh
./lab ip -j -d link show br-lab | jq -e '.[0].linkinfo.info_kind=="bridge"'
for n in red blue; do
    if [[ $n == red ]]; then dev=vr; last=10; else dev=vb; last=20; fi
    ./lab "$n" ip -o addr show eth0 | grep -F " 10.44.0.$last/24 "
    idx=$(./lab "$n" ip -j link show eth0 | jq -r '.[0].link_index')
    ./lab ip -j -d link show "$dev" | jq -e --argjson idx "$idx" '.[0] | .ifindex==$idx and .master=="br-lab" and .linkinfo.info_kind=="veth"'
done
./lab red ping -c1 -W1 10.44.0.20
