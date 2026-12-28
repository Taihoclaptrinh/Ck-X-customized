#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=1
source /tmp/exam-assets/scripts/shared/check.sh
report network=192.168.1.0/28 broadcast=192.168.1.15 via=192.168.1.1
