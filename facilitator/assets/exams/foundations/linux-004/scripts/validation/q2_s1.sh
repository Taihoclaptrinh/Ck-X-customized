#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
Q=2
source /tmp/exam-assets/scripts/shared/check.sh
agent() { ./lab setpriv --reuid=2101 --regid=2101 --clear-groups "$@"; }
[[ $(agent cat conf/app.ini) == checkout ]]
! agent ls conf >/dev/null 2>&1 || exit 1
! agent test -w conf || exit 1
! agent test -w conf/app.ini || exit 1
! ./lab setpriv --reuid=2104 --regid=2104 --clear-groups test -r conf/app.ini || exit 1
for path in conf conf/app.ini; do
    [[ $(stat -c %u "$path") == 0 ]]
    getfacl -n "$path" | grep -qx 'group::---'
    getfacl -n "$path" | grep -qx 'other::---'
done
