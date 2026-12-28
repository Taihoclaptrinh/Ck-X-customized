#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=2
source /tmp/exam-assets/scripts/shared/check.sh
./lab b ss -lnt | grep -Fq '192.168.1.20:8080 '
probe a 192.168.1.20:8080 checkout-ok
./lab a python3 udp-client.py
