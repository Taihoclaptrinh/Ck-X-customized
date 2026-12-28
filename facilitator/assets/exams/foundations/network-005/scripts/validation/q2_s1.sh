#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=2
source /tmp/exam-assets/scripts/shared/check.sh
./lab a grep -Fxq '127.0.0.1 localhost' /etc/hosts
if ./lab a grep -q api.shop.test /etc/hosts; then exit 1; fi
./lab a grep -Fxq 'nameserver 192.168.1.53' /etc/resolv.conf
./lab a getent ahostsv4 api.shop.test | grep -q '^192.168.1.20 '
probe a api.shop.test:8080 checkout-ok
