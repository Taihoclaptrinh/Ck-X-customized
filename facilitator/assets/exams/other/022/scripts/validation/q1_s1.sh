#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n owners "$@"; }
objects=$(k get deploy/old "rs/$(cat /tmp/exam/old)" --ignore-not-found -o name)
test -z "$objects"
