#!/bin/bash
set -euo pipefail
kubectl -n secrets-management get secret db-creds -o json |
  jq -e '(.data.username | @base64d) == "admin" and
         (.data.password | @base64d | test("^[0-9a-f]{32}\\z"))' >/dev/null
echo "✅ Secret exists with correct data"
