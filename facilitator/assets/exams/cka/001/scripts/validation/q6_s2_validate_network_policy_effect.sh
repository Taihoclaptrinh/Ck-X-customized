#!/bin/bash
set -euo pipefail
kubectl -n networking get pods frontend db >/dev/null
kubectl -n networking get networkpolicy db-policy -o json | jq -e '
  .spec | .podSelector=={"matchLabels":{"role":"db"}} and .policyTypes==["Ingress"] and
  (.ingress|length)==1 and (.ingress[0] |
    .from==[{"podSelector":{"matchLabels":{"role":"frontend"}}}] and
    (.ports|length)==1 and .ports[0].port==3306 and .ports[0].protocol=="TCP" and .ports[0].endPort==null)'
