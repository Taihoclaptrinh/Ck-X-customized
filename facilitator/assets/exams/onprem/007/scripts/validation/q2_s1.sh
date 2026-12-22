#!/bin/bash
ns=edge
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q2.txt controller "$(kubectl get ingressclass traefik -o jsonpath='{.spec.controller}')"
field q2.txt type "$(kubectl -n kube-system get svc traefik -o jsonpath='{.spec.type}')"
