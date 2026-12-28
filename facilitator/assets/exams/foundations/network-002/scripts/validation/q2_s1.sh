#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=2
source /tmp/exam-assets/scripts/shared/check.sh
report neighbor=192.168.1.1 mac="$(cat gw.mac)" port=8080
