#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=1
source /tmp/exam-assets/scripts/shared/check.sh
report tcp=127.0.0.1 udp=192.168.1.20 echo=yes
