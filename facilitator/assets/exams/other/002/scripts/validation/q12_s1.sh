#!/bin/bash
source "$(dirname "$0")/../common.sh" || exit 1
rev=$(cat good-revision.txt)
history | jq -e --arg rev "$rev" 'last | .status=="deployed" and .description==("Rollback to "+$rev)'
release checkout | jq -e '.config.banner=="checkout-v2"'
