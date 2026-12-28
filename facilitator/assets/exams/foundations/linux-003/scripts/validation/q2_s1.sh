#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=2
source /tmp/exam-assets/scripts/shared/check.sh
read -r fd inode <old
report fd="$fd" inode="$inode" bytes=8388608
