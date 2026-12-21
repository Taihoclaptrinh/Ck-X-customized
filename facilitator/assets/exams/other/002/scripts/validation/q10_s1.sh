#!/bin/bash
source "$(dirname "$0")/../common.sh" || exit 1
k get pod smoke -o json | jq -e '.status.phase=="Succeeded" and .spec.restartPolicy=="Never" and .spec.containers[0].image=="busybox:1.36" and (.spec.containers[0] | [.command,.args]|tostring|contains("wget") and contains("http://checkout") and contains("http://preview"))'
logs=$(k logs smoke)
grep -Fxq checkout-v2 <<< "$logs"
grep -Fxq checkout-v3 <<< "$logs"
