#!/bin/bash
source "$(dirname "$0")/../common.sh" || exit 1
rev=$(cat good-revision.txt)
[[ "$rev" =~ ^[1-9][0-9]*$ ]]
helm get values checkout -n shop --revision "$rev" -o json | jq -e '.banner=="checkout-v2" and .route=="stable"'
