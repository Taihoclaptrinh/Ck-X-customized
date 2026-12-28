#!/bin/bash
set -euo pipefail
for n in a r1 r2 b; do machine "$n"; done
pair a eth0 10.1.0.10/24 r1 lan 10.1.0.1/24
pair r1 mid 10.3.0.1/24 r2 mid 10.3.0.2/24
pair b eth0 10.2.0.20/24 r2 lan 10.2.0.1/24
ip -n a route add default via 10.1.0.1
ip -n b route add default via 10.2.0.1
ip -n r1 route add 10.2.0.0/24 via 10.3.0.2
ip -n r2 route add 10.1.0.0/24 via 10.3.0.1
for n in r1 r2; do
    forward "$n" 1
    ip -n "$n" link set mid mtu 1400
done
for n in a b; do ip netns exec "$n" ethtool -K eth0 tso off gso off gro off; done
ip netns exec r2 iptables -A OUTPUT -p icmp --icmp-type 3/4 -j DROP
ip netns exec r2 iptables -A FORWARD -p tcp --dport 9090 -j DROP
web b 10.2.0.20 9090 local-only
head -c 65536 /dev/urandom >report
sha256sum report >report.sha256
umask 077
openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes -days 2 -subj /CN=CKX-Lab -keyout ca.key -out ca.pem
for name in checkout admin; do
    openssl req -new -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes -subj "/CN=$name.shop.test" -keyout "$name.key" -out "$name.csr"
    echo "subjectAltName=DNS:$name.shop.test" >ext
    openssl x509 -req -days 2 -in "$name.csr" -CA ca.pem -CAkey ca.key -CAcreateserial -extfile ext -out "$name.pem"
done
rm ca.key
umask 022
ip netns exec b nginx -p "$PWD/" -c proxy.conf
waitfor ip netns exec a bash get health
ip netns exec r2 bash get report | sha256sum -c <(sed s/report/-/ report.sha256)
rc=0
ip netns exec a bash get report >/dev/null || rc=$?
[[ $rc == 28 ]]
