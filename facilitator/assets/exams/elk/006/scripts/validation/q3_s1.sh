#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
./api GET /_alias/audit | jq -e '.["audit-000002"].aliases.audit.is_write_index and (.["audit-000001"].aliases.audit.is_write_index==false)'
./api GET /audit-000001/_doc/1 | jq -e '._source.phase=="before"'
./api GET /audit-000002/_doc/2 | jq -e '._source.phase=="after"'
