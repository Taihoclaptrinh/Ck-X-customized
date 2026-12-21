#!/bin/bash
source "$(dirname "$0")/../common.sh" || exit 1
release preview | jq -e '.info.status=="deployed" and .config.track=="canary" and .config.route=="canary" and .config.banner=="checkout-v3"'
ready preview 1
