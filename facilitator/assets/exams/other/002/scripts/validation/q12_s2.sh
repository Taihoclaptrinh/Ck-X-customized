#!/bin/bash
source "$(dirname "$0")/../common.sh" || exit 1
ready checkout 2
route checkout stable 2
test "$(k exec deploy/checkout -- wget -qO- http://checkout/)" = checkout-v2
test "$(k exec deploy/checkout -- wget -qO- http://preview/)" = checkout-v3
