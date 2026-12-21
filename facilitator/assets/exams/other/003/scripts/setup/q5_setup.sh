#!/bin/bash
set -euo pipefail
openssl req -x509 -nodes -days 2 -newkey rsa:2048 -keyout /tmp/shop.key -out /tmp/shop.crt -subj '/CN=shop.example.test'
kubectl -n istio-system create secret tls shop-cert --cert=/tmp/shop.crt --key=/tmp/shop.key
