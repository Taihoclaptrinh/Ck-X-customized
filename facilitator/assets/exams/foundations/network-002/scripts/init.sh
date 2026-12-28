#!/bin/bash
set -euo pipefail
lan a 192.168.1.10/28 b 192.168.1.20/24 gw 192.168.1.1/24
forward gw 0
ip -n a route add default via 192.168.1.1
web b 192.168.1.20 8080 checkout-ok
ip -n gw -j link show eth0 | jq -r '.[0].address' >gw.mac
