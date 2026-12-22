#!/bin/bash
ns=edge
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
k get netpol -o json | jq -e '
  (.items|length)==2 and
  any(.items[]; .metadata.name=="isolate" and .spec.podSelector=={"matchLabels":{"app":"api"}} and (.spec.ingress // [])==[]) and
  any(.items[]; .metadata.name=="from-edge" and .spec.podSelector=={"matchLabels":{"app":"api"}} and
    .spec.ingress==[{"from":[{"namespaceSelector":{"matchLabels":{"kubernetes.io/metadata.name":"kube-system"}},"podSelector":{"matchLabels":{"app.kubernetes.io/name":"traefik"}}}],"ports":[{"protocol":"TCP","port":80}]}])'
