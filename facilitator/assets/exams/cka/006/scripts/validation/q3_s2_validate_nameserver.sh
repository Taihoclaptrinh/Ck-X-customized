#!/bin/bash
set -e
[[ -z "$(kubectl get deployment dns-client -n dns-debug -o jsonpath='{.spec.template.spec.dnsConfig.nameservers[0]}')" ]]
