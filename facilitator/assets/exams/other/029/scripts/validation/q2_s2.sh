#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n packets "$@"; }
read -r node addr port ip </tmp/exam/path.txt
[[ "$addr" =~ ^[0-9.]+$ && "$port" =~ ^[0-9]+$ ]]
ssh -o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null candidate@k8s-api-server wget -qO- -T 4 "http://$addr:$port/" | grep -i nginx
