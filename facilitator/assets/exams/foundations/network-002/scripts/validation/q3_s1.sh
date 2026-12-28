#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=3
source /tmp/exam-assets/scripts/shared/check.sh
./lab a ip -o addr show eth0 | grep -Fq ' 192.168.1.10/24 '
./lab a ip route show default | grep -q '^default via 192.168.1.1 dev eth0'
./lab a ip route get 192.168.1.20 | grep -q '^192.168.1.20 dev eth0 src 192.168.1.10'
probe a 192.168.1.20:8080 checkout-ok
mac=$(./lab b ip -j link show eth0 | jq -er '.[0].address')
./lab a ip neigh show 192.168.1.20 | grep -Fq "lladdr $mac "
