#!/bin/bash
set -e
[[ "$(kubectl get deployment dns-client -n dns-debug -o jsonpath='{.spec.template.spec.dnsPolicy}')" == "ClusterFirst" ]]
