#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
k get cm ship -o json | jq -er '.data["fluent.conf"]' | diff -B - fluent.conf
sed -n '/<filter checkout>/,/<\/filter>/p' fluent.conf > /tmp/exam/filter.check
grep -Eq '@type +grep' filter.check
grep -Eq 'key +level' filter.check
grep -Eq 'pattern +/\^ERROR\$/' filter.check
