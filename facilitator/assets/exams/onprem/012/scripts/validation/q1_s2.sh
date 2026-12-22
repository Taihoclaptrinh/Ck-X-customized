#!/bin/bash
ns=checkout
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
field q1.txt ready 2
k get endpointslice -l kubernetes.io/service-name=checkout -o json | jq -e '[.items[].endpoints[]|select(.conditions.ready)|.addresses[]]|unique|length==2'
