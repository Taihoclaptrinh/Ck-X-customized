#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns dataplane --dry-run=client -o yaml | kubectl apply -f -
cat >/tmp/exam/nat.txt <<'DATA'
orig src=198.51.100.4 dst=192.0.2.11 sport=40100 dport=30080
reply src=10.42.1.9 dst=192.0.2.11 sport=8080 dport=40100
tcp ESTABLISHED [ASSURED]
DATA
cat >/tmp/exam/ipvs.txt <<'DATA'
ipvsadm -Ln
TCP 10.96.1.8:80 rr
 -> 10.42.1.10:8080 Masq 0 8 2
 -> 10.42.2.11:8080 Masq 1 3 1
columns after Masq = Weight ActiveConn InActConn
DATA
cat >/tmp/exam/bpf.txt <<'DATA'
kubeProxyReplacement=True
service list 42 10.96.0.20:443 => backend id 17
bpf lb list backend 17 => 10.42.3.5:8443 active
Hubble source=shop/cart destination=pay/api TCP dst_port=8443 ingress DROPPED Policy denied
pay ingress allows from shop/cart TCP 443
DATA
