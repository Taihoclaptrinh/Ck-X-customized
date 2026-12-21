#!/bin/bash
source "$(dirname "$0")/../common.sh" || exit 1
has_revision '.banner=="maintenance" and .track=="stable" and .replicas==2'
