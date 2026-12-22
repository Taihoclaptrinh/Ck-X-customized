#!/bin/bash
ns=vault
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
pv=$(k get pvc data-ledger-0 -o jsonpath='{.spec.volumeName}')
field q1.txt pv "$pv"
field q1.txt node "$(k get po ledger-0 -o jsonpath='{.spec.nodeName}')"
field q1.txt binding "$(kubectl get sc local-path -o jsonpath='{.volumeBindingMode}')"
kubectl get pv "$pv" -o json | jq -e '.spec.persistentVolumeReclaimPolicy=="Retain" and .status.phase=="Bound"'
