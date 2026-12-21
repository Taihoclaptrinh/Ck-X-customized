#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n shop "$@"; }
cd /tmp/exam
helm lint web --strict -f fixed.yaml
testhook=$(helm template demo web -f fixed.yaml -s templates/smoke.yaml | tr -d '\"')
grep -q 'name: demo-smoke' <<< "$testhook"
grep -q 'helm.sh/hook: test' <<< "$testhook"
grep -q 'before-hook-creation' <<< "$testhook"
grep -q 'busybox:1.36' <<< "$testhook"
grep -q 'http://demo:80/' <<< "$testhook"
helm template demo web -f fixed.yaml | grep 'path: "/"'
