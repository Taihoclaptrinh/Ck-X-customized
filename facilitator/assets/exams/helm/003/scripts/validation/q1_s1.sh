#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
cd /tmp/exam
test -s web/charts/policy-0.2.0.tgz
grep -q 'file://../policy' web/Chart.lock
grep -q 'version: 0.2.0' web/Chart.lock
helm dependency list web | grep -E 'policy.*0.2.0.*ok'
