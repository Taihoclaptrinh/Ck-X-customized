#!/bin/bash
source "$(dirname "$0")/../common.sh" || exit 1
k get secret checkout-db -o json | jq -e '.data.password | length>0'
deploy checkout | jq -e 'any(.spec.template.spec.containers[0].env[]; .name=="DB_PASSWORD" and .valueFrom.secretKeyRef.name=="checkout-db" and .valueFrom.secretKeyRef.key=="password")'
