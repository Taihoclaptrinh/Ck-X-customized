#!/bin/bash
source "$(dirname "$0")/../common.sh" || exit 1
release checkout | jq -e '.config.existingSecret=="checkout-db" and ([.config,.manifest]|tostring|contains("demo-only")|not) and (.manifest|test("(?m)^kind: Secret[[:space:]]*$")|not)'
