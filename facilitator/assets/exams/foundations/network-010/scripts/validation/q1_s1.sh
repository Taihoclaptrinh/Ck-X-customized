#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=1
source /tmp/exam-assets/scripts/shared/check.sh
for n in red blue; do
    ./lab "$n" ip -j link show lo | jq -e '.[0].flags|index("UP")!=null'
done
[[ $(./lab red readlink /proc/self/ns/net) != "$(./lab blue readlink /proc/self/ns/net)" ]]
