#!/bin/bash
set -euo pipefail
kubectl -n secrets-management get pod env-app -o json |
  jq -e '.spec.containers[0].env |
         any(.[]; .name=="DB_USER" and .valueFrom.secretKeyRef.name=="db-creds" and .valueFrom.secretKeyRef.key=="username") and
         any(.[]; .name=="DB_PASS" and .valueFrom.secretKeyRef.name=="db-creds" and .valueFrom.secretKeyRef.key=="password")' >/dev/null
expected=$(kubectl -n secrets-management get secret db-creds -o jsonpath='{.data.password}')
test -n "$expected"
actual=$(kubectl -n secrets-management exec env-app -- sh -c 'test "$DB_USER" = admin && printf %s "$DB_PASS" | base64')
test "$actual" = "$expected"
echo "✅ Pod uses the current Secret values"
