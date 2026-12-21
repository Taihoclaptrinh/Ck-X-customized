#!/bin/bash
source "$(dirname "$0")/../common.sh" || exit 1
route preview canary 1
route checkout stable 2
