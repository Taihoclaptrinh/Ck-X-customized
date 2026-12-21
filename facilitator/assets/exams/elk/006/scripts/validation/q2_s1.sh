#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
k() { kubectl -n logs "$@"; }
cd /tmp/exam
./api GET /_index_template/audit | jq -e '.index_templates[0].index_template | (.index_patterns|index("audit-*")!=null) and (.template.settings.index | .number_of_replicas=="0" and .lifecycle.name=="keep-7d" and .lifecycle.rollover_alias=="audit")'
./api GET /audit-000001/_ilm/explain | jq -e '.indices["audit-000001"]|.managed and .policy=="keep-7d"'
./api GET /audit-000001/_alias/audit | jq -e '.["audit-000001"].aliases.audit!=null'
