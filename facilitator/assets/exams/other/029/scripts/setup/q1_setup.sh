#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns packets --dry-run=client -o yaml | kubectl apply -f -
kubectl -n packets create deploy edge --image=nginx:1.27-alpine --replicas=1
kubectl -n packets rollout status deploy/edge --timeout=180s
kubectl -n packets expose deploy edge --type=NodePort --port=80
kubectl -n packets get svc edge -o json >/tmp/exam/service.json
space=packets
pod=$(kubectl -n packets get pod -l app=edge -o jsonpath='{.items[0].metadata.name}')
node=$(kubectl -n $space get pod $pod -o jsonpath='{.spec.nodeName}')
node_read() {
  ssh -o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null candidate@k8s-api-server docker exec "$node" "$@"
}
port=$(jq -r '.spec.ports[0].nodePort' /tmp/exam/service.json)
addr=$(kubectl get node "$node" -o jsonpath='{.status.addresses[?(@.type=="InternalIP")].address}')
ip=$(kubectl -n packets get pod "$pod" -o jsonpath='{.status.podIP}')
for attempt in {1..30}; do
  if ssh -o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null candidate@k8s-api-server wget -qO- -T 3 "http://$addr:$port/" >/tmp/exam/page; then break; fi
  sleep 2
done
node_read iptables-save -t nat | grep 'packets/edge' >/tmp/exam/nat.txt
node_read cat /proc/net/nf_conntrack | grep -F "dst=$addr " | grep -F "dport=$port " >/tmp/exam/conntrack.txt || true
echo "$node $addr $port $ip" >/tmp/exam/path.txt
