#!/bin/bash
set -euo pipefail
lan a 10.10.1.10/24 guest 10.10.1.99/24 r 10.10.1.1/24
machine b
pair b eth0 10.10.2.20/24 r lan1 10.10.2.1/24
forward r 1
for n in a guest; do ip -n "$n" route add default via 10.10.1.1; done
ip -n b route add default via 10.10.2.1
ip netns exec r iptables -P FORWARD DROP
web b 10.10.2.20 8080 checkout-ok
web b 10.10.2.20 9090 checkout-ok
