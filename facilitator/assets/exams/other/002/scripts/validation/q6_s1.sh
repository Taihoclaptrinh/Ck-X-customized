#!/bin/bash
source "$(dirname "$0")/../common.sh" || exit 1
deploy checkout | jq -e '.spec.strategy.rollingUpdate | .maxUnavailable==0 and .maxSurge==1'
