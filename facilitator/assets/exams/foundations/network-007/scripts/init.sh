#!/bin/bash
set -euo pipefail
lan a 192.168.1.10/24 b 192.168.1.20/24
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
