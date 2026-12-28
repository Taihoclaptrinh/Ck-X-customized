#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=3
source /tmp/exam-assets/scripts/shared/check.sh
[[ $(stat -c %g:%a shared) == 2200:2770 ]]
[[ $(stat -c %u:%g:%a shared/order) == 2102:2200:660 ]]
grep -Fxq ok shared/order
./lab setpriv --reuid=2103 --regid=2200 --clear-groups test -w shared/order
! ./lab setpriv --reuid=2104 --regid=2104 --clear-groups test -r shared/order
