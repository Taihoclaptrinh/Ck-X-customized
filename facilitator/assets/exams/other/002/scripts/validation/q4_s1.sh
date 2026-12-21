#!/bin/bash
source "$(dirname "$0")/../common.sh" || exit 1
has_revision '.track=="stable" and .route=="legacy" and .replicas==2 and .banner=="checkout-v1"'
