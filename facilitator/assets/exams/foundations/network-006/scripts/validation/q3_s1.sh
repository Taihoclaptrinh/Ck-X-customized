#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=3
source /tmp/exam-assets/scripts/shared/check.sh
awk 'NF!=6 || $2!="shop.test" || $3!="GET" || $4!="/health" || $5!=200 || $6!=200 {bad=1}
{a[NR]=$1} END {exit !(NR==4 && !bad && a[1]==a[2] && a[2]!=a[3] && a[3]!=a[4])}' reuse.txt
while IFS= read -r row; do grep -Fxq -- "$row" access.txt; done < reuse.txt
