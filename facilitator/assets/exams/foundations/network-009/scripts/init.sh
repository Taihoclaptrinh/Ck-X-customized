#!/bin/bash
set -euo pipefail
for n in a r b; do machine "$n"; done
pair a eth0 198.51.100.10/24 r wan 198.51.100.1/24
pair b eth0 10.20.0.20/24 r lan 10.20.0.1/24
forward r 1
web b 10.20.0.20 80 checkout-ok
