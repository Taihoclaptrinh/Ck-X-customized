#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns plumbing --dry-run=client -o yaml | kubectl apply -f -
kubectl -n plumbing run sample --image=busybox:1.36 --restart=Never --command -- sleep 86400
kubectl -n plumbing wait --for=condition=Ready pod/sample --timeout=120s
space=plumbing pod=sample
node=$(kubectl -n $space get pod $pod -o jsonpath='{.spec.nodeName}')
node_read() {
  ssh -o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null candidate@k8s-api-server docker exec "$node" "$@"
}
node_read crictl pods -o json | jq '.items[]|select(.metadata.namespace=="plumbing" and .metadata.name=="sample")|{id,metadata,state}' >/tmp/exam/sandbox.json
node_read cat /var/lib/rancher/k3s/agent/etc/cni/net.d/10-flannel.conflist >/tmp/exam/cni.json
kubectl get node "$node" -o json | jq '{cidr:.spec.podCIDR,runtime:.status.nodeInfo.containerRuntimeVersion}' >/tmp/exam/node.json
cat >/tmp/exam/mount.txt <<'DATA'
PV tmp spec.hostPath.path=/data/tmp
PV db spec.csi.driver=disk.example.org spec.csi.volumeHandle=vol-28
PVC ledger Bound db
VolumeAttachment vol-28 attached=true
kubelet MountVolume.SetUp failed NodePublishVolume PermissionDenied
DATA
