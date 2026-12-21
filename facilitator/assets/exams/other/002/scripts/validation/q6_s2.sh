#!/bin/bash
source "$(dirname "$0")/../common.sh" || exit 1
deploy checkout | jq -e '.spec.template.spec.containers[0] | .readinessProbe.httpGet as $p | $p.path=="/" and ($p.port=="http" or $p.port==80) and .resources.requests=={"cpu":"25m","memory":"32Mi"} and .resources.limits=={"cpu":"200m","memory":"96Mi"}'
