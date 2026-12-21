#!/bin/bash
set -euo pipefail
export KUBECONFIG=/home/candidate/.kube/kubeconfig
mkdir -p /tmp/exam
kubectl create ns recovery --dry-run=client -o yaml | kubectl apply -f -
cd /tmp/exam
base=https://raw.githubusercontent.com/kubernetes-csi/external-snapshotter/v8.2.0
for type in volumesnapshotclasses volumesnapshotcontents volumesnapshots; do
  kubectl apply -f "$base/client/config/crd/snapshot.storage.k8s.io_$type.yaml"
done
kubectl wait --for=condition=Established crd/volumesnapshots.snapshot.storage.k8s.io
for f in rbac-snapshot-controller setup-snapshot-controller; do
  kubectl apply -f "$base/deploy/kubernetes/snapshot-controller/$f.yaml"
done
curl -fsSL --retry 3 https://codeload.github.com/kubernetes-csi/csi-driver-host-path/tar.gz/refs/tags/v1.17.0 | tar xz
UPDATE_RBAC_RULES=false bash csi-driver-host-path-1.17.0/deploy/kubernetes-1.30/deploy.sh
kubectl -n default rollout status sts/csi-hostpathplugin --timeout=240s
node=$(kubectl -n default get pod csi-hostpathplugin-0 -o jsonpath='{.spec.nodeName}')
kubectl label node "$node" lab.ckx.io/csi=ready --overwrite
