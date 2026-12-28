#!/bin/bash
set -euo pipefail
for n in a b r; do machine "$n"; done
pair a eth0 10.10.1.10/24 r lan0 10.10.1.1/24
pair b eth0 10.10.2.20/24 r lan1 10.10.2.1/24
forward r 1
ip -n a route add default via 10.10.1.1
ip -n b route add default via 10.10.2.1
web b 10.10.2.20 8080 checkout-ok
ip -n b route add 10.10.1.0/24 via 10.10.2.254
web a 10.10.1.10 8080 client-ok
