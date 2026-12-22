#!/bin/bash
ns=edge
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
k get ingress orders -o json | jq -e '.spec | .ingressClassName=="traefik" and any(.rules[]; .host=="orders.lab.test" and any(.http.paths[]; .path=="/" and .pathType=="Prefix" and .backend.service.name=="api" and .backend.service.port.number==8080))'
