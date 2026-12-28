#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
exec bash /tmp/exam-assets/scripts/shared/setup.sh
