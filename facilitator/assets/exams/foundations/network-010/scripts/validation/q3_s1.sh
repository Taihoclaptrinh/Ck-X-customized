#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=3
source /tmp/exam-assets/scripts/shared/check.sh
cmp .session .outage
probe red 127.0.0.1:8080 red
probe red 10.44.0.20:8080 blue
probe blue 10.44.0.10:8080 red
