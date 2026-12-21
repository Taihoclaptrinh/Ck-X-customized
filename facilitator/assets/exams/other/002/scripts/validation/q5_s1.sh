#!/bin/bash
source "$(dirname "$0")/../common.sh" || exit 1
release checkout | jq -e '.info.status=="deployed" and .config.route=="stable" and .config.track=="stable"'
helm template checkout ./web -f base.yaml -f prod.yaml -s templates/service.yaml | k create --dry-run=client -f - -o json | jq -e '.spec.selector.track=="stable"'
