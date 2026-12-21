#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
./api GET /_ilm/policy/keep-7d | jq -e '.["keep-7d"].policy.phases | .hot.actions.rollover.max_primary_shard_size=="1gb" and .hot.actions.rollover.max_age=="1d" and .delete.min_age=="7d" and .delete.actions.delete!=null'
