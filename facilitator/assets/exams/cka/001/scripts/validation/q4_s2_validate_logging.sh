#!/bin/bash
set -euo pipefail
lines=$(kubectl -n monitoring exec logger -c busybox -- tail -n 6 /var/log/app.log)
logs=$(kubectl -n monitoring logs logger -c fluentd --since=45s --tail=50)
# Compare the actual messages, allowing time for the latest write to reach Fluentd.
matches=0
while IFS= read -r line; do
  if [[ "$line" == *"Application log entry"* && "$logs" == *"$line"* ]]; then
    matches=$((matches + 1))
  fi
done < <(sort -u <<< "$lines")
[[ $matches -ge 2 ]]
