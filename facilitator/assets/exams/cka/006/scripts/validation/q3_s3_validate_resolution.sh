#!/bin/bash
set -e
kubectl exec deployment/dns-client -n dns-debug -- nslookup api-svc.dns-debug.svc.cluster.local | grep -q 'Name:.*api-svc.dns-debug.svc.cluster.local'
