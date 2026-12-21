#!/bin/bash
source "$(dirname "$0")/../common.sh" || exit 1
ready checkout 2
k get cm checkout -o json | jq -e '.data["index.html"]=="checkout-v2"'
for pod in $(k get pod -l app=checkout,track=stable --field-selector=status.phase=Running -o name); do
  test "$(k exec "$pod" -- cat /usr/share/nginx/html/index.html)" = checkout-v2
done
