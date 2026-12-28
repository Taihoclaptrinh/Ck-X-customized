#!/bin/bash
set -euo pipefail
lan a 192.168.1.10/24 b 192.168.1.20/24
ip -n b addr add 192.168.1.53/24 dev eth0
cp hosts hosts.active
mount --bind "$PWD/hosts.active" /etc/hosts
mount --bind "$PWD/resolv.conf" /etc/resolv.conf
web b 192.168.1.20 8080 checkout-ok
ip netns exec b dnsmasq -k --pid-file= --user=www-data --group=www-data --no-resolv --no-hosts --bind-interfaces --listen-address=192.168.1.20 --addn-hosts="$PWD/zone" --local-ttl=10 &
echo $! >dns.pid
ip netns exec b dnsmasq -k --pid-file= --user=www-data --group=www-data --no-resolv --no-hosts --bind-interfaces --listen-address=192.168.1.53 --server=192.168.1.20 &
waitfor bash -c 'ip netns exec a dig +time=1 +tries=1 +short @192.168.1.53 api.shop.test | grep -Fxq 192.168.1.20'
